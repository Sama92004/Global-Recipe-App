import 'package:flutter/foundation.dart';
import '../models/recipe_model.dart';
import '../models/category_model.dart';
import '../services/recipe_api_service.dart';
import '../services/favorites_service.dart';

/// ==========================================================
/// ViewState
/// حالة الشاشة الحالية (بنستخدمها بدل ما نتحكم بـ Booleans كتير
/// زي isLoading و hasError و isEmpty في نفس الوقت)
/// ==========================================================
enum ViewState { initial, loading, loaded, empty, error }

/// ==========================================================
/// RecipeProvider
/// المسؤول عن إدارة حالة الوصفات: البحث، التصفية بالتصنيف،
/// وتفاصيل الوصفة المختارة. بيستخدم RecipeApiService في الخلفية
/// وبيبلّغ الواجهات (Home / Details) بأي تحديث عن طريق notifyListeners
/// ==========================================================
class RecipeProvider extends ChangeNotifier {
  final RecipeApiService _apiService = RecipeApiService();

  final FavoritesService _favoritesService = FavoritesService();
  Set<String> _favoriteIds = {};
  List<RecipeModel> _favoriteRecipesList = [];
  bool _isFavoritesLoading = false;

  Set<String> get favoriteIds => _favoriteIds;
  List<RecipeModel> get favoriteRecipesList => _favoriteRecipesList;
  bool get isFavoritesLoading => _isFavoritesLoading;

  /// هل الوصفة دي محفوظة في المفضلة؟
  bool isFavorite(String recipeId) => _favoriteIds.contains(recipeId);

  /// تحميل IDs المفضلة بتاعة المستخدم الحالي (نستخدمها عشان نلوّن
  /// نجمة المفضلة صح في الشاشة الرئيسية)
  Future<void> loadFavorites(String uid) async {
    final ids = await _favoritesService.getFavoriteIds(uid);
    _favoriteIds = ids.toSet();
    notifyListeners();
  }

  /// إضافة/إزالة وصفة من المفضلة
  Future<void> toggleFavorite(String uid, String recipeId) async {
    await _favoritesService.toggleFavorite(uid, recipeId);
    if (_favoriteIds.contains(recipeId)) {
      _favoriteIds.remove(recipeId);
    } else {
      _favoriteIds.add(recipeId);
    }
    notifyListeners();
  }

  /// تحميل تفاصيل كل الوصفات المفضلة (نستخدمها في شاشة المفضلة)
  Future<void> loadFavoriteRecipesDetails(String uid) async {
    _isFavoritesLoading = true;
    notifyListeners();

    await loadFavorites(uid);
    final List<RecipeModel> results = [];
    for (final id in _favoriteIds) {
      try {
        final recipe = await _apiService.getRecipeById(id);
        if (recipe != null) results.add(recipe);
      } catch (_) {
        // نتجاهل أي وصفة فشل تحميلها بدل ما نوقف الشاشة كلها
      }
    }
    _favoriteRecipesList = results;
    _isFavoritesLoading = false;
    notifyListeners();
  }

  // ---------------- حالة قائمة الوصفات (Home Screen) ----------------
  List<RecipeModel> _recipes = [];
  ViewState _state = ViewState.initial;
  String? _errorMessage;

  // ---------------- حالة التصنيفات (Filter) ----------------
  List<CategoryModel> _categories = [];
  String? _selectedCategory;

  // ---------------- حالة تفاصيل وصفة واحدة (Details Screen) ----------------
  RecipeModel? _selectedRecipe;
  bool _isDetailsLoading = false;

  // ---------------- Getters ----------------
  List<RecipeModel> get recipes => _recipes;
  ViewState get state => _state;
  String? get errorMessage => _errorMessage;
  List<CategoryModel> get categories => _categories;
  String? get selectedCategory => _selectedCategory;
  RecipeModel? get selectedRecipe => _selectedRecipe;
  bool get isDetailsLoading => _isDetailsLoading;

  /// -------- البحث عن وصفات باسم معيّن --------
  Future<void> searchRecipes(String query) async {
    _selectedCategory = null; // البحث بالاسم بيلغي فلتر التصنيف
    _state = ViewState.loading;
    notifyListeners();

    try {
      final results = query.trim().isEmpty
          ? await _apiService.searchRecipes('') // نتائج افتراضية
          : await _apiService.searchRecipes(query.trim());

      _recipes = results;
      _state = results.isEmpty ? ViewState.empty : ViewState.loaded;
    } catch (e) {
      _errorMessage = 'تعذّر تحميل الوصفات، تحقق من اتصال الإنترنت';
      _state = ViewState.error;
    }
    notifyListeners();
  }

  /// -------- تصفية الوصفات حسب النوع (زي Seafood, Dessert...) --------
  Future<void> filterByCategory(String category) async {
    _selectedCategory = category;
    _state = ViewState.loading;
    notifyListeners();

    try {
      final results = await _apiService.filterByCategory(category);
      _recipes = results;
      _state = results.isEmpty ? ViewState.empty : ViewState.loaded;
    } catch (e) {
      _errorMessage = 'تعذّر تحميل الوصفات، تحقق من اتصال الإنترنت';
      _state = ViewState.error;
    }
    notifyListeners();
  }

  /// -------- إلغاء التصفية والرجوع لكل الوصفات --------
  void clearFilter() {
    _selectedCategory = null;
    searchRecipes('');
  }

  /// -------- تحميل قائمة التصنيفات مرة واحدة عند فتح التطبيق --------
  Future<void> loadCategories() async {
    try {
      _categories = await _apiService.getCategories();
      notifyListeners();
    } catch (e) {
      // فشل تحميل التصنيفات مش لازم يوقف التطبيق بالكامل،
      // فبنكتفي بتسجيل الخطأ في الـ Console من غير ما نغيّر الـ state العام
      debugPrint('Failed to load categories: $e');
    }
  }

  /// -------- جلب تفاصيل وصفة كاملة عند الدخول على Details Screen --------
  Future<void> loadRecipeDetails(String id) async {
    _isDetailsLoading = true;
    _selectedRecipe = null;
    notifyListeners();

    try {
      _selectedRecipe = await _apiService.getRecipeById(id);
    } catch (e) {
      _errorMessage = 'تعذّر تحميل تفاصيل الوصفة';
    }

    _isDetailsLoading = false;
    notifyListeners();
  }
}
