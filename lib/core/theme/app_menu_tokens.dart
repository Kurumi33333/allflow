import 'package:allflow/core/theme/app_action_tokens.dart';
import 'package:allflow/core/theme/app_motion.dart';
import 'package:allflow/core/theme/app_radius.dart';
import 'package:allflow/core/theme/app_spacing.dart';

abstract final class AppMenuTokens {
  const AppMenuTokens._();

  static const double panelWidth = AppActionTokens.iconBtnSizeMd * 4;
  static const double mobilePanelWidth =
      panelWidth + AppActionTokens.iconBtnSizeMd + AppSpacing.md;
  static const double panelRadius = AppRadius.pageOptionCard;
  static const double panelOffset = AppSpacing.sm;
  static const double panelPadding = AppSpacing.sm;
  static const double rowHeight = AppActionTokens.settingsRowHeight;
  static const double rowHorizontalPadding = AppSpacing.md;
  static const double iconTextGap = AppSpacing.sm;
  static const double anchorScale = AppMotion.recurrenceCustomPanelEnterScale;
}
