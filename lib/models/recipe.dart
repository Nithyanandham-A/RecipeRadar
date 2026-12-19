
class Recipe {
  final String id;
  final String name;
  final String category;
  final String area;
  final String imageUrl;
  final List<String> ingredients;
  final String instructions;

  const Recipe({
    required this.id,
    required this.name,
    required this.category,
    required this.area,
    required this.imageUrl,
    required this.ingredients,
    required this.instructions,
  });

  factory Recipe.fromJson(Map<String, dynamic> json) {
    final List<String> ingredients = [];

    for (int i = 1; i <= 20; i++) {
      final ingredient =
          json['strIngredient$i']?.toString().trim() ?? '';

      final measure =
          json['strMeasure$i']?.toString().trim() ?? '';

      if (ingredient.isNotEmpty) {
        ingredients.add(
          measure.isNotEmpty
              ? '$ingredient - $measure'
              : ingredient,
        );
      }
    }

    return Recipe(
      id: json['idMeal']?.toString() ?? '',
      name: json['strMeal']?.toString() ?? 'Unknown Recipe',
      category: json['strCategory']?.toString() ?? 'Uncategorized',
      area: json['strArea']?.toString() ?? 'Unknown',
      imageUrl: json['strMealThumb']?.toString() ?? '',
      ingredients: ingredients,
      instructions:
          json['strInstructions']?.toString() ?? '',
    );
  }
}
