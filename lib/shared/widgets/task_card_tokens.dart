import 'package:allflow/core/theme/app_spacing.dart';

abstract final class TaskCardTokens {
  const TaskCardTokens._();

  static const double marginBottom = AppSpacing.sm;
  static const double paddingHorizontal = AppSpacing.md;
  static const double paddingVertical = AppSpacing.md3;
  static const double buttonTouchTarget = AppSpacing.xl + AppSpacing.md;
  static const double buttonSize = AppSpacing.xl;
  static const double buttonBorderWidth = 1.8;
  static const double buttonDoneBorderWidth = 1.8;
  static const double buttonIconSize = AppSpacing.md3 + AppSpacing.xs;
  static const double overdueBackgroundAlpha = 0.6;
  static const double overdueBorderAlpha = 0.45;
  static const double titleSpacing = AppSpacing.sm;
  static const double subtitleSpacing = AppSpacing.xs;
  static const double chevronSpacing = AppSpacing.xs;
  static const double chevronSize = AppSpacing.md + AppSpacing.xs;
}
