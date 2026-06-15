import 'package:allflow/core/theme/app_spacing.dart';

abstract final class AppTaskStackTokens {
  const AppTaskStackTokens._();

  static const int pinnedVisibleCount = 2;
  static const int maxCollapsedItems = 3;
  static const double expandedItemStride = AppSpacing.xl +
      AppSpacing.sm +
      AppSpacing.md2 +
      AppSpacing.sm2 * 2 +
      AppSpacing.sm;
  static const double backCardOffset = AppSpacing.sm;
  static const double expandedFadeStart = 0.2;
  static const double secondCardScale = 0.97;
  static const double thirdCardScale = 0.94;
  static const double secondCardOpacity = 0.82;
  static const double thirdCardOpacity = 0.64;
  static const double motionEndpointTolerance = 0.001;
  static const double collapseControlTopPadding = AppSpacing.sm;
  static const double collapseControlTapSize = AppSpacing.xl;
  static const double collapseControlIconSize = AppSpacing.md2;
  static const double taskStackBounce = 0.22;
  static const Duration taskStackExpand = Duration(milliseconds: 360);
}
