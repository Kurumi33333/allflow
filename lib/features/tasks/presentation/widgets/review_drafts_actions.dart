import 'package:allflow/core/theme/app_action_tokens.dart';
import 'package:allflow/core/theme/app_colors.dart';
import 'package:allflow/core/theme/app_spacing.dart';
import 'package:allflow/l10n/app_localizations.dart';
import 'package:allflow/shared/widgets/actions/app_button.dart';
import 'package:flutter/material.dart';

class ReviewDraftsActions extends StatelessWidget {
  const ReviewDraftsActions({
    super.key,
    required this.isDark,
    required this.draftCount,
    required this.l10n,
    required this.onAddToTodo,
    required this.onPostToSpace,
  });

  final bool isDark;
  final int draftCount;
  final AppLocalizations l10n;
  final VoidCallback onAddToTodo;
  final VoidCallback onPostToSpace;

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
          SizedBox(
            child: AppButton(
              expand: true,
              onPressed: draftCount == 0 ? null : onAddToTodo,
              label: l10n.draftsAddToMyTodo,
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          Row(
            children: [
              Expanded(
                child: AppButton(
                  onPressed: draftCount == 0 ? null : onPostToSpace,
                  label: l10n.draftsPostToSpace,
                  variant: AppActionVariant.tertiary,
                  size: AppActionSize.lg,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
