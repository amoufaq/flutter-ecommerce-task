import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../../models/user.dart';

const _tokenKey = 'e_commerce_auth_token_v1';
const _userKey = 'e_commerce_auth_user_v1';

class AuthLocalDataSource {
  AuthLocalDataSource(this._prefs);

  final SharedPreferences _prefs;

  String? loadToken() {
    final token = _prefs.getString(_tokenKey);
    if (token == null || token.isEmpty) return null;
    return token;
  }

  void saveToken(String token) {
    _prefs.setString(_tokenKey, token);
  }

  User? loadUser() {
    final raw = _prefs.getString(_userKey);
    if (raw == null || raw.isEmpty) return null;
    try {
      final map = jsonDecode(raw) as Map<String, dynamic>;
      return User.fromJson(map);
    } catch (_) {
      return null;
    }
  }

  void saveUser(User user) {
    _prefs.setString(_userKey, jsonEncode(user.toJson()));
  }

  void clearSession() {
    _prefs.remove(_tokenKey);
    _prefs.remove(_userKey);
  }
}
