import 'dart:convert';

import 'package:http/http.dart' as http;

import '../models/category.dart';
import '../models/meal.dart';
import '../models/meal_detail.dart';

/// Комуникација со TheMealDB API.
class MealService {
  final http.Client _client;

  MealService({http.Client? client}) : _client = client ?? http.Client();

  Future<List<Category>> getCategories() async {
    final data = await _get('categories.php');
    return _list(data['categories']).map(Category.fromJson).toList();
  }

  Future<List<Meal>> getMealsByCategory(String category) async {
    final data = await _get('filter.php', {'c': category});
    return _list(data['meals']).map(Meal.fromJson).toList();
  }

  /// search.php пребарува низ сите категории, па резултатите
  /// се филтрираат за да останат само оние од избраната категорија.
  Future<List<Meal>> searchMeals(String query, String category) async {
    final data = await _get('search.php', {'s': query});
    return _list(data['meals'])
        .where((json) => json['strCategory'] == category)
        .map(Meal.fromJson)
        .toList();
  }

  Future<MealDetail> getMealById(String id) async {
    return _singleMeal(await _get('lookup.php', {'i': id}));
  }

  Future<MealDetail> getRandomMeal() async {
    return _singleMeal(await _get('random.php'));
  }

  Future<Map<String, dynamic>> _get(
    String endpoint, [
    Map<String, String>? params,
  ]) async {
    final uri = Uri.https(
      'www.themealdb.com',
      '/api/json/v1/1/$endpoint',
      params,
    );
    final response = await _client
        .get(uri)
        .timeout(const Duration(seconds: 15));
    if (response.statusCode != 200) {
      throw Exception('HTTP ${response.statusCode}');
    }
    return jsonDecode(utf8.decode(response.bodyBytes));
  }

  /// Кога нема резултати, API-то враќа null наместо празна листа.
  List<Map<String, dynamic>> _list(dynamic value) {
    return value is List ? value.cast<Map<String, dynamic>>() : [];
  }

  MealDetail _singleMeal(Map<String, dynamic> data) {
    final meals = _list(data['meals']);
    if (meals.isEmpty) {
      throw Exception('Рецептот не е пронајден');
    }
    return MealDetail.fromJson(meals.first);
  }
}
