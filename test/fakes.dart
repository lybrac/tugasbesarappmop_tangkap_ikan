import 'package:cariikan_2017/models/fishing_event.dart';
import 'package:cariikan_2017/models/saved_vessel.dart';
import 'package:cariikan_2017/models/vessel.dart';
import 'package:cariikan_2017/services/database_service.dart';
import 'package:cariikan_2017/services/gfw_api_service.dart';
import 'package:cariikan_2017/services/location_service.dart';

/// Membuat event contoh untuk test.
FishingEvent fakeEvent(String id, {double? lat = -1.0, double? lon = 100.0}) =>
    FishingEvent(
      id: id,
      type: EventType.fishing,
      start: DateTime.utc(2026, 11, 20),
      end: DateTime.utc(2026, 11, 20, 5),
      lat: lat,
      lon: lon,
      vesselId: 'v$id',
      vesselName: 'KM $id',
      vesselFlag: 'IDN',
    );

/// API palsu: tidak pernah memakai jaringan.
class FakeGfwApi implements GfwApiService {
  FakeGfwApi({this.events = const [], this.error, this.vessels = const []});

  /// Semua event, terurut dari yang terlama seperti API asli.
  List<FishingEvent> events;
  GfwException? error;
  List<Vessel> vessels;

  int eventCalls = 0;
  final List<String> searchQueries = [];

  @override
  String get token => 'palsu';

  @override
  Duration get timeout => Duration.zero;

  @override
  Future<EventsPage> fetchEvents({
    required List<EventType> types,
    required DateTime start,
    required DateTime end,
    int limit = 20,
    int offset = 0,
  }) async {
    eventCalls++;
    if (error != null) throw error!;
    final from = offset.clamp(0, events.length);
    final to = (offset + limit).clamp(0, events.length);
    return EventsPage(
      items: events.sublist(from, to),
      nextOffset: to < events.length ? to : null,
      total: events.length,
    );
  }

  @override
  Future<int> countEvents({
    required List<EventType> types,
    required DateTime start,
    required DateTime end,
  }) async {
    if (error != null) throw error!;
    return events.length;
  }

  @override
  Future<List<Vessel>> searchVessels(String query, {int limit = 20}) async {
    searchQueries.add(query);
    if (error != null) throw error!;
    return vessels;
  }
}

class FakeLocation implements LocationService {
  FakeLocation(this.result);
  LocationResult result;

  @override
  Future<LocationResult> current() async => result;

  @override
  Future<void> openSettings() async {}
}

/// Database di memori, pengganti SQLite untuk test provider.
class FakeDatabase implements DatabaseService {
  final Map<String, SavedVessel> rows = {};

  @override
  String get path => ':memory:';

  @override
  Future<List<SavedVessel>> getAll() async =>
      rows.values.toList()..sort((a, b) => b.savedAt.compareTo(a.savedAt));

  @override
  Future<void> upsert(SavedVessel vessel) async =>
      rows[vessel.vesselId] = vessel;

  @override
  Future<void> updateNote(String vesselId, String note) async {
    final v = rows[vesselId];
    if (v != null) rows[vesselId] = v.copyWith(note: note);
  }

  @override
  Future<void> delete(String vesselId) async => rows.remove(vesselId);

  @override
  Future<void> close() async {}
}
