import 'dart:convert';
import 'dart:io';

import 'package:cariikan_2017/models/fishing_event.dart';
import 'package:cariikan_2017/services/gfw_api_service.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

final _start = DateTime(2026, 11, 1);
final _end = DateTime(2026, 12, 1);

Map<String, dynamic> _event(String id) => {
  'id': id,
  'type': 'fishing',
  'start': '2026-11-20T00:00:00.000Z',
  'end': '2026-11-20T05:00:00.000Z',
  'position': {'lat': '-1.0', 'lon': '100.0'},
  'vessel': {'id': 'v$id', 'name': 'KM $id', 'flag': 'IDN'},
};

GfwApiService _serviceReturning(int status, [Object body = const {}]) {
  return GfwApiService(
    token: 'tes',
    client: MockClient((_) async => http.Response(jsonEncode(body), status)),
  );
}

void main() {
  test('token kosong melempar pesan jelas tanpa memanggil jaringan', () async {
    var called = false;
    final api = GfwApiService(
      token: '',
      client: MockClient((_) async {
        called = true;
        return http.Response('{}', 200);
      }),
    );
    await expectLater(
      api.fetchEvents(types: [EventType.fishing], start: _start, end: _end),
      throwsA(
        isA<GfwException>().having(
          (e) => e.message,
          'message',
          startsWith('Token API belum diatur'),
        ),
      ),
    );
    expect(called, isFalse);
  });

  test('respons 200 menjadi daftar event dan nextOffset', () async {
    late Uri requested;
    late Map<String, String> headers;
    final api = GfwApiService(
      token: 'rahasia',
      client: MockClient((req) async {
        requested = req.url;
        headers = req.headers;
        return http.Response(
          jsonEncode({
            'entries': [_event('a'), _event('b')],
            'nextOffset': 20,
          }),
          200,
        );
      }),
    );

    final page = await api.fetchEvents(
      types: [EventType.fishing, EventType.portVisit],
      start: _start,
      end: _end,
    );

    expect(page.items.length, 2);
    expect(page.items.first.vesselName, 'KM a');
    expect(page.nextOffset, 20);
    final url = Uri.decodeFull(requested.toString());
    expect(url, contains('datasets[0]=public-global-fishing-events:latest'));
    expect(
      url,
      contains('datasets[1]=public-global-port-visits-events:latest'),
    );
    expect(url, contains('flags[0]=IDN'));
    expect(url, contains('start-date=2026-11-01'));
    expect(url, contains('end-date=2026-12-01'));
    expect(headers['Authorization'], 'Bearer rahasia');
  });

  test('tanpa nextOffset berarti halaman terakhir', () async {
    final api = _serviceReturning(200, {
      'entries': [_event('a')],
    });
    final page = await api.fetchEvents(
      types: [EventType.fishing],
      start: _start,
      end: _end,
    );
    expect(page.nextOffset, isNull);
  });

  group('status error menjadi pesan Indonesia', () {
    final cases = {
      401: 'Token API tidak valid',
      429: 'Batas permintaan harian tercapai',
      503: 'Server Global Fishing Watch sedang sibuk',
    };
    cases.forEach((status, message) {
      test('$status', () async {
        final api = _serviceReturning(status);
        await expectLater(
          api.fetchEvents(types: [EventType.fishing], start: _start, end: _end),
          throwsA(
            isA<GfwException>()
                .having((e) => e.message, 'message', startsWith(message))
                .having((e) => e.statusCode, 'statusCode', status),
          ),
        );
      });
    });
  });

  test('tanpa internet', () async {
    final api = GfwApiService(
      token: 'tes',
      client: MockClient((_) async => throw const SocketException('mati')),
    );
    await expectLater(
      api.searchVessels('sinar'),
      throwsA(
        isA<GfwException>().having(
          (e) => e.message,
          'message',
          startsWith('Tidak ada koneksi internet'),
        ),
      ),
    );
  });

  test('timeout', () async {
    final api = GfwApiService(
      token: 'tes',
      timeout: const Duration(milliseconds: 10),
      client: MockClient((_) async {
        await Future<void>.delayed(const Duration(milliseconds: 200));
        return http.Response('{}', 200);
      }),
    );
    await expectLater(
      api.searchVessels('sinar'),
      throwsA(
        isA<GfwException>().having(
          (e) => e.message,
          'message',
          startsWith('Koneksi terlalu lama'),
        ),
      ),
    );
  });

  test('searchVessels mengirim query dan membaca entries', () async {
    late Uri requested;
    final api = GfwApiService(
      token: 'tes',
      client: MockClient((req) async {
        requested = req.url;
        return http.Response(
          jsonEncode({
            'entries': [
              {
                'selfReportedInfo': [
                  {'id': 'x1', 'shipname': 'SINAR LAUT', 'flag': 'IDN'},
                ],
              },
            ],
          }),
          200,
        );
      }),
    );
    final result = await api.searchVessels('sinar');
    expect(result.single.name, 'SINAR LAUT');
    final url = Uri.decodeFull(requested.toString());
    expect(url, contains('query=sinar'));
    expect(url, contains('datasets[0]=public-global-vessel-identity:latest'));
  });

  test('hanya event yang dimulai di rentang (time-filter-mode)', () async {
    late Uri requested;
    final api = GfwApiService(
      token: 'tes',
      client: MockClient((req) async {
        requested = req.url;
        return http.Response(
          jsonEncode({
            'entries': [_event('a')],
            'total': 24194,
          }),
          200,
        );
      }),
    );
    final total = await api.countEvents(
      types: [EventType.portVisit],
      start: _start,
      end: _end,
    );
    expect(total, 24194);
    expect(requested.queryParameters['time-filter-mode'], 'START-DATE');
    expect(requested.queryParameters['limit'], '1');
  });
}
