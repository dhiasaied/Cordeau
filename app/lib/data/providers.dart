import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:cordeau_core/cordeau_core.dart';
import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:http/http.dart' as http;
import 'package:path/path.dart' as p;

import 'api_client.dart';
import 'file_cache.dart';
import 'local_database.dart';
import 'session.dart';
import 'sync_engine.dart';

// --- Set once in main() or by tests ----------------------------------------

final appFolderProvider =
    Provider<Directory>((ref) => throw UnimplementedError());
final secretStoreProvider =
    Provider<SecretStore>((ref) => const DeviceSecretStore());
final httpClientProvider = Provider<http.Client>((ref) {
  final client = http.Client();
  ref.onDispose(client.close);
  return client;
});
final clockProvider = Provider<DateTime Function()>((ref) => DateTime.now);
final initialSessionProvider = Provider<Session?>((ref) => null);

/// Opens a person's own database; tests put it in memory.
final databaseOpenerProvider =
    Provider<LocalDatabase Function(File file)>((ref) => LocalDatabase.open);

/// Off in tests, where time does not pass by itself.
final autoSyncProvider = Provider<bool>((ref) => true);

final preferencesProvider =
    Provider((ref) => PreferencesFile(ref.watch(appFolderProvider)));

DateTime today(WidgetRef ref) {
  final now = ref.read(clockProvider)();
  return DateTime(now.year, now.month, now.day);
}

// --- Session ---------------------------------------------------------------

const defaultServer = String.fromEnvironment('CORDEAU_SERVER',
    defaultValue: 'http://10.0.2.2:8080');

final sessionProvider =
    NotifierProvider<SessionController, Session?>(SessionController.new);

class SessionController extends Notifier<Session?> {
  late SessionStore _store;

  @override
  Session? build() {
    _store = SessionStore(ref.watch(secretStoreProvider));
    return ref.watch(initialSessionProvider);
  }

  String get lastServer =>
      ref.read(preferencesProvider).read()['server'] as String? ??
      defaultServer;

  Future<void> login(String server, String email, String password) =>
      _enter(server, '/v1/auth/login', {'email': email, 'password': password});

  Future<void> register(String server, Json account) =>
      _enter(server, '/v1/auth/register', account);

  Future<void> _enter(String server, String path, Json body) async {
    final api = ApiClient(server: server, client: ref.read(httpClientProvider));
    final answer =
        await api.post(path, {...body, 'deviceId': await _store.deviceId()});
    final session = Session(
      server: server.trim(),
      user: Profile(answer['user'] as Json),
      tokens: Tokens(
          answer['accessToken'] as String, answer['refreshToken'] as String),
    );
    await _store.save(session);
    ref.read(preferencesProvider).write({'server': session.server});
    state = session;
  }

  /// Keeps renewed tokens. The state is replaced without a rebuild of what
  /// depends on the person, see [accountProvider].
  Future<void> keepTokens(Tokens? tokens) async {
    final session = state;
    if (session == null || tokens == null) return;
    final next = session.copyWith(tokens: tokens);
    await _store.save(next);
    state = next;
  }

  Future<void> keepProfile(Json profile) async {
    final session = state!;
    final next =
        session.copyWith(user: Profile({...session.user.json, ...profile}));
    await _store.save(next);
    state = next;
  }

  Future<void> leave() async {
    await _store.save(null);
    state = null;
  }
}

/// What a signed-in person does with their account. Apart from
/// [SessionController], which the services used here depend on.
final accountActionsProvider = Provider(AccountActions.new);

class AccountActions {
  AccountActions(this._ref);
  final Ref _ref;

  Future<void> updateProfile(Json profile) async {
    await _ref.read(apiProvider).patch('/v1/me', profile);
    await _ref.read(sessionProvider.notifier).keepProfile(profile);
    unawaited(_ref.read(syncEngineProvider).sync());
  }

  /// Signs out and erases this person's copy of the sites.
  Future<void> logout() async {
    if (_ref.read(sessionProvider) == null) return;
    final engine = _ref.read(syncEngineProvider);
    final folder =
        Directory(p.join(_ref.read(appFolderProvider).path, engine.userId));
    try {
      await engine.api
          .post('/v1/auth/logout')
          .timeout(const Duration(seconds: 5));
    } on Object {
      // Without a connection the session simply expires on the server.
    }
    await engine.close();
    await engine.files.clear();
    await _ref.read(sessionProvider.notifier).leave();
    await engine.db.close();
    if (folder.existsSync()) {
      try {
        folder.deleteSync(recursive: true);
      } on FileSystemException {
        // Windows may still hold the file for a moment.
      }
    }
  }
}

/// Changes only when somebody else signs in, not when tokens are renewed.
final accountProvider = Provider<(String server, String userId)?>((ref) =>
    ref.watch(sessionProvider
        .select((s) => s == null ? null : (s.server, s.user.id))));

final profileProvider = Provider<Profile>((ref) =>
    ref.watch(sessionProvider.select((s) => s?.user)) ??
    const Profile({'id': '', 'name': '', 'email': ''}));

// --- Services of the signed-in person ---------------------------------------

final apiProvider = Provider<ApiClient>((ref) {
  final account = ref.watch(accountProvider);
  // Between two sessions the screens on their way out still read something.
  if (account == null) {
    return ApiClient(
        server: 'https://invalid', client: ref.watch(httpClientProvider));
  }
  return ApiClient(
    server: account.$1,
    client: ref.watch(httpClientProvider),
    tokens: ref.read(sessionProvider)!.tokens,
    onTokens: (tokens) => ref.read(sessionProvider.notifier).keepTokens(tokens),
  );
});

