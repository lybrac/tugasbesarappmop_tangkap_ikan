import 'package:material_ui/material_ui.dart';

import '../models/fishing_event.dart';
import '../models/saved_vessel.dart';
import '../theme.dart';
import '../utils/format.dart';
import '../widgets/fact_grid.dart';
import '../widgets/flag_image.dart';
import '../widgets/map_tile.dart';
import '../widgets/save_section.dart';
import '../widgets/type_badge.dart';

/// Detail satu aktivitas. Data datang lewat constructor (syarat W1).
class EventDetailPage extends StatelessWidget {
  const EventDetailPage({super.key, required this.event, required this.heroTag});

  final FishingEvent event;

  /// Tag Hero yang sama dengan kartu asal, agar bendera "terbang" ke sini.
  final String heroTag;

  @override
  Widget build(BuildContext context) {
    final lat = event.lat;
    final lon = event.lon;

    return Scaffold(
      appBar: AppBar(title: const Text('Detail aktivitas')),
      body: ListView(
        children: [
          if (lat != null && lon != null)
            MapTile(
              lat: lat,
              lon: lon,
              markers: [MapMarker(lat, lon, AppColors.orange, size: 28)],
            ),
          Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    Hero(
                      tag: heroTag,
                      child: FlagImage(iso3: event.vesselFlag, width: 64),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          TypeBadge(type: event.type),
                          const SizedBox(height: 4),
                          Text(
                            event.vesselName,
                            style: Theme.of(context)
                                .textTheme
                                .headlineSmall
                                ?.copyWith(fontWeight: FontWeight.w800),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                FactGrid(facts: [
                  ('Mulai', formatDateTime(event.start)),
                  ('Durasi', formatDuration(event.duration)),
                  ('MMSI', event.vesselSsvid ?? '-'),
                  ('Bendera', event.vesselFlag ?? '-'),
                  (
                    'Koordinat',
                    lat == null || lon == null
                        ? '-'
                        : '${lat.toStringAsFixed(2)}, ${lon.toStringAsFixed(2)}'
                  ),
                  (
                    'Jarak ke pantai',
                    event.distanceFromShoreKm == null
                        ? '-'
                        : '${event.distanceFromShoreKm!.round()} km'
                  ),
                ]),
                const SizedBox(height: 16),
                SaveSection(
                  vesselId: event.vesselId,
                  buildVessel: (note) =>
                      SavedVessel.fromEvent(event, note: note),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
