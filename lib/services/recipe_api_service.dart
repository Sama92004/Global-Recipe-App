import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/recipe_model.dart';
import '../models/category_model.dart';
import '../utils/app_constants.dart';

/// ==========================================================
/// RecipeApiService
/// طبقة الـ Services المسؤولة عن كل الاتصال بالشبكة (REST API)
/// بنستخدم TheMealDB API (مجاني - لا يحتاج مفتاح حقيقي)
/// كل دالة هنا بترجع بيانات جاهزة (Models) مش JSON خام،
/// عشان الـ Providers والـ Screens ميهمهاش تفاصيل الـ API إطلاقاً
/// ==========================================================
class RecipeApiService {
  /// ---------- البحث عن وصفات بالاسم ----------
  /// لو النص فاضي، بيرجع أشهر النتائج الافتراضية
  Future<List<RecipeModel>> searchRecipes(String query) async {
    final uri = Uri.parse('${AppConstants.searchEndpoint}$query');
    return _fetchRecipesList(uri);
  }

  /// ---------- تصفية الوصفات حسب النوع (Category) ----------
  /// ملحوظة: endpoint الـ filter.php بيرجع بيانات مختصرة بس (بدون تفاصيل
  /// المكونات)، فلو المستخدم فتح تفاصيل وصفة هنجيبها كاملة بـ lookupById
  Future<List<RecipeModel>> filterByCategory(String category) async {
    final uri = Uri.parse('${AppConstants.filterByCategoryEndpoint}$category');
    return _fetchRecipesList(uri);
  }

  /// ---------- جلب تفاصيل وصفة كاملة عن طريق الـ ID ----------
  Future<RecipeModel?> getRecipeById(String id) async {
    final uri = Uri.parse('${AppConstants.lookupByIdEndpoint}$id');
    try {
      final response = await http.get(uri).timeout(AppConstants.apiTimeout);
      if (response.statusCode != 200) {
        throw Exception('فشل الاتصال بالخادم (${response.statusCode})');
      }
      final Map<String, dynamic> body = json.decode(response.body);
      final List<dynamic>? meals = body['meals'];
      if (meals == null || meals.isEmpty) return null;
      return RecipeModel.fromJson(meals.first as Map<String, dynamic>);
    } catch (e) {
      rethrow;
    }
  }

  /// ---------- جلب كل التصنيفات المتاحة ----------
  Future<List<CategoryModel>> getCategories() async {
    final uri = Uri.parse(AppConstants.categoriesEndpoint);
    try {
      final response = await http.get(uri).timeout(AppConstants.apiTimeout);
      if (response.statusCode != 200) {
        throw Exception('فشل الاتصال بالخادم (${response.statusCode})');
      }
      final Map<String, dynamic> body = json.decode(response.body);
      final List<dynamic> categories = body['categories'] ?? [];
      return categories
          .map((c) => CategoryModel.fromJson(c as Map<String, dynamic>))
          .toList();
    } catch (e) {
      rethrow;
    }
  }

  /// ---------- وصفة عشوائية (لميزة "فاجئني" الاختيارية) ----------
  Future<RecipeModel?> getRandomRecipe() async {
    final uri = Uri.parse(AppConstants.randomMealEndpoint);
    final list = await _fetchRecipesList(uri);
    return list.isNotEmpty ? list.first : null;
  }

  /// ---------- دالة مشتركة لتقليل تكرار الكود (DRY) ----------
  /// أي endpoint بيرجع شكل { "meals": [ ... ] } بيعدي من هنا
  Future<List<RecipeModel>> _fetchRecipesList(Uri uri) async {
    try {
      final response = await http.get(uri).timeout(AppConstants.apiTimeout);

      if (response.statusCode != 200) {
        throw Exception('فشل الاتصال بالخادم (${response.statusCode})');
      }

      final Map<String, dynamic> body = json.decode(response.body);
      final List<dynamic>? meals = body['meals'];

      if (meals == null) return []; // لا توجد نتائج مطابقة للبحث

      return meals
          .map((meal) => RecipeModel.fromJson(meal as Map<String, dynamic>))
          .toList();
    } catch (e) {
      // نرمي الاستثناء تاني عشان الـ Provider يقدر يمسكه ويعرض رسالة خطأ
      // مناسبة للمستخدم بدل ما التطبيق يقفل فجأة (Error Handling)
      rethrow;
    }
  }
}
