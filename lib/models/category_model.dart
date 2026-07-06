/// ==========================================================
/// CategoryModel
/// بيمثل تصنيف الأكل (زي Seafood, Dessert, Vegetarian...)
/// بنستخدمه في ميزة "التصفية حسب نوع الطعام" المطلوبة في المواصفات
/// ==========================================================
class CategoryModel {
  final String id;
  final String name;
  final String thumbnail;
  final String description;

  CategoryModel({
    required this.id,
    required this.name,
    required this.thumbnail,
    required this.description,
  });

  factory CategoryModel.fromJson(Map<String, dynamic> json) {
    return CategoryModel(
      id: json['idCategory']?.toString() ?? '',
      name: json['strCategory']?.toString() ?? '',
      thumbnail: json['strCategoryThumb']?.toString() ?? '',
      description: json['strCategoryDescription']?.toString() ?? '',
    );
  }
}
