import 'package:geolocator/geolocator.dart';

/// Hasil meminta lokasi HP.
sealed class LocationResult {
  const LocationResult();
}

class LocationOk extends LocationResult {
  const LocationOk(this.lat, this.lon);
  final double lat;
  final double lon;
}

/// Pengguna menolak izin. [permanent] berarti harus diubah di Pengaturan HP.
class LocationDenied extends LocationResult {
  const LocationDenied({this.permanent = false});
  final bool permanent;
}

/// GPS / layanan lokasi di HP sedang mati.
class LocationOff extends LocationResult {
  const LocationOff();
}

/// Dibuat abstrak supaya test bisa memberi lokasi palsu.
abstract class LocationService {
  Future<LocationResult> current();
  Future<void> openSettings();
}

class GeolocatorLocationService implements LocationService {
  @override
  Future<LocationResult> current() async {
    if (!await Geolocator.isLocationServiceEnabled()) {
      return const LocationOff();
    }

    var permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
    }
    if (permission == LocationPermission.deniedForever) {
      return const LocationDenied(permanent: true);
    }
    if (permission == LocationPermission.denied) {
      return const LocationDenied();
    }

    final position = await Geolocator.getCurrentPosition(
      locationSettings: const LocationSettings(accuracy: LocationAccuracy.low),
    );
    return LocationOk(position.latitude, position.longitude);
  }

  @override
  Future<void> openSettings() => Geolocator.openAppSettings();
}
