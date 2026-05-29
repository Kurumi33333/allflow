import 'package:allflow/core/theme/app_action_tokens.dart';
import 'package:allflow/shared/widgets/actions/app_button.dart';
import 'package:flutter/material.dart';

class EditTaskInfoDialog extends StatelessWidget {
  const EditTaskInfoDialog({super.key, required this.message});

  final String message;

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      content: Text(message),
      actions: [
        AppButton(
          onPressed: () => Navigator.of(context).maybePop(),
          label: 'OK',
          variant: AppActionVariant.tertiary,
          size: AppActionSize.sm,
          expand: false,
        ),
      ],
    );
  }
}
