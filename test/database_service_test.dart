import 'package:cariikan_2017/models/saved_vessel.dart';
import 'package:cariikan_2017/services/database_service.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

SavedVessel _vessel(String id, int savedAtMillis) => SavedVessel(
      vesselId: id,
      name: 'KM $id',
      flag: 'IDN',
      savedAt: DateTime.fromMillisecondsSinceEpoch(savedAtMillis),
    );

void main() {
  late DatabaseService db;

  setUpAll(sqfliteFfiInit);

  setUp(() {
    db = DatabaseService(factory: databaseFactoryFfi, path: inMemoryDatabasePath);
  });

  tearDown(() => db.close());

  test('tambah, tampil, ubah catatan, dan hapus', () async {
    await db.upsert(_vessel('a', 1000));
    expect((await db.getAll()).single.vesselId, 'a');

    await db.updateNote('a', 'sering di Mentawai');
    expect((await db.getAll()).single.note, 'sering di Mentawai');

    await db.delete('a');
    expect(await db.getAll(), isEmpty);
  });

  test('urutan terbaru dulu', () async {
    await db.upsert(_vessel('lama', 1000));
    await db.upsert(_vessel('baru', 2000));
    final ids = (await db.getAll()).map((v) => v.vesselId).toList();
    expect(ids, ['baru', 'lama']);
  });

  test('menyimpan kapal yang sama dua kali tidak menggandakan', () async {
    await db.upsert(_vessel('a', 1000));
    await db.upsert(_vessel('a', 2000));
    expect((await db.getAll()).length, 1);
  });
}
