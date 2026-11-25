import 'package:cariikan_2017/utils/auth_messages.dart';
import 'package:cariikan_2017/utils/country_codes.dart';
import 'package:cariikan_2017/utils/geo.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('haversineKm', () {
    test('jarak Padang ke Jakarta sekitar 922 km', () {
      final km = haversineKm(-0.9471, 100.4172, -6.2088, 106.8456);
      expect(km, closeTo(922, 5));
    });

    test('titik yang sama berjarak 0', () {
      expect(haversineKm(-0.95, 100.35, -0.95, 100.35), 0);
    });
  });

  group('tileXY', () {
    test('koordinat 0,0 di zoom 1 ada di petak (1, 1)', () {
      final t = tileXY(0, 0, 1);
      expect(t.x, 1);
      expect(t.y, 1);
    });

    test('Padang di zoom 8 ada di petak (199, 128)', () {
      final t = tileXY(-0.95, 100.35, 8);
      expect(t.x, 199);
      expect(t.y, 128);
    });
  });

  group('iso3ToIso2', () {
    test('IDN menjadi id', () => expect(iso3ToIso2('IDN'), 'id'));
    test('kode tak dikenal menjadi null', () => expect(iso3ToIso2('XYZ'), isNull));
    test('null tetap null', () => expect(iso3ToIso2(null), isNull));
  });

  group('authMessage', () {
    test('kata sandi salah', () {
      expect(authMessage('wrong-password'), 'Email atau kata sandi salah.');
      expect(authMessage('invalid-credential'), 'Email atau kata sandi salah.');
    });

    test('kode tak dikenal', () {
      expect(authMessage('aneh'), 'Terjadi kesalahan. Coba lagi.');
    });
  });
}
