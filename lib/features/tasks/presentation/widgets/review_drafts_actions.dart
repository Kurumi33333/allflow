import 'package:allflow/core/theme/app_colors.dart';
import 'package:allflow/core/theme/app_radius.dart';
import 'package:allflow/core/theme/app_spacing.dart';
import 'package:allflow/core/theme/app_typography.dart';
import 'package:allflow/l10n/app_localizations.dart';
import 'package:flutter/material.dart';

class ReviewDraftsActions extends StatelessWidget {
  const ReviewDraftsActions({
    super.key,
    required this.isDark,
    required this.draftCount,
    required this.l10n,
    required this.onAddToTodo,
    required this.onPostToSpace,
    required this.onConfirmAll,
  });

  final bool isDark;
  final int draftCount;
  final AppLocalizations l10n;
  final VoidCallback onAddToTodo;
  final VoidCallback onPostToSpace;
  final VoidCallback onConfirmAll;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.lg,
        AppSpacing.md,
        AppSpacing.lg,
        AppSpacing.xl,
      ),
      decoration: BoxDecoration(
        color: isDark ? AppColors.darkSurfaceRaised : Colors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.06),
            blurRadius: 16,
            offset: const Offset(0, -4),
          ),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            children: [
              Expanded(
                child: OutlinedButton(
                  onPressed: draftCount == 0 ? null : onAddToTodo,
                  style: OutlinedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(AppRadius.pill),
                    ),
                  ),
                  child: Text(
                    l10n.draftsAddToMyTodo,
                    style: AppTypography.button.copyWith(
                      color: isDark ? AppColors.darkTextPrimary : AppColors.textPrimary,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: OutlinedButton(
                  onPressed: draftCount == 0 ? null : onPostToSpace,
                  style: OutlinedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(AppRadius.pill),
                    ),
                  ),
                  child: Text(
                    l10n.draftsPostToSpace,
                    style: AppTypography.button.copyWith(
                      color: isDark ? AppColors.darkTextPrimary : AppColors.textPrimary,
                    ),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.md),
          SizedBox(
            width: double.infinity,
            height: 52,
            child: ElevatedButton(
              onPressed: draftCount == 0 ? null : onConfirmAll,
              style: ElevatedButton.styleFrom(
                backgroundColor: isDark ? AppColors.darkPrimary : AppColors.primary,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(AppRadius.pill),
                ),
                elevation: 0,
              ),
              child: Text(
                l10n.draftsConfirmAll,
                style: AppTypography.button.copyWith(color: Colors.white),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
