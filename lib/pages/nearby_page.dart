import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../providers/load_status.dart';
import '../providers/nearby_provider.dart';
import '../theme.dart';
import '../widgets/event_card.dart';
import '../widgets/map_tile.dart';
import '../widgets/state_views.dart';
import 'event_detail_page.dart';

/// Aktivitas terdekat dari lokasi HP, diurutkan dari yang paling dekat.
class NearbyPage extends StatelessWidget {
  const NearbyPage({super.key});

  @override
  Widget build(BuildContext context) {
    final nearby = context.watch<NearbyProvider>();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Terdekat dari kamu'),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(60),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
            child: SegmentedButton<int>(
              style: SegmentedButton.styleFrom(
                foregroundColor: Colors.white,
                selectedForegroundColor: AppColors.navy,
                selectedBackgroundColor: Colors.white,
              ),
              segments: [
                for (final km in NearbyProvider.radiusOptions)
                  ButtonSegment(value: km, label: Text('$km km')),
              ],
              selected: {nearby.radiusKm},
              onSelectionChanged: (s) =>
                  context.read<NearbyProvider>().setRadius(s.first),
            ),
          ),
        ),
      ),
      body: RefreshIndicator(
        onRefresh: () => context.read<NearbyProvider>().load(),
        child: AnimatedSwitcher(
          duration: const Duration(milliseconds: 300),
          child: KeyedSubtree(
            key: ValueKey(nearby.status),
            child: _body(context, nearby),
          ),
        ),
      ),
    );
  }

  Widget _body(BuildContext context, NearbyProvider nearby) {
    final provider = context.read<NearbyProvider>();

    if (nearby.permissionDenied) {
      return ErrorView(
        icon: Icons.location_off,
        title: 'Izin lokasi belum diberikan',
        message: 'Halaman Terdekat butuh lokasi HP untuk menghitung jarak. '
            'Lokasimu hanya dipakai di perangkat dan tidak dikirim ke mana pun.',
        retryLabel:
            nearby.permanentlyDenied ? 'Buka pengaturan' : 'Izinkan lokasi',
        onRetry: nearby.permanentlyDenied ? provider.openSettings : provider.load,
      );
    }
    if (nearby.locationOff) {
      return ErrorView(
        icon: Icons.gps_off,
        title: 'Lokasi HP mati',
        message: 'Nyalakan GPS / lokasi di HP, lalu coba lagi.',
        onRetry: provider.load,
      );
    }

    switch (nearby.status) {
      case LoadStatus.initial:
      case LoadStatus.loading:
        return const LoadingView();
      case LoadStatus.error:
        return ErrorView(
          message: nearby.errorMessage ?? 'Terjadi kesalahan.',
          onRetry: provider.load,
        );
      case LoadStatus.empty:
        return EmptyView(
          icon: Icons.near_me_disabled,
          title: 'Tidak ada aktivitas di sekitar',
          message: 'Belum ada aktivitas dalam ${nearby.radiusKm} km dari '
              'lokasimu. Coba radius yang lebih besar.',
        );
      case LoadStatus.data:
        final results = nearby.results;
        return ListView.builder(
          physics: const AlwaysScrollableScrollPhysics(),
          itemCount: results.length + 1,
          itemBuilder: (context, i) {
            if (i == 0) return _header(context, nearby);
            final item = results[i - 1];
            final tag = 'near-${item.event.id}';
            return Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 10),
              child: EventCard(
                event: item.event,
                heroTag: tag,
                distanceKm: item.km,
                onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) =>
                        EventDetailPage(event: item.event, heroTag: tag),
                  ),
                ),
              ),
            );
          },
        );
    }
  }

  Widget _header(BuildContext context, NearbyProvider nearby) {
    final lat = nearby.userLat!;
    final lon = nearby.userLon!;
    final results = nearby.results;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        MapTile(
          lat: lat,
          lon: lon,
          zoom: 7,
          height: 180,
          markers: [
            for (final r in results.take(15))
              MapMarker(r.event.lat!, r.event.lon!, AppColors.orange),
            MapMarker(lat, lon, const Color(0xFF1D5FA8), size: 20),
          ],
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 8),
          child: Text(
            '${results.length} aktivitas dalam ${nearby.radiusKm} km · '
            'terdekat dulu',
            style: Theme.of(context).textTheme.bodySmall,
          ),
        ),
      ],
    );
  }
}
