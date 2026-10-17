import 'package:allflow/core/theme/app_spacing.dart';

abstract final class AppStatTileTokens {
  const AppStatTileTokens._();

  static const double radius = AppSpacing.md4;
  static const double padding = AppSpacing.md3;
  static const double iconCircle = AppSpacing.xl - AppSpacing.xs;
  static const double countSize = 26;

  static const double compactPadding = AppSpacing.sm;
  static const double compactIconCircle = AppSpacing.lg - AppSpacing.micro;
  static const double compactCountSize = 20;
}
