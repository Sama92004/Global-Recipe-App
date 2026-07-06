
class RecipeModel {
  final String id;
  final String name;
  final String category;
  final String area;
  final String instructions;
  final String thumbnail;
  final String? youtubeUrl;
  final List<Ingredient> ingredients;

  RecipeModel({
    required this.id,
    required this.name,
    required this.category,
    required this.area,
    required this.instructions,
    required this.thumbnail,
    required this.ingredients,
    this.youtubeUrl,
  });

  factory RecipeModel.fromJson(Map<String, dynamic> json) {
    return RecipeModel(
      id: json['idMeal']?.toString() ?? '',
      name: json['strMeal']?.toString() ?? 'بدون اسم',
      category: json['strCategory']?.toString() ?? 'غير مصنّف',
      area: json['strArea']?.toString() ?? '',
      instructions: json['strInstructions']?.toString() ?? '',
      thumbnail: json['strMealThumb']?.toString() ?? '',
      youtubeUrl: json['strYoutube']?.toString(),
      ingredients: _extractIngredients(json),
    );
  }


  static List<Ingredient> _extractIngredients(Map<String, dynamic> json) {
    final List<Ingredient> result = [];
    for (int i = 1; i <= 20; i++) {
      final ingredientName = json['strIngredient$i']?.toString().trim();
      final measure = json['strMeasure$i']?.toString().trim();

      if (ingredientName != null && ingredientName.isNotEmpty) {
        result.add(
          Ingredient(
            name: ingredientName,
            measure: (measure == null || measure.isEmpty) ? '-' : measure,
          ),
        );
      }
    }
    return result;
  }
}


class Ingredient {
  final String name;
  final String measure;

  Ingredient({required this.name, required this.measure});
}
