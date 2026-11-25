import 'package:firebase_core/firebase_core.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import 'app.dart';
import 'firebase_options.dart';
import 'providers/events_provider.dart';
import 'providers/nearby_provider.dart';
import 'providers/search_provider.dart';
import 'providers/settings_provider.dart';
import 'providers/watchlist_provider.dart';
import 'services/auth_service.dart';
import 'services/database_service.dart';
import 'services/gfw_api_service.dart';
import 'services/location_service.dart';
import 'services/settings_service.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  try {
    await Firebase.initializeApp(
        options: DefaultFirebaseOptions.currentPlatform);
  } on UnsupportedError catch (e) {
    // firebase_options.dart masih berkas sementara: tampilkan petunjuk,
    // jangan langsung crash.
    runApp(SetupErrorApp(message: e.message ?? '$e'));
    return;
  }

  // Pengaturan dibaca dulu agar tema dan rentang data sudah benar
  // sejak layar pertama.
  final settings = SettingsProvider(SettingsService());
  await settings.load();

  final api = GfwApiService();

  runApp(
    MultiProvider(
      providers: [
        Provider(create: (_) => AuthService()),
        ChangeNotifierProvider.value(value: settings),
        ChangeNotifierProvider(
          create: (_) => EventsProvider(api)..setRangeDays(settings.rangeDays),
        ),
        ChangeNotifierProvider(create: (_) => SearchProvider(api)),
        ChangeNotifierProvider(
          create: (_) => NearbyProvider(api, GeolocatorLocationService()),
        ),
        ChangeNotifierProvider(
          create: (_) => WatchlistProvider(DatabaseService())..load(),
        ),
      ],
      child: const CariIkanApp(),
    ),
  );
}
