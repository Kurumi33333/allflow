import 'package:allflow/core/theme/app_radius.dart';
import 'package:allflow/core/theme/app_spacing.dart';

abstract final class AppSlidableTokens {
  const AppSlidableTokens._();

  static const double rowRadius = AppRadius.taskCard;
  static const double cardBorderAlpha = 0.55;
  static const double hairlineThickness = 0.5;

  /// Layout height reserved for a row separator (same as the 1px border).
  static const double dividerExtent = 1;
  static const double capsuleHeight = AppSpacing.xxl;
  static const double labeledActionWidth =
      AppSpacing.xxl + AppSpacing.md + AppSpacing.sm;
  static const double capsuleGap = AppSpacing.sm2;
  static const double outerEdgeGap = capsuleGap;
  static const double actionShadowOutset = AppSpacing.xs;
  static const double capsuleIconSize = 18;
  static const double actionLabelGap = AppSpacing.xs2;
  static const double actionLabelHorizontalPadding = AppSpacing.sm;
  static const double capsuleRevealScale = 0.0;
  static const double labeledActionRevealScale = 0.82;

  static double actionPaneWidth(
    int actionCount, {
    double actionWidth = capsuleHeight,
  }) {
    return actionCount * actionWidth +
        actionCount * capsuleGap +
        outerEdgeGap +
        actionShadowOutset * 2;
  }
}
