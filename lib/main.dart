import 'package:material_ui/material_ui.dart';

import 'screens/categories_screen.dart';
import 'services/meal_service.dart';

void main() {
  runApp(RecipesApp(service: MealService()));
}

class RecipesApp extends StatelessWidget {
  final MealService service;

  const RecipesApp({super.key, required this.service});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Рецепти',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepOrange),
        appBarTheme: const AppBarTheme(
          backgroundColor: Colors.deepOrange,
          foregroundColor: Colors.white,
        ),
      ),
      home: CategoriesScreen(service: service),
    );
  }
}
