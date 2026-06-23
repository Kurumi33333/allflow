import 'package:allflow/core/theme/app_action_tokens.dart';
import 'package:allflow/core/theme/app_spacing.dart';

abstract final class AppLargeTitleTokens {
  const AppLargeTitleTokens._();

  static const double expandedHeight = 152;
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
  static const double topFadeTailExtent = AppSpacing.md4;
  static const double topFadeOverlayExtent =
      topFadeSolidExtent + topFadeTailExtent;
  static const double topFadeContentExtent = expandedHeight + AppSpacing.lg;

  static double actionGroupWidth(int count) {
    if (count <= 0) return 0;
    return (count * actionSize) + ((count - 1) * actionGap);
  }
}
