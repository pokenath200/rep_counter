import 'package:shared_preferences/shared_preferences.dart';

class ThemeService {
  static late SharedPreferences _prefs;

  static Future<void> init() async {
    _prefs = await SharedPreferences.getInstance();
  }

  static Future<void> setDarkMode(bool isDark) async {
    await _prefs.setBool('dark_mode', isDark);
  }

  static Future<bool> isDarkMode() async {
    return _prefs.getBool('dark_mode') ?? false;
  }
}