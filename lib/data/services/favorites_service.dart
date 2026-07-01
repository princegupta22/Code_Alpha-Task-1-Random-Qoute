import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/quote_model.dart';
import '../../core/constants/app_constants.dart';

class FavoritesService {
  Future<SharedPreferences> get _prefs => SharedPreferences.getInstance();

  Future<List<Quote>> loadFavorites() async {
    final prefs = await _prefs;
    final list = prefs.getStringList(AppConstants.favoritesKey) ?? [];
    return list.map((e) => Quote.fromMap(jsonDecode(e) as Map<String, dynamic>)).toList();
  }

  Future<void> saveFavorites(List<Quote> favorites) async {
    final prefs = await _prefs;
    final list = favorites.map((q) => jsonEncode(q.toMap())).toList();
    await prefs.setStringList(AppConstants.favoritesKey, list);
  }

  Future<bool> loadThemeMode() async {
    final prefs = await _prefs;
    return prefs.getBool(AppConstants.themeModeKey) ?? false;
  }

  Future<void> saveThemeMode(bool isDark) async {
    final prefs = await _prefs;
    await prefs.setBool(AppConstants.themeModeKey, isDark);
  }
}
