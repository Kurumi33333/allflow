import 'package:allflow/core/theme/app_action_tokens.dart';
import 'package:allflow/shared/widgets/actions/app_chip.dart';
import 'package:flutter/material.dart';

enum AppTagChipVariant { neutral, course, important, danger, success }

class AppTagChip extends StatelessWidget {
  const AppTagChip({
    super.key,
    required this.label,
    required this.selected,
    this.onTap,
    this.leading,
    this.variant = AppTagChipVariant.neutral,
  });

  final String label;
  final bool selected;
  final VoidCallback? onTap;
  final Widget? leading;
  final AppTagChipVariant variant;

  @override
  Widget build(BuildContext context) {
    return AppChip(
      label: label,
      selected: selected,
      onTap: onTap,
      leading: leading,
      size: AppActionSize.md,
      variant: switch (variant) {
        AppTagChipVariant.neutral => AppChipVariant.neutral,
        AppTagChipVariant.course => AppChipVariant.course,
        AppTagChipVariant.important => AppChipVariant.important,
        AppTagChipVariant.danger => AppChipVariant.danger,
        AppTagChipVariant.success => AppChipVariant.success,
      },
    );
  }
}
