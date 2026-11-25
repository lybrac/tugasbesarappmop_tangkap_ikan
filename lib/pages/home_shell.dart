import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../providers/events_provider.dart';
import '../providers/load_status.dart';
import '../providers/nearby_provider.dart';
import 'events_page.dart';
import 'nearby_page.dart';
import 'profile_page.dart';
import 'search_page.dart';
import 'watchlist_page.dart';

/// Halaman utama setelah login: 5 tab dengan NavigationBar.
class HomeShell extends StatefulWidget {
  const HomeShell({super.key});

  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> {
  static const _nearbyTab = 1;
  int _index = 0;

  @override
  void initState() {
    super.initState();
    // Muat Beranda setelah frame pertama (context.read aman dipakai).
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final events = context.read<EventsProvider>();
      if (events.status == LoadStatus.initial) events.load();
    });
  }

  void _onTabSelected(int index) {
    setState(() => _index = index);
    // Izin lokasi baru diminta saat tab Terdekat dibuka pertama kali.
    if (index == _nearbyTab) {
      final nearby = context.read<NearbyProvider>();
      if (nearby.status == LoadStatus.initial) nearby.load();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      // IndexedStack menjaga posisi gulir tiap tab saat berpindah.
      body: IndexedStack(
        index: _index,
        children: const [
          EventsPage(),
          NearbyPage(),
          SearchPage(),
          WatchlistPage(),
          ProfilePage(),
        ],
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _index,
        onDestinationSelected: _onTabSelected,
        destinations: const [
          NavigationDestination(
              icon: Icon(Icons.home_outlined),
              selectedIcon: Icon(Icons.home),
              label: 'Beranda'),
          NavigationDestination(
              icon: Icon(Icons.near_me_outlined),
              selectedIcon: Icon(Icons.near_me),
              label: 'Terdekat'),
          NavigationDestination(icon: Icon(Icons.search), label: 'Cari'),
          NavigationDestination(
              icon: Icon(Icons.bookmark_border),
              selectedIcon: Icon(Icons.bookmark),
              label: 'Pantauan'),
          NavigationDestination(
              icon: Icon(Icons.person_outline),
              selectedIcon: Icon(Icons.person),
              label: 'Profil'),
        ],
      ),
    );
  }
}
