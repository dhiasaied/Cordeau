import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:cordeau_core/cordeau_core.dart';
import 'package:http/http.dart' as http_;

/// The server answered and said no. [message] is meant to be shown.
class ApiFailure implements Exception {
  const ApiFailure(this.status, this.message, {this.fields = const {}});
  final int status;
  final String message;
  final Map<String, String> fields;
  @override
  String toString() => message;
}

/// The server could not be reached.
class OfflineFailure implements Exception {
  const OfflineFailure();
  String get message =>
      'Serveur injoignable. Vérifiez la connexion, puis réessayez.';
  @override
  String toString() => message;
}

/// The session ended; the person has to sign in again.
class SessionEnded implements Exception {
  const SessionEnded();
  @override
  String toString() => 'Votre session a expiré. Reconnectez-vous.';
}

/// Text to show for any failure.
String failureText(Object error) => switch (error) {
      ApiFailure() || OfflineFailure() || SessionEnded() => error.toString(),
      _ => 'Une erreur inattendue est survenue.',
    };

class Tokens {
  const Tokens(this.access, this.refresh);
  final String access;
  final String refresh;
}

/// Set with `--dart-define=CORDEAU_ALLOW_LAN_HTTP=true` for trials on a
/// closed network without a certificate.
const _allowLanHttp = bool.fromEnvironment('CORDEAU_ALLOW_LAN_HTTP');

/// Checks a server address typed by a person. Clear HTTP is accepted only
/// for this very machine (or the Android emulator's host).
String? checkServerAddress(String? value) {
  final uri = Uri.tryParse(value?.trim() ?? '');
  if (uri == null || !uri.hasScheme || uri.host.isEmpty) {
    return 'Adresse complète attendue, par exemple https://chantier.exemple.fr';
  }
  if (uri.scheme == 'https') return null;
  const local = {'localhost', '127.0.0.1', '10.0.2.2'};
  if (uri.scheme == 'http' && (local.contains(uri.host) || _allowLanHttp)) {
    return null;
  }
  return "L'adresse doit commencer par https:// pour protéger vos échanges.";
}

class ApiClient {
  ApiClient({
    required String server,
    required this.client,
    this.tokens,
    this.onTokens,
  }) : base = Uri.parse(server.trim().replaceAll(RegExp(r'/+$'), ''));

  final Uri base;
  final http_.Client client;
  Tokens? tokens;

  /// Called with renewed tokens, or null once the session has ended.
  final FutureOr<void> Function(Tokens? tokens)? onTokens;
  Future<void>? _renewal;

  static const _timeout = Duration(seconds: 20);
  static const _transferTimeout = Duration(minutes: 5);

  Uri _uri(String path, [Map<String, String>? query]) =>
      base.replace(path: '${base.path}$path', queryParameters: query);

  Future<Json> post(String path, [Object body = const <String, dynamic>{}]) =>
      _json('POST', path, body);
  Future<Json> patch(String path, Object body) => _json('PATCH', path, body);
  Future<Json> delete(String path) => _json('DELETE', path);
  Future<Json> get(String path, [Map<String, String>? query]) =>
      _json('GET', path, null, query);

  Future<Json> _json(String method, String path,
      [Object? body, Map<String, String>? query]) async {
    final response = await _send(() {
      final request = http_.Request(method, _uri(path, query));
      if (body != null) {
        request.headers['content-type'] = 'application/json';
        request.body = jsonEncode(body);
      }
      return request;
    }, _timeout);
    final bytes = await _guard(response.stream.toBytes().timeout(_timeout));
    return bytes.isEmpty ? {} : jsonDecode(utf8.decode(bytes)) as Json;
  }

  Future<void> upload(
      String projectId, String fileId, String name, File file) async {
    final size = await file.length();
    final response = await _send(() {
      final request = http_.StreamedRequest(
          'POST', _uri('/v1/projects/$projectId/files/$fileId'))
        ..contentLength = size
        ..headers['content-type'] = 'application/octet-stream'
        ..headers['x-file-name'] = Uri.encodeComponent(name);
      file.openRead().listen(request.sink.add,
          onError: request.sink.addError,
          onDone: request.sink.close,
          cancelOnError: true);
      return request;
    }, _transferTimeout);
    await _guard(response.stream.drain<void>());
  }

  /// Writes the answer to [target]; a partial download never takes its name.
  Future<void> download(String path, File target,
      [Map<String, String>? query]) async {
    final response = await _send(
        () => http_.Request('GET', _uri(path, query)), _transferTimeout);
    await target.parent.create(recursive: true);
    final draft =
        File('${target.path}.${DateTime.now().microsecondsSinceEpoch}.part');
    try {
      await _guard(response.stream.pipe(draft.openWrite()));
      await draft.rename(target.path);
    } finally {
      if (await draft.exists()) await draft.delete();
    }
  }

  Future<http_.StreamedResponse> _send(
      http_.BaseRequest Function() build, Duration timeout) async {
    Future<http_.StreamedResponse> attempt() {
      final request = build();
      final access = tokens?.access;
      if (access != null) request.headers['authorization'] = 'Bearer $access';
      return _guard(client.send(request).timeout(timeout));
    }

    final used = tokens?.access;
    var response = await attempt();
    if (response.statusCode == 401 && used != null) {
      await response.stream.drain<void>();
      // Several requests may meet the expiry together: renew only once.
      if (tokens?.access == used) {
        await (_renewal ??= _renew().whenComplete(() => _renewal = null));
      }
      response = await attempt();
      if (response.statusCode == 401) throw const SessionEnded();
    }
    if (response.statusCode >= 400) {
      final bytes = await _guard(response.stream.toBytes());
      throw _failure(response.statusCode, bytes);
    }
    return response;
  }

  Future<void> _renew() async {
    final refresh = tokens?.refresh;
    if (refresh == null) throw const SessionEnded();
    final response = await _guard(client
        .post(_uri('/v1/auth/refresh'),
            headers: {'content-type': 'application/json'},
            body: jsonEncode({'refreshToken': refresh}))
        .timeout(_timeout));
    if (response.statusCode == 401) {
      tokens = null;
      await onTokens?.call(null);
      throw const SessionEnded();
    }
    if (response.statusCode != 200) {
      throw _failure(response.statusCode, response.bodyBytes);
    }
    final json = jsonDecode(utf8.decode(response.bodyBytes)) as Json;
    tokens =
        Tokens(json['accessToken'] as String, json['refreshToken'] as String);
    await onTokens?.call(tokens);
  }

  static Exception _failure(int status, List<int> bytes) {
    // 502 to 504 come from a proxy whose server is away.
    if (status >= 502 && status <= 504) return const OfflineFailure();
    try {
      final error = (jsonDecode(utf8.decode(bytes)) as Json)['error'] as Json;
      return ApiFailure(status, error['message'] as String,
          fields: (error['fields'] as Map?)?.cast<String, String>() ?? {});
    } on Object {
      return ApiFailure(status, 'Réponse inattendue du serveur ($status).');
    }
  }

  static Future<T> _guard<T>(Future<T> work) async {
    try {
      return await work;
    } on SocketException {
      throw const OfflineFailure();
    } on TimeoutException {
      throw const OfflineFailure();
    } on http_.ClientException {
      throw const OfflineFailure();
    } on HandshakeException {
      throw const ApiFailure(
          0, 'Le certificat du serveur est refusé. Vérifiez son adresse.');
    }
  }
}
