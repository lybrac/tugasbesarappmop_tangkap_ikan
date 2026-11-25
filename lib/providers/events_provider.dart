import 'dart:math';

import 'package:flutter/foundation.dart';

import '../models/fishing_event.dart';
import '../services/gfw_api_service.dart';
import 'load_status.dart';

/// Pilihan filter di Beranda.
enum EventFilter {
  all('Semua', [EventType.fishing, EventType.encounter, EventType.portVisit]),
  fishing('Penangkapan', [EventType.fishing]),
  encounter('Pertemuan', [EventType.encounter]),
  portVisit('Pelabuhan', [EventType.portVisit]);

  const EventFilter(this.label, this.types);
  final String label;
  final List<EventType> types;
}

/// Data aktivitas di Beranda: status, filter, rentang hari, dan paginasi.
class EventsProvider extends ChangeNotifier {
  EventsProvider(this._api, {DateTime Function()? now})
    : _now = now ?? DateTime.now;

  /// Data GFW tertunda sekitar 3 hari, jadi rentang berakhir 4 hari lalu.
  static const int dataDelayDays = 4;
  static const int pageSize = 20;

  final GfwApiService _api;
  final DateTime Function() _now;

  LoadStatus _status = LoadStatus.initial;
  List<FishingEvent> _items = [];
  String? _errorMessage;
  EventFilter _filter = EventFilter.all;
  int _rangeDays = 30;

  /// Banyaknya event lebih lama yang belum dimuat. API mengurutkan dari
  /// yang terlama, jadi daftar dimuat dari belakang agar terbaru di atas.
  int _olderCount = 0;
  bool _isLoadingMore = false;
  bool _loadMoreFailed = false;

  LoadStatus get status => _status;
  List<FishingEvent> get items => List.unmodifiable(_items);
  String? get errorMessage => _errorMessage;
  EventFilter get filter => _filter;
  int get rangeDays => _rangeDays;
  bool get hasMore => _olderCount > 0;
  bool get isLoadingMore => _isLoadingMore;
  bool get loadMoreFailed => _loadMoreFailed;

  DateTime get _end {
    final today = _now();
    return DateTime(
      today.year,
      today.month,
      today.day,
    ).subtract(const Duration(days: dataDelayDays));
  }

  DateTime get _start => _end.subtract(Duration(days: _rangeDays));

  /// Muat halaman pertama. Dipakai juga oleh tombol "Coba lagi".
  Future<void> load() async {
    _status = LoadStatus.loading;
    _errorMessage = null;
    _loadMoreFailed = false;
    notifyListeners();

    try {
      _olderCount = await _api.countEvents(
        types: _filter.types,
        start: _start,
        end: _end,
      );
      _items = await _fetchOlderPage();
      _status = _items.isEmpty ? LoadStatus.empty : LoadStatus.data;
    } on GfwException catch (e) {
      _items = [];
      _olderCount = 0;
      _errorMessage = e.message;
      _status = LoadStatus.error;
    }
    notifyListeners();
  }

  /// Dipanggil RefreshIndicator (tarik ke bawah).
  Future<void> refresh() => load();

  /// Infinite scroll: ambil halaman berikutnya (yang lebih lama) bila ada.
  Future<void> loadMore() async {
    if (!hasMore || _isLoadingMore || _status != LoadStatus.data) return;

    _isLoadingMore = true;
    _loadMoreFailed = false;
    notifyListeners();

    try {
      _items = [..._items, ...await _fetchOlderPage()];
    } on GfwException {
      _loadMoreFailed = true;
    }
    _isLoadingMore = false;
    notifyListeners();
  }

  Future<void> setFilter(EventFilter filter) async {
    if (filter == _filter && _status != LoadStatus.initial) return;
    _filter = filter;
    await load();
  }

  /// Dipanggil saat pengguna mengubah rentang data di Profil.
  Future<void> setRangeDays(int days) async {
    if (days == _rangeDays) return;
    _rangeDays = days;
    if (_status != LoadStatus.initial) await load();
  }

  /// Ambil [pageSize] event tepat sebelum yang sudah dimuat, lalu balik
  /// urutannya agar yang terbaru tampil paling atas.
  Future<List<FishingEvent>> _fetchOlderPage() async {
    if (_olderCount <= 0) return [];
    final offset = max(0, _olderCount - pageSize);
    final page = await _api.fetchEvents(
      types: _filter.types,
      start: _start,
      end: _end,
      limit: _olderCount - offset,
      offset: offset,
    );
    _olderCount = offset;
    return page.items.reversed.toList();
  }
}
