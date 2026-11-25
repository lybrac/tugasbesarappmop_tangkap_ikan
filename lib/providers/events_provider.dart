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
  int? _nextOffset;
  bool _isLoadingMore = false;
  bool _loadMoreFailed = false;

  LoadStatus get status => _status;
  List<FishingEvent> get items => List.unmodifiable(_items);
  String? get errorMessage => _errorMessage;
  EventFilter get filter => _filter;
  int get rangeDays => _rangeDays;
  bool get hasMore => _nextOffset != null;
  bool get isLoadingMore => _isLoadingMore;
  bool get loadMoreFailed => _loadMoreFailed;

  DateTime get _end {
    final today = _now();
    return DateTime(today.year, today.month, today.day)
        .subtract(const Duration(days: dataDelayDays));
  }

  DateTime get _start => _end.subtract(Duration(days: _rangeDays));

  /// Muat halaman pertama. Dipakai juga oleh tombol "Coba lagi".
  Future<void> load() async {
    _status = LoadStatus.loading;
    _errorMessage = null;
    _loadMoreFailed = false;
    notifyListeners();

    try {
      final page = await _api.fetchEvents(
        types: _filter.types,
        start: _start,
        end: _end,
        limit: pageSize,
      );
      _items = page.items;
      _nextOffset = page.nextOffset;
      _status = _items.isEmpty ? LoadStatus.empty : LoadStatus.data;
    } on GfwException catch (e) {
      _items = [];
      _nextOffset = null;
      _errorMessage = e.message;
      _status = LoadStatus.error;
    }
    notifyListeners();
  }

  /// Dipanggil RefreshIndicator (tarik ke bawah).
  Future<void> refresh() => load();

  /// Infinite scroll: ambil halaman berikutnya bila masih ada.
  Future<void> loadMore() async {
    final offset = _nextOffset;
    if (offset == null || _isLoadingMore || _status != LoadStatus.data) return;

    _isLoadingMore = true;
    _loadMoreFailed = false;
    notifyListeners();

    try {
      final page = await _api.fetchEvents(
        types: _filter.types,
        start: _start,
        end: _end,
        limit: pageSize,
        offset: offset,
      );
      _items = [..._items, ...page.items];
      _nextOffset = page.nextOffset;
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
}
