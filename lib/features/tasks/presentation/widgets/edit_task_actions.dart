import 'package:allflow/core/theme/app_colors.dart';
import 'package:allflow/core/theme/app_radius.dart';
import 'package:allflow/core/theme/app_typography.dart';
import 'package:flutter/material.dart';

class EditTaskActions extends StatelessWidget {
  const EditTaskActions({super.key, required this.isDark, required this.label, required this.onPressed});

  final bool isDark;
  final String label;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      height: 52,
      child: ElevatedButton(
        onPressed: onPressed,
        style: ElevatedButton.styleFrom(
          backgroundColor: isDark ? AppColors.darkPrimary : AppColors.primary,
          foregroundColor: Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppRadius.pill),
          ),
          elevation: 0,
        ),
        child: Text(
          label,
          style: AppTypography.button.copyWith(color: Colors.white),
        ),
      ),
    );
  }
}
