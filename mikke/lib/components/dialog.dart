import 'package:flutter/material.dart';

import 'button.dart';

Future<bool> showShadConfirmDialog({
  required BuildContext context,
  required String title,
  required String message,
  String confirmLabel = 'OK',
  String cancelLabel = 'キャンセル',
  bool destructive = false,
}) async {
  final result = await showDialog<bool>(
    context: context,
    builder: (context) {
      return AlertDialog(
        backgroundColor: Colors.white,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
          side: const BorderSide(color: Color(0xFFE5E5E5)),
        ),
        title: Text(title, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700)),
        content: Text(message, style: const TextStyle(fontSize: 14, height: 1.45)),
        actionsPadding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
        actions: [
          ShadButton(
            label: cancelLabel,
            expand: false,
            variant: ShadButtonVariant.secondary,
            onPressed: () => Navigator.of(context).pop(false),
          ),
          ShadButton(
            label: confirmLabel,
            expand: false,
            variant: destructive ? ShadButtonVariant.destructive : ShadButtonVariant.primary,
            onPressed: () => Navigator.of(context).pop(true),
          ),
        ],
      );
    },
  );
  return result ?? false;
}
