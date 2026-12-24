import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../models/category.dart';
import '../models/meal.dart';
import '../services/meal_service.dart';
import '../widgets/meal_grid_item.dart';
import '../widgets/message_view.dart';
import '../widgets/random_meal_button.dart';
import '../widgets/search_field.dart';
import 'meal_detail_screen.dart';

class MealsScreen extends StatefulWidget {
  final MealService service;
  final Category category;

  const MealsScreen({super.key, required this.service, required this.category});

  @override
  State<MealsScreen> createState() => _MealsScreenState();
}

class _MealsScreenState extends State<MealsScreen> {
  late Future<List<Meal>> _meals;
  Timer? _debounce;
  String _query = '';

  @override
  void initState() {
    super.initState();
    _meals = widget.service.getMealsByCategory(widget.category.name);
  }

  @override
  void dispose() {
    _debounce?.cancel();
    super.dispose();
  }

  /// Се чека кратко по последниот внес, за да не се праќа барање за секоја буква.
  void _onSearchChanged(String value) {
    _query = value.trim();
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 400), _load);
  }

  void _load() {
    setState(() {
      _meals = _query.isEmpty
          ? widget.service.getMealsByCategory(widget.category.name)
          : _search(_query);
    });
  }

  /// search.php враќа најмногу 25 јадења од сите категории, па неговите
  /// резултати се дополнуваат со совпаѓањата по име од целата категорија.
  Future<List<Meal>> _search(String query) async {
    final results = await Future.wait([
      widget.service.searchMeals(query, widget.category.name),
      widget.service.getMealsByCategory(widget.category.name),
    ]);
    final Map<String, Meal> byId = {
      for (final meal in results[0]) meal.id: meal,
      for (final meal in results[1])
        if (meal.name.toLowerCase().contains(query.toLowerCase()))
          meal.id: meal,
    };
    return byId.values.toList()..sort((a, b) => a.name.compareTo(b.name));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.category.name),
        actions: [RandomMealButton(service: widget.service)],
      ),
      body: Column(
        children: [
          SearchField(hint: 'Пребарај јадење...', onChanged: _onSearchChanged),
          Expanded(
            child: FutureBuilder<List<Meal>>(
              future: _meals,
              builder: (context, snapshot) {
                if (snapshot.connectionState != ConnectionState.done) {
                  return const Center(child: CircularProgressIndicator());
                }
                if (snapshot.hasError) {
                  return MessageView.error(onRetry: _load);
                }
                return _buildGrid(snapshot.data!);
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildGrid(List<Meal> meals) {
    if (meals.isEmpty) {
      return const MessageView(
        icon: Icons.search_off,
        message: 'Нема пронајдени јадења',
      );
    }

    return GridView.builder(
      padding: const EdgeInsets.fromLTRB(8, 0, 8, 8),
      gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
        maxCrossAxisExtent: 220,
        mainAxisSpacing: 8,
        crossAxisSpacing: 8,
        childAspectRatio: 0.8,
      ),
      itemCount: meals.length,
      itemBuilder: (context, i) {
        final meal = meals[i];
        return MealGridItem(
          meal: meal,
          onTap: () {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) =>
                    MealDetailScreen(service: widget.service, mealId: meal.id),
              ),
            );
          },
        );
      },
    );
  }
}
