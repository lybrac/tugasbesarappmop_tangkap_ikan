import 'package:cariikan_2017/models/fishing_event.dart';
import 'package:cariikan_2017/models/saved_vessel.dart';
import 'package:cariikan_2017/models/vessel.dart';
import 'package:flutter_test/flutter_test.dart';

Map<String, dynamic> eventJson({Object? lat = '-1.5', Object? lon = '100.2'}) => {
      'id': 'ev1',
      'type': 'fishing',
      'start': '2026-12-01T02:00:00.000Z',
      'end': '2026-12-01T16:00:00.000Z',
      if (lat != null) 'position': {'lat': lat, 'lon': lon},
      'regions': {
        'eez': ['8492'],
      },
      'distances': {'startDistanceFromShoreKm': 42.5},
      'vessel': {
        'id': 'v1',
        'name': 'KM CONTOH',
        'flag': 'IDN',
        'ssvid': '525000000',
      },
    };

void main() {
  group('FishingEvent.fromJson', () {
    test('membaca lat/lon berupa string', () {
      final e = FishingEvent.fromJson(eventJson());
      expect(e.id, 'ev1');
      expect(e.type, EventType.fishing);
      expect(e.lat, -1.5);
      expect(e.lon, 100.2);
      expect(e.vesselName, 'KM CONTOH');
      expect(e.vesselFlag, 'IDN');
      expect(e.distanceFromShoreKm, 42.5);
      expect(e.duration, const Duration(hours: 14));
    });

    test('membaca lat/lon berupa angka', () {
      final e = FishingEvent.fromJson(eventJson(lat: -1.5, lon: 100.2));
      expect(e.lat, -1.5);
      expect(e.lon, 100.2);
    });

    test('tanpa position, lat dan lon null', () {
      final e = FishingEvent.fromJson(eventJson(lat: null));
      expect(e.lat, isNull);
      expect(e.lon, isNull);
    });

    test('port_visit menjadi EventType.portVisit', () {
      final json = eventJson()..['type'] = 'port_visit';
      expect(FishingEvent.fromJson(json).type, EventType.portVisit);
    });
  });

  test('Vessel.fromSearchJson membaca contoh dokumentasi GFW', () {
    final v = Vessel.fromSearchJson({
      'selfReportedInfo': [
        {
          'id': 'abc123',
          'shipname': 'STERNHAI',
          'flag': 'DEU',
          'callsign': 'Y4EO',
          'imo': null,
          'ssvid': '211307720',
        }
      ],
      'combinedSourcesInfo': [
        {
          'geartypes': [
            {'name': 'TRAWLERS'}
          ],
        }
      ],
    });
    expect(v.id, 'abc123');
    expect(v.name, 'STERNHAI');
    expect(v.flag, 'DEU');
    expect(v.ssvid, '211307720');
    expect(v.callsign, 'Y4EO');
    expect(v.imo, isNull);
    expect(v.gear, 'TRAWLERS');
  });

  test('SavedVessel bolak-balik lewat toMap dan fromMap', () {
    final s = SavedVessel(
      vesselId: 'v1',
      name: 'KM CONTOH',
      flag: 'IDN',
      ssvid: '525000000',
      gear: null,
      note: 'catatan',
      savedAt: DateTime.fromMillisecondsSinceEpoch(1700000000000),
    );
    expect(SavedVessel.fromMap(s.toMap()), s);
  });
}
