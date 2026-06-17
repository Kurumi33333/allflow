import 'package:allflow/core/theme/app_radius.dart';
import 'package:allflow/core/theme/app_spacing.dart';

abstract final class AppSkeletonTokens {
  const AppSkeletonTokens._();

  static const int taskRows = 3;
  static const double blockRadius = AppRadius.sm;
  static const double titleWidth = 160;
  static const double titleHeight = 22;
  static const double subtitleWidth = 96;
  static const double subtitleHeight = 14;
  static const double taskHeight = 72;
  static const double taskGap = AppSpacing.sm;
  static const double headerGap = AppSpacing.sm;
}
