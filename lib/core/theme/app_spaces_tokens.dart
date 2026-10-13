import 'package:allflow/core/theme/app_icon_tokens.dart';
import 'package:allflow/core/theme/app_radius.dart';
import 'package:allflow/core/theme/app_spacing.dart';

abstract final class AppSpacesTokens {
  const AppSpacesTokens._();

  static const double cardRadius = AppRadius.pageOptionCard;
  static const double cardVerticalGap = AppSpacing.md;
  static const double cardAvatarSize = AppIconTokens.badgeSizeMd;
  static const double cardAvatarIconSize = AppIconTokens.iconSizeSm;
  static const double cardChevronSize = AppIconTokens.smPlus;
  static const double memberAvatarSize = 32;
  static const double memberAvatarOverlap = 12;
  static const double memberAvatarBorderWidth = 2;
  static const double memberOverflowAvatarSize = memberAvatarSize;
  static const int memberPreviewLimit = 3;
}
