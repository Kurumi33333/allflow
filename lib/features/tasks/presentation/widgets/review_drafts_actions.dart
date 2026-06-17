import 'package:allflow/core/theme/app_action_tokens.dart';
import 'package:allflow/core/theme/app_colors.dart';
import 'package:allflow/core/theme/app_page_layout_tokens.dart';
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
    this.primaryLabel,
    this.showAddToTodo = true,
  });

  final bool isDark;
  final int draftCount;
  final AppLocalizations l10n;
  final VoidCallback onAddToTodo;
  final VoidCallback onPostToSpace;
  final String? primaryLabel;
  final bool showAddToTodo;

  @override
  Widget build(BuildContext context) {
    final surfaceColor =
        isDark ? AppColors.darkSurfaceRaised : AppColors.surfaceRaised;

    return Container(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.lg,
        AppSpacing.md,
        AppSpacing.lg,
        AppSpacing.xl,
      ),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            surfaceColor.withValues(
              alpha: AppPageLayoutTokens.bottomActionFadeTopOpacity,
            ),
            surfaceColor.withValues(
              alpha: AppPageLayoutTokens.bottomActionFadeMiddleOpacity,
            ),
            surfaceColor.withValues(
              alpha: AppPageLayoutTokens.bottomActionFadeBottomOpacity,
            ),
          ],
          stops: AppPageLayoutTokens.bottomActionFadeStops,
        ),
      ),
      child: Row(
        children: [
          if (showAddToTodo) ...[
            Expanded(
              child: AppButton(
                onPressed: draftCount == 0 ? null : onAddToTodo,
                label: l10n.draftsAddToMyTodo,
              ),
            ),
            const SizedBox(width: AppSpacing.md),
          ],
          Expanded(
            child: AppButton(
              onPressed: draftCount == 0 ? null : onPostToSpace,
              label: primaryLabel ?? l10n.draftsPostToSpace,
              variant: showAddToTodo
                  ? AppActionVariant.tertiary
                  : AppActionVariant.primary,
              size: AppActionSize.lg,
            ),
          ),
        ],
      ),
    );
  }
}
