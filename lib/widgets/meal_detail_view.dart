import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';

import '../models/meal_detail.dart';
import 'ingredient_list.dart';
import 'meal_image.dart';

class MealDetailView extends StatelessWidget {
  final MealDetail meal;

  const MealDetailView({super.key, required this.meal});

  Future<void> _openYoutube(BuildContext context, String url) async {
    final messenger = ScaffoldMessenger.of(context);
    bool opened = false;
    try {
      opened = await launchUrl(
        Uri.parse(url),
        mode: LaunchMode.externalApplication,
      );
    } catch (_) {
      // Неуспехот се пријавува подолу.
    }
    if (!opened) {
      messenger.showSnackBar(
        const SnackBar(content: Text('Линкот не може да се отвори')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final String? youtubeUrl = meal.youtubeUrl;
    final String subtitle = [
      meal.category,
      meal.area,
    ].where((s) => s.isNotEmpty).join(' • ');

    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SizedBox(height: 280, child: MealImage(url: meal.thumbnail)),
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  meal.name,
                  style: textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
                if (subtitle.isNotEmpty) Text(subtitle),
                if (youtubeUrl != null) ...[
                  const SizedBox(height: 12),
                  FilledButton.icon(
                    onPressed: () => _openYoutube(context, youtubeUrl),
                    icon: const Icon(Icons.play_circle_fill),
                    label: const Text('Гледај на YouTube'),
                  ),
                ],
                const SizedBox(height: 20),
                Text('Состојки', style: textTheme.titleLarge),
                const SizedBox(height: 8),
                IngredientList(ingredients: meal.ingredients),
                const SizedBox(height: 20),
                Text('Инструкции', style: textTheme.titleLarge),
                const SizedBox(height: 8),
                Text(meal.instructions, style: const TextStyle(height: 1.5)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
