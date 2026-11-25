import 'package:sqflite/sqflite.dart';

import '../models/saved_vessel.dart';

/// Penyimpanan kapal pantauan di SQLite (syarat W5).
///
/// Skema versi 1, tabel `watchlist`:
/// vessel_id (PK), name, flag, ssvid, gear, note, saved_at.
class DatabaseService {
  DatabaseService({DatabaseFactory? factory, this.path = 'cariikan.db'})
      : _factory = factory ?? databaseFactory;

  static const int version = 1;
  static const String table = 'watchlist';

  final DatabaseFactory _factory;
  final String path;
  Database? _db;

  Future<Database> get _database async {
    return _db ??= await _factory.openDatabase(
      path,
      options: OpenDatabaseOptions(
        version: version,
        onCreate: (db, _) => db.execute('''
          CREATE TABLE $table (
            vessel_id TEXT PRIMARY KEY,
            name TEXT NOT NULL,
            flag TEXT,
            ssvid TEXT,
            gear TEXT,
            note TEXT,
            saved_at INTEGER NOT NULL
          )
        '''),
      ),
    );
  }

  Future<List<SavedVessel>> getAll() async {
    final db = await _database;
    final rows = await db.query(table, orderBy: 'saved_at DESC');
    return rows.map(SavedVessel.fromMap).toList();
  }

  /// Tambah kapal; jika sudah ada, datanya diganti.
  Future<void> upsert(SavedVessel vessel) async {
    final db = await _database;
    await db.insert(table, vessel.toMap(),
        conflictAlgorithm: ConflictAlgorithm.replace);
  }

  Future<void> updateNote(String vesselId, String note) async {
    final db = await _database;
    await db.update(table, {'note': note},
        where: 'vessel_id = ?', whereArgs: [vesselId]);
  }

  Future<void> delete(String vesselId) async {
    final db = await _database;
    await db.delete(table, where: 'vessel_id = ?', whereArgs: [vesselId]);
  }

  Future<void> close() async {
    await _db?.close();
    _db = null;
  }
}
