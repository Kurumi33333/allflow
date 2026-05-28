import 'package:allflow/core/theme/app_radius.dart';
import 'package:allflow/core/theme/app_spacing.dart';
import 'package:flutter/material.dart';

enum AppActionVariant { primary, secondary, tertiary, danger, neutral }

enum AppActionSize { sm, md, lg }

enum AppIconButtonShape { circle, roundedRect }

abstract final class AppActionTokens {
  const AppActionTokens._();

  static double buttonHeight(AppActionSize size) {
    return switch (size) {
      AppActionSize.sm => 44,
      AppActionSize.md => 48,
      AppActionSize.lg => 52,
    };
  }

  static EdgeInsets buttonPadding(AppActionSize size) {
    return switch (size) {
      AppActionSize.sm => const EdgeInsets.symmetric(
          horizontal: AppSpacing.md, vertical: AppSpacing.sm),
      AppActionSize.md => const EdgeInsets.symmetric(
          horizontal: AppSpacing.lg, vertical: AppSpacing.sm),
      AppActionSize.lg => const EdgeInsets.symmetric(
          horizontal: AppSpacing.lg, vertical: AppSpacing.md3),
    };
  }

  static double iconButtonSize(AppActionSize size) {
    return switch (size) {
      AppActionSize.sm => 40,
      AppActionSize.md => 48,
      AppActionSize.lg => 56,
    };
  }

  static double iconSize(AppActionSize size) {
    return switch (size) {
      AppActionSize.sm => 18,
      AppActionSize.md => 20,
      AppActionSize.lg => 24,
    };
  }

  static double segmentedHeight(AppActionSize size) {
    return switch (size) {
      AppActionSize.sm => 40,
      AppActionSize.md => 44,
      AppActionSize.lg => 52,
    };
  }

  static BorderRadiusGeometry radiusForShape(
    AppIconButtonShape shape,
    AppActionSize size,
  ) {
    return switch (shape) {
      AppIconButtonShape.circle => BorderRadius.circular(AppRadius.pill),
      AppIconButtonShape.roundedRect => BorderRadius.circular(
          size == AppActionSize.sm ? AppRadius.sm : AppRadius.button,
        ),
    };
  }
}
