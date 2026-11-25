import 'dart:async';

import 'package:flutter/foundation.dart';

import '../models/vessel.dart';
import '../services/gfw_api_service.dart';
import 'load_status.dart';

/// Pencarian kapal dengan debounce (fitur bonus): API baru dipanggil
/// setelah pengguna berhenti mengetik selama [debounce].
class SearchProvider extends ChangeNotifier {
  SearchProvider(this._api,
      {this.debounce = const Duration(milliseconds: 500)});

  static const int minLength = 3;

  final GfwApiService _api;
  final Duration debounce;
  Timer? _timer;

  String _query = '';
  LoadStatus _status = LoadStatus.initial;
  List<Vessel> _results = [];
  String? _errorMessage;

  String get query => _query;
  LoadStatus get status => _status;
  List<Vessel> get results => List.unmodifiable(_results);
  String? get errorMessage => _errorMessage;

  void onQueryChanged(String text) {
    _query = text.trim();
    _timer?.cancel();

    if (_query.length < minLength) {
      _status = LoadStatus.initial;
      _results = [];
      notifyListeners();
      return;
    }
    _timer = Timer(debounce, () => _search(_query));
  }

  Future<void> retry() => _search(_query);

  Future<void> _search(String q) async {
    _status = LoadStatus.loading;
    notifyListeners();
    try {
      final found = await _api.searchVessels(q);
      // Abaikan hasil lama jika pengguna sudah mengetik kata lain.
      if (q != _query) return;
      _results = found;
      _status = found.isEmpty ? LoadStatus.empty : LoadStatus.data;
    } on GfwException catch (e) {
      if (q != _query) return;
      _errorMessage = e.message;
      _status = LoadStatus.error;
    }
    notifyListeners();
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }
}
