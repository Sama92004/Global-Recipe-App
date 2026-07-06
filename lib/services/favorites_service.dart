import 'package:shared_preferences/shared_preferences.dart';

/// ==========================================================
/// FavoritesService
/// بيحفظ IDs الوصفات المفضلة محليًا على الجهاز، مربوطة بـ uid
/// المستخدم عشان كل مستخدم يشوف مفضلته هو بس
/// ==========================================================
class FavoritesService {
  static const _prefix = 'favorites_';

  Future<List<String>> getFavoriteIds(String uid) async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getStringList('$_prefix$uid') ?? [];
  }

  Future<void> toggleFavorite(String uid, String recipeId) async {
    final prefs = await SharedPreferences.getInstance();
    final key = '$_prefix$uid';
    final current = prefs.getStringList(key) ?? [];
    if (current.contains(recipeId)) {
      current.remove(recipeId);
    } else {
      current.add(recipeId);
    }
    await prefs.setStringList(key, current);
  }
}