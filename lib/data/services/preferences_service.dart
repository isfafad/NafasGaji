import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Persists lightweight user preferences locally (locale, theme, active account).
class PreferencesService {
  PreferencesService(this._prefs);

  final SharedPreferences _prefs;

  static const _kLocaleCode = 'nafas_gaji_locale';
  static const _kIsDarkMode = 'nafas_gaji_dark_mode';
  static const _kSelectedAccountId = 'nafas_gaji_selected_account_id';

  /// Defaults to Indonesian (`id`) as specified in PRD.
  String getLocaleCode() => _prefs.getString(_kLocaleCode) ?? 'id';

  Future<void> setLocaleCode(String code) async {
    await _prefs.setString(_kLocaleCode, code);
  }

  /// Defaults to Light Mode; user can toggle between Light and Dark.
  ThemeMode getThemeMode() {
    final isDark = _prefs.getBool(_kIsDarkMode) ?? false;
    return isDark ? ThemeMode.dark : ThemeMode.light;
  }

  Future<void> setDarkMode(bool isDark) async {
    await _prefs.setBool(_kIsDarkMode, isDark);
  }

  int? getSelectedAccountId() => _prefs.getInt(_kSelectedAccountId);

  Future<void> setSelectedAccountId(int? accountId) async {
    if (accountId == null) {
      await _prefs.remove(_kSelectedAccountId);
    } else {
      await _prefs.setInt(_kSelectedAccountId, accountId);
    }
  }
}
