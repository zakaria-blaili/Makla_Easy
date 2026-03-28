import 'package:shared_preferences/shared_preferences.dart';

class AppLaunchService {
  static const _key = 'hasSeenAuth';

  static Future<bool> hasSeenAuth() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(_key) ?? false;
  }

  static Future<void> setSeenAuth() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_key, true);
  }
}
