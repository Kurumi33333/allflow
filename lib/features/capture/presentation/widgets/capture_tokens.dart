import 'package:allflow/core/theme/app_action_tokens.dart';

abstract final class CaptureTokens {
  const CaptureTokens._();

  static const double quickAddHeight = 58;
  static const double quickAddMaxHeight = 180;
  static const double quickAddCompactTextMaxHeight = 34;
  static const double quickAddExpandedTextMaxHeight = 116;
  static const double quickAddRadius = 26;
  static const double quickAddActionGapCompact = 6;
  static const int quickAddTextMaxLines = 5;
  static const int quickAddMaxInputLength = 4000;
  static const int quickAddExpandedInputThreshold = 24;
  static const Duration processingOverlayTickInterval =
      Duration(milliseconds: 200);

  static const double quickRoundActionSize = AppActionTokens.iconBtnSizeMd;
  static const double quickRoundActionIconSize =
      AppActionTokens.iconBtnIconSizeMd;
}
