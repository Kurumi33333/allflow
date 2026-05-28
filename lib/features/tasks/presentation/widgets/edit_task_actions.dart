import 'package:allflow/shared/widgets/actions/app_button.dart';
import 'package:flutter/material.dart';

class EditTaskActions extends StatelessWidget {
  const EditTaskActions(
      {super.key,
      required this.isDark,
      required this.label,
      required this.onPressed});

  final bool isDark;
  final String label;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return AppButton(
      label: label,
      onPressed: onPressed,
    );
  }
}
