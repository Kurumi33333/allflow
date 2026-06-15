import 'package:allflow/core/theme/app_spacing.dart';

abstract final class AppTaskStackTokens {
  const AppTaskStackTokens._();

  static const int pinnedVisibleCount = 2;
  static const int maxCollapsedItems = 3;
  // 真实卡片 pitch 实测 = 88（标题带 40 + meta行18 + padding 20 + 底gap sm8）。
  // 与 _buildExpandedList 的真实 Column pitch 对齐，避免展开动画落定时微跳。
  static const double expandedItemStride = AppSpacing.xl +
      AppSpacing.sm +
      AppSpacing.sm2 +
      AppSpacing.sm2 +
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
  static const double taskStackBounce = 0.12;
  static const double taskStackCollapseBounce = 0.0;
  static const Duration taskStackExpand = Duration(milliseconds: 380);
}