final syncEngineProvider = Provider<SyncEngine>((ref) {
  final account = ref.watch(accountProvider);
  final userId = account?.$2 ?? 'nobody';
  final folder = Directory(p.join(ref.watch(appFolderProvider).path, userId));
  if (account != null) folder.createSync(recursive: true);
  final engine = SyncEngine(
    db: account == null
        ? LocalDatabase(NativeDatabase.memory())
        : ref.watch(databaseOpenerProvider)(
            File(p.join(folder.path, 'cordeau.sqlite'))),
    api: ref.watch(apiProvider),
    files: FileCache(Directory(p.join(folder.path, 'files'))),
    userId: userId,
    clock: ref.watch(clockProvider),
  );
  ref.onDispose(engine.close);
  if (account != null && ref.watch(autoSyncProvider)) {
    unawaited(engine.sync());
    final timer = Timer.periodic(const Duration(seconds: 45), (_) {
      if (WidgetsBinding.instance.lifecycleState != AppLifecycleState.paused) {
        unawaited(engine.sync());
      }
    });
    final network = Connectivity().onConnectivityChanged.listen((results) {
      if (!results.contains(ConnectivityResult.none)) unawaited(engine.sync());
    });
    final lifecycle =
        AppLifecycleListener(onResume: () => unawaited(engine.sync()));
    ref.onDispose(() {
      timer.cancel();
      unawaited(network.cancel());
      lifecycle.dispose();
    });
  }
  return engine;
});

/// Whether an empty list only means that nothing was received yet.
bool awaitingFirstSync(WidgetRef ref) {
  final status = ref.watch(syncStatusProvider);
  return status.lastSuccess == null && status.error == null && !status.offline;
}

final syncStatusProvider = Provider<SyncStatus>((ref) {
  final status = ref.watch(syncEngineProvider).status;
  void changed() => ref.invalidateSelf();
  status.addListener(changed);
  ref.onDispose(() => status.removeListener(changed));
  return status.value;
});

// --- Records ----------------------------------------------------------------

/// A record with its standing on this device.
class Held<T extends Entity> {
  const Held(this.value, this.state);
  final T value;
  final LocalState state;
}

/// Records of one kind, on one site or, with a null site, on all of them.
typedef RecordsKey = ({EntityType type, String? projectId});

final _recordsProvider =
    StreamProvider.family<List<(Json, LocalState)>, RecordsKey>((ref, key) {
  final db = ref.watch(syncEngineProvider).db;
  final query = db.select(db.records)
    ..where((r) =>
        r.type.equals(key.type.name) &
        (key.projectId == null
            ? const Constant(true)
            : r.projectId.equals(key.projectId!)));
  return query.watch().map((rows) => [
        for (final row in rows) (jsonDecode(row.data) as Json, row.state),
      ]);
});

/// Typed records, or null until the first read.
List<Held<T>>? watchRecords<T extends Entity>(WidgetRef ref, EntityType type,
        String? projectId, T Function(Json) of) =>
    ref
        .watch(_recordsProvider((type: type, projectId: projectId)))
        .valueOrNull
        ?.map((r) => Held(of(r.$1), r.$2))
        .toList();

final outboxProvider = StreamProvider<List<OutboxEntry>>((ref) {
  final db = ref.watch(syncEngineProvider).db;
  return (db.select(db.outbox)..orderBy([(o) => OrderingTerm.asc(o.position)]))
      .watch();
});

final noticesProvider = StreamProvider<List<Notice>>((ref) {
  final db = ref.watch(syncEngineProvider).db;
  return (db.select(db.notices)
        ..orderBy([(n) => OrderingTerm.desc(n.createdAt)]))
      .watch();
});

final unreadProvider = Provider<int>((ref) =>
    ref
        .watch(noticesProvider)
        .valueOrNull
        ?.where((n) => n.readAt == null)
        .length ??
    0);

// --- People and rights ------------------------------------------------------

/// Every participant of a site by user, former ones included.
class Crew {
  Crew(Iterable<Member> members)
      : byUser = {for (final m in members) m.userId: m};
  final Map<String, Member> byUser;
  late final active = byUser.values
      .where((m) => m.json['deletedAt'] == null)
      .toList()
    ..sort((a, b) => a.name.toLowerCase().compareTo(b.name.toLowerCase()));

  String nameOf(String? userId) {
    if (userId == null) return 'Non attribué';
    final name = byUser[userId]?.name ?? '';
    return name.isEmpty ? 'Ancien intervenant' : name;
  }
}

final crewProvider = Provider.family<Crew, String>((ref, projectId) => Crew([
      for (final row in ref
              .watch(_recordsProvider(
                  (type: EntityType.member, projectId: projectId)))
              .valueOrNull ??
          const <(Json, LocalState)>[])
        Member(row.$1),
    ]));

/// The signed-in person's rights on a site; null when they left it.
final accessProvider = Provider.family<Access?, String>((ref, projectId) {
  final userId = ref.watch(accountProvider)?.$2;
  final member = ref.watch(crewProvider(projectId)).byUser[userId];
  return userId == null || member == null || member.json['deletedAt'] != null
      ? null
      : Access(userId: userId, role: member.role);
});

/// A cached file, fetched on first use.
final fileProvider =
    FutureProvider.autoDispose.family<File, String>((ref, fileId) {
  final engine = ref.watch(syncEngineProvider);
  return engine.files.fetch(engine.api, fileId);
});
