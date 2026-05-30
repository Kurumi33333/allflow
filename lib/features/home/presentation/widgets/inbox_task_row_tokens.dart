import 'package:allflow/core/theme/app_spacing.dart';

abstract final class InboxTaskRowTokens {
  const InboxTaskRowTokens._();

  static const double contentVerticalGap = AppSpacing.xs;
  static const double rowContentGap = AppSpacing.sm;
  static const double rowContentHorizontalInset = AppSpacing.micro;
  static const double checkboxTapTargetSize = AppSpacing.xl + AppSpacing.sm;
  static const double checkboxVisualSize = AppSpacing.md4;
  static const double checkboxCornerRadius = AppSpacing.xs;
  static const double checkboxCheckStrokeWidth = AppSpacing.micro;
  static const double checkboxCheckStartXFactor = 0.24;
  static const double checkboxCheckStartYFactor = 0.54;
  static const double checkboxCheckMidXFactor = 0.43;
  static const double checkboxCheckMidYFactor = 0.72;
  static const double checkboxCheckEndXFactor = 0.78;
  static const double checkboxCheckEndYFactor = 0.32;
  static const double checkboxLiftOffset = AppSpacing.micro;
}
