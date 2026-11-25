import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../models/saved_vessel.dart';
import '../providers/watchlist_provider.dart';

/// Kolom catatan + tombol "Simpan ke Pantauan", dipakai di Detail
/// aktivitas dan Detail kapal.
class SaveSection extends StatefulWidget {
  const SaveSection({
    super.key,
    required this.vesselId,
    required this.buildVessel,
  });

  final String vesselId;

  /// Membuat data yang disimpan dari catatan yang diketik pengguna.
  final SavedVessel Function(String note) buildVessel;

  @override
  State<SaveSection> createState() => _SaveSectionState();
}

class _SaveSectionState extends State<SaveSection> {
  final _note = TextEditingController();

  @override
  void dispose() {
    _note.dispose();
    super.dispose();
  }

  Future<void> _toggle(bool saved) async {
    final messenger = ScaffoldMessenger.of(context);
    await context
        .read<WatchlistProvider>()
        .toggle(widget.buildVessel(_note.text.trim()));
    messenger.showSnackBar(SnackBar(
      content: Text(saved ? 'Dihapus dari Pantauan' : 'Disimpan ke Pantauan'),
    ));
  }

  @override
  Widget build(BuildContext context) {
    final saved = context.watch<WatchlistProvider>().isSaved(widget.vesselId);
    final scheme = Theme.of(context).colorScheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (!saved) ...[
          TextField(
            controller: _note,
            maxLines: 2,
            decoration: const InputDecoration(
              labelText: 'Catatan pribadi (disimpan di HP)',
              hintText: 'Misal: sering terlihat di dekat Mentawai',
            ),
          ),
          const SizedBox(height: 16),
        ],
        // AnimatedContainer: warna tombol berubah halus saat disimpan.
        AnimatedContainer(
          duration: const Duration(milliseconds: 300),
          height: 52,
          decoration: BoxDecoration(
            color: saved ? scheme.surface : scheme.primary,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: scheme.primary, width: 2),
          ),
          child: Material(
            type: MaterialType.transparency,
            child: InkWell(
              borderRadius: BorderRadius.circular(14),
              onTap: () => _toggle(saved),
              child: Center(
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(saved ? Icons.bookmark : Icons.bookmark_add_outlined,
                        color: saved ? scheme.primary : scheme.onPrimary),
                    const SizedBox(width: 8),
                    Text(
                      saved ? 'Tersimpan di Pantauan' : 'Simpan ke Pantauan',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                        color: saved ? scheme.primary : scheme.onPrimary,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}
