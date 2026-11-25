import 'dart:math' as math;

/// Jari-jari rata-rata bumi dalam kilometer.
const double _earthRadiusKm = 6371.0;

double _toRadians(double degrees) => degrees * math.pi / 180;

/// Jarak garis lurus di permukaan bumi antara dua titik (rumus Haversine).
///
/// Dipakai halaman Terdekat untuk mengurutkan aktivitas dari posisi HP.
double haversineKm(double lat1, double lon1, double lat2, double lon2) {
  final dLat = _toRadians(lat2 - lat1);
  final dLon = _toRadians(lon2 - lon1);
  final a = math.pow(math.sin(dLat / 2), 2) +
      math.cos(_toRadians(lat1)) *
          math.cos(_toRadians(lat2)) *
          math.pow(math.sin(dLon / 2), 2);
  return 2 * _earthRadiusKm * math.asin(math.sqrt(a));
}

/// Nomor petak peta OpenStreetMap (x, y) yang memuat titik lat/lon
/// pada tingkat zoom tertentu.
({int x, int y}) tileXY(double lat, double lon, int zoom) {
  final n = math.pow(2, zoom).toDouble();
  final x = ((lon + 180) / 360 * n).floor();
  final latRad = _toRadians(lat);
  final y = ((1 - math.log(math.tan(latRad) + 1 / math.cos(latRad)) / math.pi) /
          2 *
          n)
      .floor();
  return (x: x, y: y);
}

/// Posisi titik di dalam petaknya, 0..1 dari kiri dan dari atas.
/// Dipakai untuk meletakkan penanda di atas gambar petak.
({double dx, double dy}) offsetInTile(double lat, double lon, int zoom) {
  final n = math.pow(2, zoom).toDouble();
  final fx = (lon + 180) / 360 * n;
  final latRad = _toRadians(lat);
  final fy =
      (1 - math.log(math.tan(latRad) + 1 / math.cos(latRad)) / math.pi) / 2 * n;
  return (dx: fx - fx.floor(), dy: fy - fy.floor());
}
