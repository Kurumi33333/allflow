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
import 'package:allflow/shared/widgets/app_source_text_dialog.dart';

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
    final colors = AppColors.of(context);
    final displayText = sourceText.trim();
    final isLongSource =
        displayText.runes.length > _sourcePreviewCharacterThreshold;

    return Container(
      padding: const EdgeInsets.all(AppSpacing.cardPaddingLarge),
      decoration: ShapeDecoration(
        color: colors.primary,
        shape: AppShapes.smoothRect(AppRadius.card),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(
            AppIcons.description_outlined,
            color: colors.primaryForeground.withValues(alpha: 0.8),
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
                    color: colors.primaryForeground.withValues(alpha: 0.7),
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  displayText,
                  style: AppTypography.bodyMedium.copyWith(
                    color: colors.primaryForeground,
                  ),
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
                          color:
                              colors.primaryForeground.withValues(alpha: 0.68),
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
                            ? colors.primaryForeground
                            : colors.primaryForeground.withValues(alpha: 0.92),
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
    await showAppSourceTextDialog(
      context,
      title: '原始内容',
      text: displayText,
    );
  }
}
