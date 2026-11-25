import 'package:cariikan_2017/models/saved_vessel.dart';
import 'package:cariikan_2017/models/vessel.dart';
import 'package:cariikan_2017/providers/events_provider.dart';
import 'package:cariikan_2017/providers/load_status.dart';
import 'package:cariikan_2017/providers/nearby_provider.dart';
import 'package:cariikan_2017/providers/search_provider.dart';
import 'package:cariikan_2017/providers/watchlist_provider.dart';
import 'package:cariikan_2017/services/gfw_api_service.dart';
import 'package:cariikan_2017/services/location_service.dart';
import 'package:flutter_test/flutter_test.dart';

import 'fakes.dart';

void main() {
  group('EventsProvider', () {
    test('ada data → status data, terbaru di atas', () async {
      final p = EventsProvider(
        FakeGfwApi(events: [fakeEvent('lama'), fakeEvent('baru')]),
      );
      await p.load();
      expect(p.status, LoadStatus.data);
      expect(p.items.map((e) => e.id), ['baru', 'lama']);
    });

    test('tanpa data → status empty', () async {
      final p = EventsProvider(FakeGfwApi());
      await p.load();
      expect(p.status, LoadStatus.empty);
    });

    test('error → status error dengan pesan dari service', () async {
      final p = EventsProvider(
        FakeGfwApi(error: const GfwException('Tidak ada koneksi internet.')),
      );
      await p.load();
      expect(p.status, LoadStatus.error);
      expect(p.errorMessage, 'Tidak ada koneksi internet.');
    });

    test('loadMore memuat yang lebih lama lalu berhenti', () async {
      // 25 event: e0 paling lama, e24 paling baru.
      final api = FakeGfwApi(
        events: [for (var i = 0; i < 25; i++) fakeEvent('e$i')],
      );
      final p = EventsProvider(api);
      await p.load();
      expect(p.items.length, 20);
      expect(p.items.first.id, 'e24');
      expect(p.hasMore, isTrue);

      await p.loadMore();
      expect(p.items.length, 25);
      expect(p.items.last.id, 'e0');
      expect(p.hasMore, isFalse);

      await p.loadMore();
      expect(api.eventCalls, 2);
    });

    test('ganti filter memuat ulang', () async {
      final api = FakeGfwApi(events: [fakeEvent('a')]);
      final p = EventsProvider(api);
      await p.load();
      await p.setFilter(EventFilter.portVisit);
      expect(p.filter, EventFilter.portVisit);
      expect(api.eventCalls, 2);
    });
  });

  group('SearchProvider', () {
    test('kurang dari 3 huruf tidak memanggil API', () async {
      final api = FakeGfwApi();
      final p = SearchProvider(api, debounce: Duration.zero);
      p.onQueryChanged('ab');
      await Future<void>.delayed(const Duration(milliseconds: 10));
      expect(api.searchQueries, isEmpty);
      expect(p.status, LoadStatus.initial);
    });

    test('ketikan cepat hanya memanggil API sekali (debounce)', () async {
      final api = FakeGfwApi(
        vessels: [const Vessel(id: 'x', name: 'SINAR')],
      );
      final p = SearchProvider(api, debounce: const Duration(milliseconds: 30));
      p.onQueryChanged('sin');
      p.onQueryChanged('sina');
      p.onQueryChanged('sinar');
      await Future<void>.delayed(const Duration(milliseconds: 80));
      expect(api.searchQueries, ['sinar']);
      expect(p.status, LoadStatus.data);
      expect(p.results.single.name, 'SINAR');
    });
  });

  group('NearbyProvider', () {
    // Padang. Event pertama ±18 km, kedua ±150 km.
    const padang = LocationOk(-0.95, 100.35);
    final near = fakeEvent('dekat', lat: -0.95, lon: 100.19);
    final far = fakeEvent('jauh', lat: -0.95, lon: 99.0);
    final noPosition = fakeEvent('tanpa', lat: null, lon: null);

    test('menyaring per radius dan mengurutkan dari yang terdekat', () async {
      final p = NearbyProvider(
        FakeGfwApi(events: [far, noPosition, near]),
        FakeLocation(padang),
      );
      await p.load();
      expect(p.status, LoadStatus.data);
      expect(p.results.map((r) => r.event.id), ['dekat']);
      expect(p.results.first.km, closeTo(18, 2));

      p.setRadius(200);
      expect(p.results.map((r) => r.event.id), ['dekat', 'jauh']);
    });

    test('izin ditolak tidak memanggil API', () async {
      final api = FakeGfwApi();
      final p = NearbyProvider(api, FakeLocation(const LocationDenied()));
      await p.load();
      expect(p.permissionDenied, isTrue);
      expect(p.permanentlyDenied, isFalse);
      expect(api.eventCalls, 0);
    });
  });

  group('WatchlistProvider', () {
    test('toggle menyimpan lalu menghapus', () async {
      final db = FakeDatabase();
      final p = WatchlistProvider(db);
      final v = SavedVessel(
        vesselId: 'v1',
        name: 'KM A',
        savedAt: DateTime(2026, 12, 1),
      );

      await p.toggle(v);
      expect(p.isSaved('v1'), isTrue);
      expect(db.rows.length, 1);

      await p.toggle(v);
      expect(p.isSaved('v1'), isFalse);
      expect(db.rows, isEmpty);
    });

    test('updateNote mengubah catatan', () async {
      final p = WatchlistProvider(FakeDatabase());
      await p.toggle(
        SavedVessel(
          vesselId: 'v1',
          name: 'KM A',
          savedAt: DateTime(2026, 12, 1),
        ),
      );
      await p.updateNote('v1', 'baru');
      expect(p.items.single.note, 'baru');
    });
  });
}
