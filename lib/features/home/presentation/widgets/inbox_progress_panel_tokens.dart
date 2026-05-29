import 'package:allflow/core/theme/app_spacing.dart';

abstract final class InboxProgressPanelTokens {
  const InboxProgressPanelTokens._();

  static const double compactWidthThreshold = 350;

  static const double compactCardPadding = AppSpacing.md3;
  static const double regularCardPadding = AppSpacing.md;

  static const double compactRingSize = AppSpacing.xxl + AppSpacing.sm;
  static const double regularRingSize = AppSpacing.xxl + AppSpacing.md;

  static const double compactHorizontalGap = AppSpacing.md3;
  static const double regularHorizontalGap = AppSpacing.md;
  static const double compactSectionGap = AppSpacing.xs;
  static const double regularSectionGap = AppSpacing.sm;
  static const double compactDividerGap = AppSpacing.sm;
  static const double regularDividerGap = AppSpacing.md3;

  static const double compactDividerHeight = AppSpacing.xl;
  static const double regularDividerHeight = AppSpacing.xl + AppSpacing.xs;

  static const double compactHintVerticalPadding = AppSpacing.sm;
  static const double regularHintVerticalPadding = AppSpacing.md3;
  static const double compactHintIconBox = AppSpacing.xl + AppSpacing.xs;
  static const double regularHintIconBox = AppSpacing.xl + AppSpacing.sm;
  static const double compactHintIconSize = AppSpacing.md;
  static const double regularHintIconSize = AppSpacing.md3 + AppSpacing.sm;

  static const double compactCountIconCircle = AppSpacing.lg;
  static const double regularCountIconCircle = AppSpacing.xl;
  static const double countIconOpacity = 0.78;
  static const double countIconBackgroundOpacity = 0.65;

  static const double dividerOpacity = 0.45;

  static const double ringStrokeFactor = 0.085;
  static const double ringTextHeight = 1.0;
}
