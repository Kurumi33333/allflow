import 'package:allflow/core/theme/app_spacing.dart';

abstract final class InboxPageTokens {
  const InboxPageTokens._();

  static const int completedPageSize = 5;
  static const int completedLoadMoreStep = 5;
  static const double overdueAccentAlpha = 0.9;
  static const double cardBorderAlpha = 0.55;
  static const double cardRadius = AppSpacing.md4;

  static const double heroPadding = AppSpacing.cardPadding;
  static const double heroRadius = AppSpacing.lg;
  static const double heroHeadlineSize = 24;
  static const double heroProgressHeight = AppSpacing.xs2;
  static const double heroMutedAlpha = 0.78;
  static const double heroTrackAlpha = 0.24;
  static const double heroPillAlpha = 0.18;
  static const double heroShadowAlpha = 0.28;
  static const double groupRowInset = AppSpacing.xs2;
}
