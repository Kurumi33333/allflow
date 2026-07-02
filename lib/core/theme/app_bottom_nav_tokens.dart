import 'package:allflow/core/theme/app_action_tokens.dart';
import 'package:allflow/core/theme/app_icon_tokens.dart';
import 'package:allflow/core/theme/app_radius.dart';
import 'package:allflow/core/theme/app_spacing.dart';

abstract final class AppBottomNavTokens {
  const AppBottomNavTokens._();

  static const double barHeight = AppActionTokens.iconBtnSizeMd + AppSpacing.md;
  static const double barPadding = AppSpacing.xs2;
  static const double barBottomGap = AppSpacing.sm;
  static const double barHorizontalMargin = AppSpacing.pageHorizontal;
  static const double indicatorRadius = AppRadius.pill;
  static const double surfaceRadius = AppRadius.pill;
  static const double iconSize = AppIconTokens.iconSizeMd;
  static const double itemMinHeight = AppActionTokens.iconBtnSizeMd;
}
