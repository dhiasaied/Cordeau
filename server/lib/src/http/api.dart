import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:cordeau_core/cordeau_core.dart';
import 'package:shelf/shelf.dart';
import 'package:shelf_router/shelf_router.dart';

import '../app.dart';
import '../services/auth_service.dart';
import '../services/errors.dart';

const _maxJsonBytes = 2 * 1024 * 1024;
const _maxOperations = 100;

/// The HTTP face of the services: reads requests, names the caller, writes
/// answers. No rule lives here.
Handler buildApi(CordeauApp app) {
  final open = Router()
    ..get('/v1/health', (Request _) => _json({'status': 'ok', 'api': 1}))
    ..post('/v1/auth/register', (Request request) async {
      app.auth.limit('register:${_address(request, app)}', 20);
      return _json(await app.auth.register(await _body(request)), 201);
    })
    ..post(
        '/v1/auth/login',
        (Request request) async => _json(
            await app.auth.login(await _body(request), _address(request, app))))
    ..post(
        '/v1/auth/refresh',
        (Request request) async => _json(
            await app.auth.refresh((await _body(request))['refreshToken'])));

  final private = Router()
    ..post('/v1/auth/logout', (Request request) async {
      await app.auth.logout(_caller(request));
      return Response(204);
    })
    ..patch('/v1/me', (Request request) async {
      await app.projects.updateProfile(_caller(request), await _body(request));
      return Response(204);
    })
    ..post('/v1/me/password', (Request request) async {
      await app.auth.changePassword(_caller(request), await _body(request));
      return Response(204);
    })
    ..post('/v1/sync', (Request request) async {
      final cursors = (await _body(request))['cursors'];
      return _json(await app.sync.pull(_caller(request),
          cursors is Map ? cursors.cast<String, dynamic>() : {}));
    })
    ..post('/v1/operations', (Request request) async {
      final batch = _operations((await _body(request))['operations']);
      final outcomes = await app.mutations.applyAll(_caller(request), batch);
      return _json({'outcomes': outcomes});
    })
    ..post(
        '/v1/projects',
        (Request request) async => _json(
            await app.projects.create(_caller(request), await _body(request)),
            201))
    ..post(
        '/v1/invitations/accept',
        (Request request) async => _json(
            await app.projects.accept(_caller(request), await _body(request))))
    ..get(
        '/v1/projects/<id>/invitations',
        (Request request, String id) async => _json({
              'invitations':
                  await app.projects.pendingInvitations(_caller(request), id),
            }))
    ..post(
        '/v1/projects/<id>/invitations',
        (Request request, String id) async => _json(
            await app.projects
                .invite(_caller(request), id, await _body(request)),
            201))
    ..delete('/v1/projects/<id>/invitations/<invitation>',
        (Request request, String id, String invitation) async {
      await app.projects.revokeInvitation(_caller(request), id, invitation);
      return Response(204);
    })
    ..post('/v1/projects/<id>/files/<file>',
        (Request request, String id, String file) async {
      final length = request.contentLength;
      if (length != null && length > app.config.maxUploadBytes) {
        throw ApiException(413, 'too_large',
            'Fichier trop lourd : ${app.config.maxUploadBytes ~/ (1024 * 1024)} Mo au maximum.');
      }
      final String name;
      try {
        name = Uri.decodeComponent(request.headers['x-file-name'] ?? '');
      } on ArgumentError {
        throw const ApiException.invalid('Nom de fichier invalide.');
      }
      return _json(
          await app.files
              .receive(_caller(request), id, file, name, request.read()),
          201);
    })
    ..get('/v1/files/<file>', (Request request, String file) async {
      final (row, content) = await app.files.open(_caller(request), file);
      return Response.ok(content.openRead(), headers: {
        'content-type': row.mime,
        'content-length': '${row.size}',
        'content-disposition':
            "attachment; filename*=UTF-8''${Uri.encodeComponent(row.name)}",
        'cache-control': 'private, max-age=31536000, immutable',
      });
    })
    ..post('/v1/notifications/read', (Request request) async {
      final ids = (await _body(request))['ids'];
      await app.sync.markRead(_caller(request),
          ids is List ? ids.whereType<String>().take(500).toList() : null);
      return Response(204);
    })
    ..get('/v1/projects/<id>/report.pdf', (Request request, String id) async {
      final query = request.url.queryParameters;
      final caller = _caller(request);
      // Drawing a report is the heaviest thing the server does.
      app.auth.limit('report:${caller.id}', 30);
      final bytes =
          await app.reports.build(caller, id, query['from'], query['to']);
      return Response.ok(bytes, headers: {
        'content-type': 'application/pdf',
        'content-disposition': 'attachment; filename="rapport-chantier.pdf"',
      });
    })
    ..get('/v1/projects/<id>/history', (Request request, String id) async {
      final query = request.url.queryParameters;
      return _json({
        'entries': await app.sync.history(_caller(request), id,
            entityId: query['entityId'],
            before: int.tryParse(query['before'] ?? '')),
      });
    });

  final authenticated = const Pipeline()
      .addMiddleware((inner) => (request) async {
            final caller = await app.auth
                .authenticate(request.headers[HttpHeaders.authorizationHeader]);
            return inner(request.change(context: {'caller': caller}));
          })
      .addHandler(private.call);

  return const Pipeline()
      .addMiddleware(_securityHeaders)
      .addMiddleware(_errors(app.log))
      .addHandler((request) async {
    final response = await open(request);
    // Unknown paths ask for authentication too, and reveal nothing.
    return response.statusCode == 404 ? authenticated(request) : response;
  });
}

