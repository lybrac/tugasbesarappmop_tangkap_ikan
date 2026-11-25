import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../models/saved_vessel.dart';
import '../models/vessel.dart';
import '../providers/watchlist_provider.dart';
import '../utils/format.dart';
import '../widgets/flag_image.dart';
import '../widgets/state_views.dart';
import 'vessel_detail_page.dart';

/// Kapal pantauan dari SQLite: geser untuk hapus, tekan lama untuk catatan.
class WatchlistPage extends StatelessWidget {
  const WatchlistPage({super.key});

  @override
  Widget build(BuildContext context) {
    final watchlist = context.watch<WatchlistProvider>();
    final items = watchlist.items;

    Widget body;
    if (!watchlist.loaded) {
      body = const LoadingView();
    } else if (items.isEmpty) {
      body = const EmptyView(
        icon: Icons.bookmark_border,
        title: 'Belum ada kapal pantauan',
        message: 'Buka detail aktivitas atau kapal, lalu ketuk '
            '"Simpan ke Pantauan".',
      );
    } else {
      body = ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: items.length + 1,
        itemBuilder: (context, i) {
          if (i == 0) {
            return Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: Text(
                '${items.length} kapal tersimpan di perangkat ini. Geser ke '
                'kiri untuk menghapus, tekan lama untuk mengubah catatan.',
              ),
            );
          }
          return _tile(context, items[i - 1]);
        },
      );
    }

    return Scaffold(
      appBar: AppBar(title: const Text('Kapal pantauan')),
      body: body,
    );
  }

  Widget _tile(BuildContext context, SavedVessel v) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Dismissible(
        key: ValueKey(v.vesselId),
        direction: DismissDirection.endToStart,
        background: Container(
          alignment: Alignment.centerRight,
          padding: const EdgeInsets.only(right: 24),
          decoration: BoxDecoration(
            color: Theme.of(context).colorScheme.error,
            borderRadius: BorderRadius.circular(16),
          ),
          child: const Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.delete_outline, color: Colors.white),
              SizedBox(width: 6),
              Text('Hapus',
                  style: TextStyle(
                      color: Colors.white, fontWeight: FontWeight.w700)),
            ],
          ),
        ),
        onDismissed: (_) => _remove(context, v),
        child: Card(
          child: ListTile(
            contentPadding:
                const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
            leading: FlagImage(iso3: v.flag),
            title: Text(v.name,
                style: const TextStyle(fontWeight: FontWeight.w700)),
            subtitle: Text(
              v.note.isEmpty
                  ? 'Disimpan ${formatDate(v.savedAt)}'
                  : '${v.note}\nDisimpan ${formatDate(v.savedAt)}',
            ),
            isThreeLine: v.note.isNotEmpty,
            onTap: () => Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => VesselDetailPage(
                  vessel: Vessel(
                    id: v.vesselId,
                    name: v.name,
                    flag: v.flag,
                    ssvid: v.ssvid,
                    gear: v.gear,
                  ),
                ),
              ),
            ),
            onLongPress: () => _editNote(context, v),
          ),
        ),
      ),
    );
  }

  Future<void> _remove(BuildContext context, SavedVessel v) async {
    final watchlist = context.read<WatchlistProvider>();
    final messenger = ScaffoldMessenger.of(context);
    final removed = await watchlist.remove(v.vesselId);
    if (removed == null) return;
    messenger.showSnackBar(SnackBar(
      content: Text('${removed.name} dihapus'),
      action: SnackBarAction(
        label: 'Batal',
        onPressed: () => watchlist.restore(removed),
      ),
    ));
  }

  Future<void> _editNote(BuildContext context, SavedVessel v) async {
    final controller = TextEditingController(text: v.note);
    final watchlist = context.read<WatchlistProvider>();
    final result = await showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Ubah catatan'),
        content: TextField(
          controller: controller,
          autofocus: true,
          maxLines: 3,
          decoration: const InputDecoration(hintText: 'Tulis catatan'),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Batal'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(minimumSize: const Size(88, 44)),
            onPressed: () => Navigator.pop(context, controller.text),
            child: const Text('Simpan'),
          ),
        ],
      ),
    );
    controller.dispose();
    if (result != null) await watchlist.updateNote(v.vesselId, result);
  }
}
