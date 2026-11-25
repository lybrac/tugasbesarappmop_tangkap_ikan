import 'package:flutter/foundation.dart';

import '../models/saved_vessel.dart';
import '../services/database_service.dart';

/// Daftar kapal pantauan. Dipakai di Detail aktivitas, Detail kapal,
/// dan halaman Pantauan (syarat W3: satu ChangeNotifier di banyak halaman).
class WatchlistProvider extends ChangeNotifier {
  WatchlistProvider(this._db);

  final DatabaseService _db;
  List<SavedVessel> _items = [];
  bool _loaded = false;

  List<SavedVessel> get items => List.unmodifiable(_items);
  bool get loaded => _loaded;

  bool isSaved(String vesselId) => _items.any((v) => v.vesselId == vesselId);

  Future<void> load() async {
    _items = await _db.getAll();
    _loaded = true;
    notifyListeners();
  }

  /// Simpan jika belum ada, hapus jika sudah ada.
  Future<void> toggle(SavedVessel vessel) async {
    if (isSaved(vessel.vesselId)) {
      await _db.delete(vessel.vesselId);
    } else {
      await _db.upsert(vessel);
    }
    await load();
  }

  /// Hapus dan kembalikan datanya, supaya SnackBar "Batal" bisa memulihkan.
  Future<SavedVessel?> remove(String vesselId) async {
    final index = _items.indexWhere((v) => v.vesselId == vesselId);
    if (index == -1) return null;
    final removed = _items[index];
    // Hapus dari daftar dulu agar Dismissible tidak menampilkannya lagi.
    _items = [..._items]..removeAt(index);
    notifyListeners();
    await _db.delete(vesselId);
    return removed;
  }

  Future<void> restore(SavedVessel vessel) async {
    await _db.upsert(vessel);
    await load();
  }

  Future<void> updateNote(String vesselId, String note) async {
    await _db.updateNote(vesselId, note.trim());
    await load();
  }
}
