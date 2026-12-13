import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Pengaturan aplikasi yang tersimpan di HP (Modul 9:
/// SharedPreferences) — mode gelap dan tampilan grid/list.
class SettingsProvider extends ChangeNotifier {
  SettingsProvider(this._prefs);
  final SharedPreferences _prefs;

  static const _keyDark = 'is_dark';
  static const _keyGrid = 'is_grid';

  bool get isDark => _prefs.getBool(_keyDark) ?? false;
  // Bawaan grid (seperti ResepKu); pengguna dapat menggantinya
  // menjadi list lewat tombol ikon di kanan atas setiap halaman.
  bool get isGrid => _prefs.getBool(_keyGrid) ?? true;
  ThemeMode get themeMode => isDark ? ThemeMode.dark : ThemeMode.light;

  Future<void> setDark(bool value) async {
    await _prefs.setBool(_keyDark, value);
    notifyListeners();
  }

  Future<void> setGrid(bool value) async {
    await _prefs.setBool(_keyGrid, value);
    notifyListeners();
  }
}
