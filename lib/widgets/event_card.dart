import 'package:material_ui/material_ui.dart';

import '../models/fishing_event.dart';
import '../utils/format.dart';
import 'flag_image.dart';
import 'type_badge.dart';

/// Kartu satu aktivitas di Beranda dan Terdekat.
///
/// [heroTag] harus unik per halaman: kartu yang sama bisa muncul di
/// Beranda dan Terdekat sekaligus.
class EventCard extends StatelessWidget {
  const EventCard({
    super.key,
    required this.event,
    required this.heroTag,
    required this.onTap,
    this.distanceKm,
  });

  final FishingEvent event;
  final String heroTag;
  final VoidCallback onTap;
  final double? distanceKm;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final muted = Theme.of(context).colorScheme.onSurfaceVariant;
    final meta = [
      formatDate(event.start),
      if (event.duration != null) formatDuration(event.duration),
    ].join(' · ');

    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Row(
            children: [
              Hero(tag: heroTag, child: FlagImage(iso3: event.vesselFlag)),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    TypeBadge(type: event.type),
                    const SizedBox(height: 4),
                    Text(
                      event.vesselName,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: text.titleSmall?.copyWith(fontWeight: FontWeight.w700),
                    ),
                    const SizedBox(height: 2),
                    Text(meta, style: text.bodySmall?.copyWith(color: muted)),
                  ],
                ),
              ),
              if (distanceKm != null)
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(distanceKm!.round().toString(),
                        style: text.titleLarge
                            ?.copyWith(fontWeight: FontWeight.w800)),
                    Text('km', style: text.bodySmall?.copyWith(color: muted)),
                  ],
                )
              else
                Icon(Icons.chevron_right, color: muted),
            ],
          ),
        ),
      ),
    );
  }
}
