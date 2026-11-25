import 'package:material_ui/material_ui.dart';

import '../models/saved_vessel.dart';
import '../models/vessel.dart';
import '../widgets/fact_grid.dart';
import '../widgets/flag_image.dart';
import '../widgets/save_section.dart';

/// Detail identitas kapal (dari Cari atau Pantauan).
class VesselDetailPage extends StatelessWidget {
  const VesselDetailPage({super.key, required this.vessel});

  final Vessel vessel;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Detail kapal')),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Row(
            children: [
              Hero(
                tag: 'vessel-${vessel.id}',
                child: FlagImage(iso3: vessel.flag, width: 72),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Text(
                  vessel.name,
                  style: Theme.of(context)
                      .textTheme
                      .headlineSmall
                      ?.copyWith(fontWeight: FontWeight.w800),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          FactGrid(facts: [
            ('MMSI', vessel.ssvid ?? '-'),
            ('IMO', vessel.imo ?? '-'),
            ('Callsign', vessel.callsign ?? '-'),
            ('Bendera', vessel.flag ?? '-'),
            ('Alat tangkap', vessel.gear ?? '-'),
          ]),
          const SizedBox(height: 16),
          SaveSection(
            vesselId: vessel.id,
            buildVessel: (note) => SavedVessel.fromVessel(vessel, note: note),
          ),
        ],
      ),
    );
  }
}
