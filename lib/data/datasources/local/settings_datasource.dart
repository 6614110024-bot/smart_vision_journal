// lib/data/datasources/local/settings_datasource.dart
import 'package:shared_preferences/shared_preferences.dart';

abstract class SettingsDataSource {
  Future<bool> isDarkMode();
  Future<void> setDarkMode(bool value);
}

class SettingsDataSourceImpl implements SettingsDataSource {
  final SharedPreferences _prefs;
  static const _darkModeKey = 'dark_mode';

  SettingsDataSourceImpl(this._prefs);

  @override
  Future<bool> isDarkMode() async => _prefs.getBool(_darkModeKey) ?? false;

  @override
  Future<void> setDarkMode(bool value) async =>
      _prefs.setBool(_darkModeKey, value);
}
