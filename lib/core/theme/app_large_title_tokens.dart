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
  static const double hairlineFadeStart = 0.78;
  static const double hairlineFadeRange = 0.22;
  static const double hairlineColorOpacity = 0.06;
  static const double extentEpsilon = 0.0001;
  static const double expandedContentBottomPadding = AppSpacing.md;
  static const double titleSubtitleGap = AppSpacing.xs;
  static const double actionGap = AppSpacing.sm;
  static const double horizontalPadding = AppSpacing.pageHorizontal;
  static const double actionSize = AppActionTokens.iconBtnSizeMd;
  static const double contentFadeHeight = AppSpacing.xxl;

  static double actionGroupWidth(int count) {
    if (count <= 0) return 0;
    return (count * actionSize) + ((count - 1) * actionGap);
  }
}
