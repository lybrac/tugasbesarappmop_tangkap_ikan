import 'package:flutter/foundation.dart';

import '../services/settings_service.dart';

/// Mode gelap dan rentang data; dibaca MaterialApp dan halaman Profil.
class SettingsProvider extends ChangeNotifier {
  SettingsProvider(this._service);

  static const List<int> rangeOptions = [7, 30, 90];

  final SettingsService _service;
  bool _darkMode = false;
  int _rangeDays = SettingsService.defaultRangeDays;

  bool get darkMode => _darkMode;
  int get rangeDays => _rangeDays;

  Future<void> load() async {
    _darkMode = await _service.getDarkMode();
    _rangeDays = await _service.getRangeDays();
    notifyListeners();
  }

  Future<void> setDarkMode(bool value) async {
    _darkMode = value;
    notifyListeners();
    await _service.setDarkMode(value);
  }

  Future<void> setRangeDays(int days) async {
    _rangeDays = days;
    notifyListeners();
    await _service.setRangeDays(days);
  }
}
