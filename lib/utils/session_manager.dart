import 'package:shared_preferences/shared_preferences.dart';

class SessionManager {
  static const String loginKey = "isLoggedIn";
  static const String userIdKey = "userId";

  static Future<void> login(int userId) async {
    final prefs = await SharedPreferences.getInstance();

    await prefs.setBool(loginKey, true);
    await prefs.setInt(userIdKey, userId);
  }

  static Future<void> logout() async {
    final prefs = await SharedPreferences.getInstance();

    await prefs.setBool(loginKey, false);
    await prefs.remove(userIdKey);
  }

  static Future<bool> isLoggedIn() async {
    final prefs = await SharedPreferences.getInstance();

    return prefs.getBool(loginKey) ?? false;
  }

  static Future<int?> getUserId() async {
    final prefs = await SharedPreferences.getInstance();

    return prefs.getInt(userIdKey);
  }
}