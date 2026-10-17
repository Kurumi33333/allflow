import 'package:allflow/core/theme/app_spacing.dart';

abstract final class InboxPageTokens {
  const InboxPageTokens._();

  static const int completedPageSize = 5;
  static const int completedLoadMoreStep = 5;
  static const double overdueAccentAlpha = 0.9;
  static const double cardBorderAlpha = 0.55;
  static const double cardRadius = AppSpacing.md4;

  static const double groupRadius = AppSpacing.lg;
  static const double groupRowInset = AppSpacing.xs2;
}
