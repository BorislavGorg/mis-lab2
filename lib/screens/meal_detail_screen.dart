import 'package:material_ui/material_ui.dart';

import '../models/meal_detail.dart';
import '../services/meal_service.dart';
import '../widgets/meal_detail_view.dart';
import '../widgets/message_view.dart';

/// Детален рецепт. Ако [mealId] е null, се прикажува рандом рецепт.
class MealDetailScreen extends StatefulWidget {
  final MealService service;
  final String? mealId;

  const MealDetailScreen({super.key, required this.service, this.mealId});

  @override
  State<MealDetailScreen> createState() => _MealDetailScreenState();
}

class _MealDetailScreenState extends State<MealDetailScreen> {
  late Future<MealDetail> _meal;

  bool get _isRandom => widget.mealId == null;

  @override
  void initState() {
    super.initState();
    _meal = _fetch();
  }

  Future<MealDetail> _fetch() {
    final String? id = widget.mealId;
    return id == null
        ? widget.service.getRandomMeal()
        : widget.service.getMealById(id);
  }

  void _reload() {
    setState(() {
      _meal = _fetch();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(_isRandom ? 'Рецепт на денот' : 'Рецепт'),
        actions: [
          if (_isRandom)
            IconButton(
              icon: const Icon(Icons.refresh),
              tooltip: 'Друг рецепт',
              onPressed: _reload,
            ),
        ],
      ),
      body: FutureBuilder<MealDetail>(
        future: _meal,
        builder: (context, snapshot) {
          if (snapshot.connectionState != ConnectionState.done) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) {
            return MessageView.error(onRetry: _reload);
          }
          return MealDetailView(meal: snapshot.data!);
        },
      ),
    );
  }
}
