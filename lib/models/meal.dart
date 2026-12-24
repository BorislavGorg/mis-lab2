/// Скратени податоци за јадење, за приказ во grid.
class Meal {
  final String id;
  final String name;
  final String thumbnail;

  const Meal({required this.id, required this.name, required this.thumbnail});

  factory Meal.fromJson(Map<String, dynamic> json) {
    return Meal(
      id: json['idMeal'] ?? '',
      name: json['strMeal'] ?? '',
      thumbnail: json['strMealThumb'] ?? '',
    );
  }
}
