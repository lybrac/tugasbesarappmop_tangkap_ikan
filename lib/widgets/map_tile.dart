import 'package:material_ui/material_ui.dart';

import '../utils/geo.dart';

/// Titik yang digambar di atas peta.
class MapMarker {
  const MapMarker(this.lat, this.lon, this.color, {this.size = 16});
  final double lat;
  final double lon;
  final Color color;
  final double size;
}

/// Satu petak peta OpenStreetMap dengan penanda di atasnya.
///
/// Petak 256 px digambar selebar layar; titik tengah diusahakan berada
/// di tengah tinggi widget. Penanda di luar petak tidak digambar.
class MapTile extends StatelessWidget {
  const MapTile({
    super.key,
    required this.lat,
    required this.lon,
    this.zoom = 8,
    this.height = 240,
    this.markers = const [],
  });

  final double lat;
  final double lon;
  final int zoom;
  final double height;
  final List<MapMarker> markers;

  @override
  Widget build(BuildContext context) {
    final tile = tileXY(lat, lon, zoom);
    final center = offsetInTile(lat, lon, zoom);
    final url = 'https://tile.openstreetmap.org/$zoom/${tile.x}/${tile.y}.png';

    return SizedBox(
      height: height,
      child: LayoutBuilder(builder: (context, constraints) {
        final size = constraints.maxWidth; // petak persegi selebar layar
        final top = (height / 2 - center.dy * size).clamp(height - size, 0.0);

        return ClipRect(
          child: Stack(
            children: [
              Positioned(
                left: 0,
                top: top,
                width: size,
                height: size,
                child: Image.network(
                  url,
                  fit: BoxFit.cover,
                  // Kebijakan OSM meminta User-Agent yang menyebut aplikasi.
                  headers: const {'User-Agent': 'CariIkan2017/1.0 (tugas kuliah)'},
                  loadingBuilder: (context, child, progress) => progress == null
                      ? child
                      : const ColoredBox(
                          color: Color(0xFFA9D3E3),
                          child: Center(child: CircularProgressIndicator()),
                        ),
                  errorBuilder: (context, error, stack) => const ColoredBox(
                    color: Color(0xFFA9D3E3),
                    child: Center(
                      child: Text('Peta tidak dapat dimuat'),
                    ),
                  ),
                ),
              ),
              for (final m in markers)
                if (tileXY(m.lat, m.lon, zoom) == tile)
                  _marker(m, size, top),
              Positioned(
                right: 8,
                bottom: 6,
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(4),
                  ),
                  child: const Text('© OpenStreetMap',
                      style: TextStyle(fontSize: 10, color: Colors.black87)),
                ),
              ),
            ],
          ),
        );
      }),
    );
  }

  Widget _marker(MapMarker m, double size, double top) {
    final o = offsetInTile(m.lat, m.lon, zoom);
    return Positioned(
      left: o.dx * size - m.size / 2,
      top: top + o.dy * size - m.size / 2,
      child: Container(
        width: m.size,
        height: m.size,
        decoration: BoxDecoration(
          color: m.color,
          shape: BoxShape.circle,
          border: Border.all(color: Colors.white, width: 3),
          boxShadow: const [BoxShadow(blurRadius: 4, color: Colors.black26)],
        ),
      ),
    );
  }
}
