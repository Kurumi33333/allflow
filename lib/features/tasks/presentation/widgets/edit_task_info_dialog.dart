import 'package:flutter/material.dart';

class EditTaskInfoDialog extends StatelessWidget {
  const EditTaskInfoDialog({super.key, required this.message});

  final String message;

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      content: Text(message),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).maybePop(),
          child: const Text('OK'),
        ),
      ],
    );
  }
}
