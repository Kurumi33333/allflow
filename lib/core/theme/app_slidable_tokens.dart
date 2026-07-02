import 'package:allflow/core/theme/app_radius.dart';
import 'package:allflow/core/theme/app_spacing.dart';

abstract final class AppSlidableTokens {
  const AppSlidableTokens._();

  static const double rowRadius = AppRadius.taskCard;
  static const double cardBorderAlpha = 0.55;
  static const double capsuleHeight = AppSpacing.xxl;
  static const double capsuleGap = AppSpacing.sm2;
  static const double outerEdgeGap = capsuleGap;
  static const double actionShadowOutset = AppSpacing.xs;
  static const double capsuleIconSize = 18;
  static const double capsuleRevealScale = 0.0;

  static double actionPaneWidth(int actionCount) {
    return actionCount * capsuleHeight +
        actionCount * capsuleGap +
        outerEdgeGap +
        actionShadowOutset * 2;
  }
}