Handler _securityHeaders(Handler inner) => (request) async {
      final response = await inner(request);
      return response.change(headers: {
        'x-content-type-options': 'nosniff',
        'content-security-policy': "default-src 'none'; frame-ancestors 'none'",
        'referrer-policy': 'no-referrer',
        'strict-transport-security': 'max-age=31536000',
        if (!response.headers.containsKey('cache-control'))
          'cache-control': 'no-store',
      });
    };

Middleware _errors(void Function(String line) log) =>
    (inner) => (request) async {
          try {
            return await inner(request);
          } on ApiException catch (error) {
            return _json({
              'error': {
                'code': error.code,
                'message': error.message,
                if (error.fields != null) 'fields': error.fields,
              },
            }, error.status);
          } on HijackException {
            rethrow;
          } catch (error, stack) {
            // The path only: bodies and headers may hold secrets.
            log('${request.method} /${request.url.path}: $error\n$stack');
            return _json({
              'error': {
                'code': 'internal',
                'message': 'Le serveur a rencontré un problème.',
              },
            }, 500);
          }
        };

Caller _caller(Request request) => request.context['caller']! as Caller;

Response _json(Object body, [int status = 200]) => Response(status,
    body: jsonEncode(body),
    headers: {'content-type': 'application/json; charset=utf-8'});

Future<Json> _body(Request request) async {
  final bytes = BytesBuilder(copy: false);
  await for (final chunk in request.read()) {
    bytes.add(chunk);
    if (bytes.length > _maxJsonBytes) {
      throw const ApiException(413, 'too_large', 'Requête trop lourde.');
    }
  }
  if (bytes.isEmpty) return {};
  try {
    return jsonDecode(utf8.decode(bytes.takeBytes())) as Json;
  } on Object catch (error) {
    if (error is FormatException || error is TypeError) {
      throw const ApiException(400, 'malformed', 'Requête illisible.');
    }
    rethrow;
  }
}

List<Operation> _operations(Object? list) {
  if (list is! List || list.length > _maxOperations) {
    throw const ApiException(400, 'malformed', 'Requête illisible.');
  }
  try {
    return [for (final item in list) Operation.fromJson(item as Json)];
  } on Object catch (error) {
    if (error is ArgumentError || error is TypeError) {
      throw const ApiException(400, 'malformed', 'Requête illisible.');
    }
    rethrow;
  }
}

String _address(Request request, CordeauApp app) {
  if (app.config.trustProxy) {
    final forwarded = request.headers['x-forwarded-for'];
    if (forwarded != null) return forwarded.split(',').last.trim();
  }
  final info = request.context['shelf.io.connection_info'];
  return info is HttpConnectionInfo ? info.remoteAddress.address : 'local';
}
