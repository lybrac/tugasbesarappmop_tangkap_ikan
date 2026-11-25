import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import 'pages/auth_gate.dart';
import 'providers/settings_provider.dart';
import 'theme.dart';

class CariIkanApp extends StatelessWidget {
  const CariIkanApp({super.key});

  @override
  Widget build(BuildContext context) {
    // watch: tema berganti begitu mode gelap diubah di Profil.
    final darkMode = context.watch<SettingsProvider>().darkMode;
    return MaterialApp(
      title: 'CariIkan 2017',
      debugShowCheckedModeBanner: false,
      theme: buildTheme(Brightness.light),
      darkTheme: buildTheme(Brightness.dark),
      themeMode: darkMode ? ThemeMode.dark : ThemeMode.light,
      home: const AuthGate(),
    );
  }
}

/// Ditampilkan jika Firebase belum dikonfigurasi (flutterfire configure).
class SetupErrorApp extends StatelessWidget {
  const SetupErrorApp({super.key, required this.message});

  final String message;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: buildTheme(Brightness.light),
      home: Scaffold(
        body: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(28),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(Icons.build_circle_outlined, size: 64),
                const SizedBox(height: 16),
                const Text('Aplikasi belum siap',
                    style: TextStyle(fontSize: 20, fontWeight: FontWeight.w800)),
                const SizedBox(height: 8),
                Text(message, textAlign: TextAlign.center),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
