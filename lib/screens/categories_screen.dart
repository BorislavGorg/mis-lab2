import 'package:material_ui/material_ui.dart';

import '../models/category.dart';
import '../services/meal_service.dart';
import '../widgets/category_card.dart';
import '../widgets/message_view.dart';
import '../widgets/random_meal_button.dart';
import '../widgets/search_field.dart';
import 'meals_screen.dart';

class CategoriesScreen extends StatefulWidget {
  final MealService service;

  const CategoriesScreen({super.key, required this.service});

  @override
  State<CategoriesScreen> createState() => _CategoriesScreenState();
}

class _CategoriesScreenState extends State<CategoriesScreen> {
  late Future<List<Category>> _categories;
  String _query = '';

  @override
  void initState() {
    super.initState();
    _categories = widget.service.getCategories();
  }

  void _retry() {
    setState(() {
      _categories = widget.service.getCategories();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Категории'),
        actions: [RandomMealButton(service: widget.service)],
      ),
      body: Column(
        children: [
          SearchField(
            hint: 'Пребарај категорија...',
            onChanged: (value) => setState(() => _query = value.trim()),
          ),
          Expanded(
            child: FutureBuilder<List<Category>>(
              future: _categories,
              builder: (context, snapshot) {
                if (snapshot.connectionState != ConnectionState.done) {
                  return const Center(child: CircularProgressIndicator());
                }
                if (snapshot.hasError) {
                  return MessageView.error(onRetry: _retry);
                }
                return _buildList(snapshot.data!);
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildList(List<Category> all) {
    final categories = all
        .where((c) => c.name.toLowerCase().contains(_query.toLowerCase()))
        .toList();

    if (categories.isEmpty) {
      return const MessageView(
        icon: Icons.search_off,
        message: 'Нема пронајдени категории',
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.fromLTRB(8, 0, 8, 8),
      itemCount: categories.length,
      itemBuilder: (context, i) {
        final category = categories[i];
        return CategoryCard(
          category: category,
          onTap: () {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) =>
                    MealsScreen(service: widget.service, category: category),
              ),
            );
          },
        );
      },
    );
  }
}
