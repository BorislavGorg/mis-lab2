import 'package:material_ui/material_ui.dart';

/// Слика од интернет, со икона ако вчитувањето не успее.
class MealImage extends StatelessWidget {
  final String url;
  final BoxFit fit;

  const MealImage({super.key, required this.url, this.fit = BoxFit.cover});

  @override
  Widget build(BuildContext context) {
    return Image.network(
      url,
      fit: fit,
      errorBuilder: (context, error, stackTrace) => const Center(
        child: Icon(Icons.restaurant, size: 40, color: Colors.grey),
      ),
    );
  }
}
