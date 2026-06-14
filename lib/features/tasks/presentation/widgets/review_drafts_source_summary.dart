import 'package:allflow/core/theme/app_colors.dart';
import 'package:allflow/core/theme/app_action_tokens.dart';
import 'package:allflow/core/theme/app_radius.dart';
import 'package:allflow/core/theme/app_shapes.dart';
import 'package:allflow/core/theme/app_spacing.dart';
import 'package:allflow/core/theme/app_typography.dart';
import 'package:flutter/material.dart';
import 'package:allflow/core/theme/app_icon_tokens.dart';
import 'package:allflow/core/theme/app_icons.dart';
import 'package:allflow/shared/widgets/actions/app_button.dart';

const int _sourcePreviewMaxLines = 2;
const int _sourcePreviewCharacterThreshold = 80;

class ReviewDraftsSourceSummary extends StatelessWidget {
  const ReviewDraftsSourceSummary({
    super.key,
    required this.isDark,
    required this.title,
    required this.sourceText,
  });

  final bool isDark;
  final String title;
  final String sourceText;

  @override
  Widget build(BuildContext context) {
    final displayText = sourceText.trim();
    final isLongSource =
        displayText.runes.length > _sourcePreviewCharacterThreshold;

    return Container(
      padding: const EdgeInsets.all(AppSpacing.cardPaddingLarge),
      decoration: ShapeDecoration(
        color: isDark ? AppColors.darkPrimary : AppColors.primary,
        shape: AppShapes.smoothRect(AppRadius.card),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(
            AppIcons.description_outlined,
            color: Colors.white.withValues(alpha: 0.8),
            size: AppIconTokens.iconSizeSm,
          ),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: AppTypography.captionBold.copyWith(
                    color: Colors.white.withValues(alpha: 0.7),
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  displayText,
                  style: AppTypography.bodyMedium.copyWith(color: Colors.white),
                  maxLines: _sourcePreviewMaxLines,
                  overflow: TextOverflow.fade,
                ),
                const SizedBox(height: AppSpacing.sm),
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        '${displayText.runes.length} 字',
                        style: AppTypography.caption.copyWith(
                          color: Colors.white.withValues(alpha: 0.68),
                        ),
                      ),
                    ),
                    if (isLongSource)
                      AppButton(
                        onPressed: () =>
                            _showSourceTextDialog(context, displayText),
                        leading: Icon(AppIcons.visibility),
                        label: '查看全文',
                        variant: AppActionVariant.tertiary,
                        size: AppActionSize.sm,
                        expand: false,
                        backgroundColor: isDark
                            ? Colors.black.withValues(alpha: 0.18)
                            : Colors.white.withValues(alpha: 0.92),
                      ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _showSourceTextDialog(
    BuildContext context,
    String displayText,
  ) async {
    await showDialog<void>(
      context: context,
      builder: (ctx) {
        final isDark = Theme.of(ctx).brightness == Brightness.dark;
        return AlertDialog(
          backgroundColor:
              isDark ? AppColors.darkSurfaceRaised : AppColors.surfaceRaised,
          title: const Text('原始内容'),
          content: SizedBox(
            width: 520,
            child: SingleChildScrollView(
              child: SelectableText(
                displayText,
                style: AppTypography.bodyMedium.copyWith(
                  color: isDark
                      ? AppColors.darkTextPrimary
                      : AppColors.textPrimary,
                ),
              ),
            ),
          ),
          actions: [
            AppButton(
              onPressed: () => Navigator.of(ctx).pop(),
              label: '关闭',
              variant: AppActionVariant.tertiary,
              size: AppActionSize.sm,
              expand: false,
            ),
          ],
        );
      },
    );
  }
}
