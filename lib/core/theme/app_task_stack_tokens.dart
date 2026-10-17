import 'package:allflow/core/theme/app_spacing.dart';

abstract final class AppTaskStackTokens {
  const AppTaskStackTokens._();

  static const int pinnedVisibleCount = 2;
  static const int maxCollapsedItems = 3;
  // 当前分隔线任务行的实测 pitch 为 63dp；行间没有卡片底部间距。
  static const double expandedItemStride =
      AppSpacing.xxl + AppSpacing.md - AppSpacing.micro / 2;
  static const double backCardOffset = AppSpacing.sm;
  static const double backCardRadius = AppSpacing.md3;
  static const double expandedFadeStart = 0.2;
  static const double secondCardScale = 0.97;
  static const double thirdCardScale = 0.94;
  static const double secondCardOpacity = 0.82;
  static const double thirdCardOpacity = 0.64;
  static const double motionEndpointTolerance = 0.001;
  static const double collapseControlTopPadding = AppSpacing.sm;
  static const double collapseControlTapSize = AppSpacing.xl;
  static const double collapseControlIconSize = AppSpacing.md2;
  static const Duration taskStackExpand = Duration(milliseconds: 380);
}
