import 'package:allflow/core/theme/app_spacing.dart';

abstract final class TodayProgressPanelTokens {
  const TodayProgressPanelTokens._();

  static const double compactWidthThreshold = 350;
  static const double compactPanelHeight = 136;
  static const double regularPanelHeight = 156;

  static const double compactRingSize =
      AppSpacing.xxl + AppSpacing.lg + AppSpacing.sm;
  static const double regularRingSize =
      AppSpacing.xxl + AppSpacing.xl + AppSpacing.md;

  static const double compactHorizontalGap = AppSpacing.md;
  static const double regularHorizontalGap = AppSpacing.lg;
  static const double compactDividerGap = AppSpacing.sm;
  static const double regularDividerGap = AppSpacing.md;

  static const double compactDividerHeight = AppSpacing.xl + AppSpacing.sm;
  static const double regularDividerHeight = AppSpacing.xl + AppSpacing.md;

  static const double compactEmptyIconBox = 72;
  static const double regularEmptyIconBox = 84;
  static const double compactEmptyBadgeSize = 26;
  static const double regularEmptyBadgeSize = 30;
  static const double compactEmptyBadgeRight = -2;
  static const double regularEmptyBadgeRight = -4;
  static const double compactEmptyBadgeBottom = -1;
  static const double regularEmptyBadgeBottom = -2;
  static const double compactEmptyIconSize = 32;
  static const double regularEmptyIconSize = 38;

  static const double compactCountIconCircle = AppSpacing.lg;
  static const double regularCountIconCircle = AppSpacing.xl;
  static const double countIconOpacity = 0.78;
  static const double countIconBackgroundOpacity = 0.65;
  static const double badgeBorderWidth = 2;

  static const double ringStrokeFactor = 0.085;
  static const double ringTextHeight = 1.0;
}
