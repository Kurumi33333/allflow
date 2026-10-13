import 'package:allflow/core/theme/app_spacing.dart';
import 'package:allflow/core/theme/app_task_stack_tokens.dart';

abstract final class InboxTaskRowTokens {
  const InboxTaskRowTokens._();

  static const double contentVerticalGap = AppSpacing.none;
  static const double metaTextLift = AppSpacing.xs;
  static const double rowContentGap = AppSpacing.none;
  static const double rowHorizontalPadding = AppSpacing.xs2;
  static const double rowVerticalPadding = AppSpacing.xs;
  static const double checkboxTapTargetSize = AppSpacing.xl + AppSpacing.sm;
  static const double titleCenterBandHeight =
      checkboxTapTargetSize - AppSpacing.xs;
  static const double defaultSurfaceHeight =
      AppTaskStackTokens.expandedItemStride;
  static const double checkboxVisualSize = AppSpacing.md + AppSpacing.xs;
  static const double checkboxCornerRadius = AppSpacing.xs2;
  static const double checkboxCheckStrokeWidth = AppSpacing.micro;
  static const double checkboxCheckStartXFactor = 0.24;
  static const double checkboxCheckStartYFactor = 0.54;
  static const double checkboxCheckMidXFactor = 0.43;
  static const double checkboxCheckMidYFactor = 0.72;
  static const double checkboxCheckEndXFactor = 0.78;
  static const double checkboxCheckEndYFactor = 0.32;
  static const double checkboxLiftOffset = AppSpacing.micro;
  static const double checkboxVisualLiftDelta = AppSpacing.micro;
}
