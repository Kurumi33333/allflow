import 'package:allflow/core/theme/app_motion.dart';
import 'package:allflow/core/theme/app_spacing.dart';

abstract final class AppBottomPanelTokens {
  const AppBottomPanelTokens._();

  static const double barrierOpacity = 0.28;
  static const double maxHeightFactor = 0.72;
  static const double fixedHeightMaxFactor = 1;
  static const double dismissDragFraction = 0.28;
  static const double dismissVelocity = 700;
  static const double dragHandleWidth = 36;
  static const double dragHandleHeight = 4;
  static const double recurrencePickerHeight = 420;
  static const double dragHandleTouchHeight =
      dragHandleHeight + AppSpacing.sm * 2;
  static const double motionBounce = 0.12;
  static const Duration motionDuration = AppMotion.normal;
}
