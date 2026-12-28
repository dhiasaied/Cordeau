import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:path_provider/path_provider.dart';

import 'app.dart';
import 'data/providers.dart';
import 'data/session.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await initializeDateFormatting('fr');
  LicenseRegistry.addLicense(() async* {
    yield LicenseEntryWithLineBreaks(
        ['Archivo'], await rootBundle.loadString('assets/fonts/OFL.txt'));
  });
  final folder = await getApplicationSupportDirectory();
  const secrets = DeviceSecretStore();
  Session? session;
  try {
    session = await SessionStore(secrets).load();
  } on Object {
    // A restored backup brings secrets this device cannot read: sign in again.
    await secrets.write('session', null);
  }
  runApp(ProviderScope(
    overrides: [
      appFolderProvider.overrideWithValue(folder),
      initialSessionProvider.overrideWithValue(session),
    ],
    child: const CordeauApp(),
  ));
}
