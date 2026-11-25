import 'dart:math';

import 'package:flutter/foundation.dart';

import '../models/fishing_event.dart';
import '../services/gfw_api_service.dart';
import '../services/location_service.dart';
import '../utils/geo.dart';
import 'events_provider.dart';
import 'load_status.dart';

typedef NearbyItem = ({FishingEvent event, double km});

/// Aktivitas terdekat dari lokasi HP.
///
/// GFW tidak punya filter radius untuk GET, jadi provider ini mengambil
/// hingga [maxPages] × [pageSize] aktivitas terbaru, menghitung jaraknya
/// dengan Haversine, lalu menyaring dan mengurutkan di HP.
class NearbyProvider extends ChangeNotifier {
  NearbyProvider(this._api, this._location, {DateTime Function()? now})
    : _now = now ?? DateTime.now;

  static const List<int> radiusOptions = [50, 100, 200];
  static const int maxPages = 5;
  static const int pageSize = 200;
  static const int rangeDays = 7;

  final GfwApiService _api;
  final LocationService _location;
  final DateTime Function() _now;

  LoadStatus _status = LoadStatus.initial;
  String? _errorMessage;
  bool _permissionDenied = false;
  bool _permanentlyDenied = false;
  bool _locationOff = false;
  int _radiusKm = 100;
  double? _userLat;
  double? _userLon;
  List<NearbyItem> _all = [];

  LoadStatus get status => _status;
  String? get errorMessage => _errorMessage;
  bool get permissionDenied => _permissionDenied;
  bool get permanentlyDenied => _permanentlyDenied;
  bool get locationOff => _locationOff;
  int get radiusKm => _radiusKm;
  double? get userLat => _userLat;
  double? get userLon => _userLon;

  /// Hanya yang masuk radius, sudah terurut dari yang terdekat.
  List<NearbyItem> get results =>
      _all.where((item) => item.km <= _radiusKm).toList();

  Future<void> load() async {
    _status = LoadStatus.loading;
    _errorMessage = null;
    _permissionDenied = false;
    _permanentlyDenied = false;
    _locationOff = false;
    notifyListeners();

    final location = await _location.current();
    switch (location) {
      case LocationDenied(:final permanent):
        _permissionDenied = true;
        _permanentlyDenied = permanent;
        _status = LoadStatus.error;
        notifyListeners();
        return;
      case LocationOff():
        _locationOff = true;
        _status = LoadStatus.error;
        notifyListeners();
        return;
      case LocationOk(:final lat, :final lon):
        _userLat = lat;
        _userLon = lon;
    }

    final userLat = _userLat!;
    final userLon = _userLon!;
    try {
      final events = await _fetchRecent();
      _all = [
        for (final e in events)
          if (e.lat != null && e.lon != null)
            (event: e, km: haversineKm(userLat, userLon, e.lat!, e.lon!)),
      ]..sort((a, b) => a.km.compareTo(b.km));
      _updateStatus();
    } on GfwException catch (e) {
      _errorMessage = e.message;
      _status = LoadStatus.error;
    }
    notifyListeners();
  }

  void setRadius(int km) {
    _radiusKm = km;
    if (_status == LoadStatus.data || _status == LoadStatus.empty) {
      _updateStatus();
    }
    notifyListeners();
  }

  Future<void> openSettings() => _location.openSettings();

  void _updateStatus() {
    _status = results.isEmpty ? LoadStatus.empty : LoadStatus.data;
  }

  Future<List<FishingEvent>> _fetchRecent() async {
    final today = _now();
    final end = DateTime(
      today.year,
      today.month,
      today.day,
    ).subtract(const Duration(days: EventsProvider.dataDelayDays));
    final start = end.subtract(const Duration(days: rangeDays));

    // API mengurutkan dari yang terlama: ambil dari belakang (terbaru).
    var olderCount = await _api.countEvents(
      types: EventFilter.all.types,
      start: start,
      end: end,
    );
    final all = <FishingEvent>[];
    for (var page = 0; page < maxPages && olderCount > 0; page++) {
      final offset = max(0, olderCount - pageSize);
      final result = await _api.fetchEvents(
        types: EventFilter.all.types,
        start: start,
        end: end,
        limit: olderCount - offset,
        offset: offset,
      );
      all.addAll(result.items);
      olderCount = offset;
    }
    return all;
  }
}
