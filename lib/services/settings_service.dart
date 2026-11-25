import 'package:shared_preferences/shared_preferences.dart';

/// Pengaturan kecil yang disimpan dengan shared_preferences (syarat W5).
class SettingsService {
  static const String keyDarkMode = 'dark_mode';
  static const String keyRangeDays = 'range_days';
  static const int defaultRangeDays = 30;

  Future<bool> getDarkMode() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(keyDarkMode) ?? false;
  }

  Future<void> setDarkMode(bool value) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(keyDarkMode, value);
  }

  Future<int> getRangeDays() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getInt(keyRangeDays) ?? defaultRangeDays;
  }

  Future<void> setRangeDays(int days) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt(keyRangeDays, days);
  }
}
