import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

class AuthProvider extends ChangeNotifier {
  AuthProvider() {
    _load();
  }

  bool _loaded = false;
  bool _loggedIn = false;
  String _username = '';

  bool get loaded => _loaded;
  bool get isLoggedIn => _loggedIn;
  String get username => _username;

  Future<void> _load() async {
    final prefs = await SharedPreferences.getInstance();
    _loggedIn = prefs.getBool('auth_logged_in') ?? false;
    _username = prefs.getString('auth_user') ?? '';
    _loaded = true;
    notifyListeners();
  }

  /// Mengembalikan null jika berhasil, atau pesan error.
  Future<String?> login(String name, String password) async {
    final prefs = await SharedPreferences.getInstance();
    final savedUser = prefs.getString('auth_user');
    final savedPass = prefs.getString('auth_pass');

    if (savedUser == null) {
      // pertama kali masuk: akun dibuat otomatis
      await prefs.setString('auth_user', name);
      await prefs.setString('auth_pass', password);
    } else if (savedUser != name || savedPass != password) {
      return 'Nama atau kata sandi salah';
    }

    await prefs.setBool('auth_logged_in', true);
    _username = name;
    _loggedIn = true;
    notifyListeners();
    return null;
  }

  Future<void> logout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('auth_logged_in', false);
    _loggedIn = false;
    notifyListeners();
  }
}