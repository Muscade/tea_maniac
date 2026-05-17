import 'package:shared_preferences/shared_preferences.dart';

class PreferencesService {
  PreferencesService(this._prefs);

  final SharedPreferences _prefs;

  static Future<PreferencesService> create() async {
    final prefs = await SharedPreferences.getInstance();
    return PreferencesService(prefs);
  }

  // Sort order: 'newest' | 'name' | 'brand' | 'rating'
  String get sortBy => _prefs.getString('sortBy') ?? 'newest';
  Future<void> setSortBy(String value) => _prefs.setString('sortBy', value);

  // Theme: 'system' | 'light' | 'dark'
  String get themeMode => _prefs.getString('themeMode') ?? 'system';
  Future<void> setThemeMode(String value) =>
      _prefs.setString('themeMode', value);

  // Locale: 'ru' | 'en' | '' (system)
  String get locale => _prefs.getString('locale') ?? '';
  Future<void> setLocale(String value) => _prefs.setString('locale', value);
}
