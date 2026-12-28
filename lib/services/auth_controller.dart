import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/models.dart';
import '../repositories/app_repository.dart';

/// Mengelola status login dan sesi (T4). User id disimpan di
/// SharedPreferences sehingga pengguna tetap login saat aplikasi dibuka lagi.
class AuthController extends ChangeNotifier {
  AuthController._();
  static final AuthController instance = AuthController._();

  static const _kUserId = 'session_user_id';

  AppUser? user;
  bool ready = false;

  /// Dipanggil sekali saat aplikasi mulai: memulihkan sesi bila ada.
  Future<void> init() async {
    final prefs = await SharedPreferences.getInstance();
    final id = prefs.getInt(_kUserId);
    if (id != null) {
      user = await AppRepository.instance.getUser(id);
      if (user == null) await prefs.remove(_kUserId);
    }
    ready = true;
    notifyListeners();
  }

  Future<void> login(String email, String password) async {
    final u = await AppRepository.instance.login(email, password);
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt(_kUserId, u.id);
    user = u;
    notifyListeners();
  }

  /// Muat ulang data pengguna setelah profil diubah.
  Future<void> refresh() async {
    if (user == null) return;
    user = await AppRepository.instance.getUser(user!.id);
    notifyListeners();
  }

  Future<void> logout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_kUserId);
    user = null;
    notifyListeners();
  }
}
