import 'package:material_ui/material_ui.dart';

/// Порака на средина од екранот: празна листа или грешка.
class MessageView extends StatelessWidget {
  final IconData icon;
  final String message;
  final VoidCallback? onRetry;

  const MessageView({
    super.key,
    required this.icon,
    required this.message,
    this.onRetry,
  });

  const MessageView.error({super.key, required this.onRetry})
    : icon = Icons.wifi_off,
      message = 'Грешка при вчитување на податоците';

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 48, color: Colors.grey),
          const SizedBox(height: 8),
          Text(message),
          if (onRetry != null)
            TextButton(
              onPressed: onRetry,
              child: const Text('Обиди се повторно'),
            ),
        ],
      ),
    );
  }
}
