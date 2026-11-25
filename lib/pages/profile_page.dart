import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../providers/events_provider.dart';
import '../providers/settings_provider.dart';
import '../services/auth_service.dart';
import '../theme.dart';

/// Profil, pengaturan (shared_preferences), dan logout.
class ProfilePage extends StatelessWidget {
  const ProfilePage({super.key});

  @override
  Widget build(BuildContext context) {
    final settings = context.watch<SettingsProvider>();
    final auth = context.read<AuthService>();
    final email = auth.currentUser?.email ?? '-';
    final text = Theme.of(context).textTheme;

    return Scaffold(
      appBar: AppBar(title: const Text('Profil')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Row(
            children: [
              CircleAvatar(
                radius: 30,
                backgroundColor: AppColors.navy,
                child: Text(
                  email.isEmpty ? '?' : email[0].toUpperCase(),
                  style: const TextStyle(
                      color: Colors.white,
                      fontSize: 22,
                      fontWeight: FontWeight.w800),
                ),
              ),
              const SizedBox(width: 14),
              Expanded(child: Text(email, style: text.titleMedium)),
            ],
          ),
          const SizedBox(height: 20),
          Card(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SwitchListTile(
                  title: const Text('Mode gelap'),
                  subtitle: const Text('Disimpan di perangkat'),
                  value: settings.darkMode,
                  onChanged: context.read<SettingsProvider>().setDarkMode,
                ),
                const Divider(height: 1),
                Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Text('Rentang data', style: text.titleSmall),
                      const SizedBox(height: 10),
                      SegmentedButton<int>(
                        segments: [
                          for (final d in SettingsProvider.rangeOptions)
                            ButtonSegment(value: d, label: Text('$d hari')),
                        ],
                        selected: {settings.rangeDays},
                        onSelectionChanged: (s) {
                          final days = s.first;
                          context.read<SettingsProvider>().setRangeDays(days);
                          context.read<EventsProvider>().setRangeDays(days);
                        },
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Tentang data', style: text.titleSmall),
                  const SizedBox(height: 6),
                  const Text(
                    'Powered by Global Fishing Watch. Data aktivitas kapal '
                    'berlisensi CC BY-NC 4.0 dan tertunda sekitar 3 hari. '
                    'Peta © OpenStreetMap. Aplikasi ini untuk tugas kuliah, '
                    'bukan untuk penegakan hukum.',
                  ),
                  const SizedBox(height: 10),
                  Text('CariIkan 2017 · NIM 2411532017',
                      style: text.bodySmall),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          OutlinedButton.icon(
            style: OutlinedButton.styleFrom(
              minimumSize: const Size.fromHeight(52),
              foregroundColor: Theme.of(context).colorScheme.error,
              side: BorderSide(
                  color: Theme.of(context).colorScheme.error, width: 2),
            ),
            onPressed: auth.signOut,
            icon: const Icon(Icons.logout),
            label: const Text('Keluar'),
          ),
        ],
      ),
    );
  }
}
