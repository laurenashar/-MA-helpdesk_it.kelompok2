import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Pilihan tema yang dipilih pengguna di Profil, disimpan sehingga tetap
/// berlaku saat aplikasi dibuka lagi:
///  - Otomatis: mengikuti pengaturan mode gelap di HP.
///  - Terang / Gelap: memaksa tampilan tertentu.
class ThemeController extends ChangeNotifier {
  ThemeController._();
  static final ThemeController instance = ThemeController._();

  static const _kMode = 'theme_mode';
  ThemeMode mode = ThemeMode.system;

  Future<void> init() async {
    final prefs = await SharedPreferences.getInstance();
    final i = prefs.getInt(_kMode);
    if (i != null && i >= 0 && i < ThemeMode.values.length) {
      mode = ThemeMode.values[i];
    }
  }

  Future<void> set(ThemeMode m) async {
    mode = m;
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt(_kMode, m.index);
  }

  /// Dipakai tombol cepat di layar login: terang <-> gelap.
  Future<void> toggle(Brightness sekarang) =>
      set(sekarang == Brightness.dark ? ThemeMode.light : ThemeMode.dark);
}
