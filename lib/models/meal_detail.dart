class Ingredient {
  final String name;
  final String measure;

  const Ingredient({required this.name, required this.measure});
}

/// Целосен рецепт.
class MealDetail {
  final String id;
  final String name;
  final String thumbnail;
  final String category;
  final String area;
  final String instructions;
  final String? youtubeUrl;
  final List<Ingredient> ingredients;

  const MealDetail({
    required this.id,
    required this.name,
    required this.thumbnail,
    required this.category,
    required this.area,
    required this.instructions,
    required this.youtubeUrl,
    required this.ingredients,
  });

  factory MealDetail.fromJson(Map<String, dynamic> json) {
    String text(String key) => (json[key] as String? ?? '').trim();

    // API-то ги враќа состојките како strIngredient1..20 и strMeasure1..20,
    // при што неискористените полиња се празни или null.
    final List<Ingredient> ingredients = [];
    for (int i = 1; i <= 20; i++) {
      final String name = text('strIngredient$i');
      if (name.isNotEmpty) {
        ingredients.add(Ingredient(name: name, measure: text('strMeasure$i')));
      }
    }

    final String youtube = text('strYoutube');

    return MealDetail(
      id: text('idMeal'),
      name: text('strMeal'),
      thumbnail: text('strMealThumb'),
      category: text('strCategory'),
      area: text('strArea'),
      instructions: text('strInstructions'),
      youtubeUrl: youtube.isEmpty ? null : youtube,
      ingredients: ingredients,
    );
  }
}
