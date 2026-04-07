import 'package:flutter/material.dart';

/// Окно с текстом ошибки; при [onRetry] показывается кнопка «Повторить».
Future<void> showAppErrorDialog(
  BuildContext context, {
  required String message,
  String title = 'Ошибка',
  VoidCallback? onRetry,
}) {
  final text = message.trim().isEmpty ? 'Неизвестная ошибка' : message.trim();
  return showDialog<void>(
    context: context,
    builder: (ctx) {
      return AlertDialog(
        title: Text(title),
        content: SingleChildScrollView(child: Text(text)),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text('OK'),
          ),
          if (onRetry != null)
            FilledButton(
              onPressed: () {
                Navigator.of(ctx).pop();
                onRetry();
              },
              child: const Text('Повторить'),
            ),
        ],
      );
    },
  );
}
