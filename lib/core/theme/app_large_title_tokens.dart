import 'package:allflow/core/theme/app_action_tokens.dart';
import 'package:allflow/core/theme/app_spacing.dart';

abstract final class AppLargeTitleTokens {
  const AppLargeTitleTokens._();

  static const double expandedHeight = 152;
  static const double compactExpandedHeight = 136;
  static const double collapsedHeight = 56;
  static const double largeTitleTranslation = 16;
  static const double largeTitleFadeMultiplier = 1.35;
  static const double navTitleFadeStart = 0.45;
  static const double navTitleFadeRange = 0.55;
  static const double extentEpsilon = 0.0001;
  static const double expandedContentBottomPadding = AppSpacing.md;
  static const double titleSubtitleGap = AppSpacing.xs;
  static const double actionGap = AppSpacing.sm;
  static const double horizontalPadding = AppSpacing.pageHorizontal;
  static const double actionSize = AppActionTokens.iconBtnSizeMd;
  static const double topFadeSolidExtent = collapsedHeight;
  static const double topFadeExpandedTailExtent = AppSpacing.md4;
  static const double topFadeCollapsedTailExtent = collapsedHeight;
  static const double topFadeTailExtent = topFadeExpandedTailExtent;
  static const double topFadeOverlayExtent =
      topFadeSolidExtent + topFadeTailExtent;
  static const double topFadeContentExtent = expandedHeight + AppSpacing.lg;
  static const double bottomEdgeBlurExtent = AppSpacing.lg;
  // 顶部边缘只有渐变遮罩、没有模糊，所以比之前（0.8 + 模糊）更不透明一些，
  // 保证状态栏下面滚过的内容不会干扰阅读。
  static const double topEdgeTintAlpha = 0.92;

  static double topFadeTailExtentFor(double collapseProgress) {
    final progress = collapseProgress.clamp(0.0, 1.0).toDouble();
    return topFadeExpandedTailExtent +
        (topFadeCollapsedTailExtent - topFadeExpandedTailExtent) * progress;
  }

  static double topFadeOverlayExtentFor(double collapseProgress) {
    return topFadeSolidExtent + topFadeTailExtentFor(collapseProgress);
  }

  static double actionGroupWidth(int count) {
    if (count <= 0) return 0;
    return (count * actionSize) + ((count - 1) * actionGap);
  }
}
