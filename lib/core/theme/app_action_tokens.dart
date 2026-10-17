import 'package:allflow/core/theme/app_radius.dart';
import 'package:allflow/core/theme/app_motion.dart';
import 'package:allflow/core/theme/app_shapes.dart';
import 'package:allflow/core/theme/app_spacing.dart';
import 'package:flutter/material.dart';

enum AppActionVariant { primary, secondary, tertiary, danger, neutral }

enum AppActionSize { sm, md, lg }

enum AppIconButtonShape { circle, roundedRect }

abstract final class AppActionTokens {
  const AppActionTokens._();

  static const double iconBtnSizeSm = 40;
  static const double iconBtnSizeMd = 48;
  static const double iconBtnSizeLg = 56;
  static const double iconBtnSizeXl = 60;
  static const double inlineSearchCollapsedWidth = iconBtnSizeMd;
  static const double inlineSearchExpandedWidth = 240;
  static const double inlineSearchHeight = iconBtnSizeMd;
  static const double inlineSearchFieldMinWidth = 120;
  static const double inlineSearchFieldGap = AppSpacing.sm;
  static const double inlineSearchFieldRadius = AppRadius.input;
  static const Duration inlineSearchDebounce = AppMotion.inlineSearchDebounce;
  static const double pressInkAlpha = 0.10;

  static const double iconBtnIconSizeSm = 18;
  static const double iconBtnIconSizeMd = 20;
  static const double iconBtnIconSizeLg = 24;

  static const double settingsRowHeight = 56;
  static const double settingsDividerIndent = 62;
  static const double editTaskControlMinHeight = 52;

  static const double captureFabSize = 56;
  static const double captureFabIconSize = 28;
  static const double captureFabExpandedMaxWidth = 420;
  static const double captureFabShadowAlpha = 0.22;
  static const double captureFabShadowBlurRadius = 12;
  static const Offset captureFabShadowOffset = Offset(0, 3);

  static double buttonHeight(AppActionSize size) {
    return switch (size) {
      AppActionSize.sm => 42,
      AppActionSize.md => 52,
      AppActionSize.lg => 62,
    };
  }

  static double buttonRadius(AppActionSize size) {
    return switch (size) {
      AppActionSize.sm => AppRadius.dialogAction,
      AppActionSize.md => AppRadius.sm,
      AppActionSize.lg => AppRadius.button,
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
      AppActionSize.sm => iconBtnSizeSm,
      AppActionSize.md => iconBtnSizeMd,
      AppActionSize.lg => iconBtnSizeLg,
    };
  }

  static double iconSize(AppActionSize size) {
    return switch (size) {
      AppActionSize.sm => iconBtnIconSizeSm,
      AppActionSize.md => iconBtnIconSizeMd,
      AppActionSize.lg => iconBtnIconSizeLg,
    };
  }

  static double segmentedHeight(AppActionSize size) {
    return switch (size) {
      AppActionSize.sm => 44,
      AppActionSize.md => 56,
      AppActionSize.lg => 64,
    };
  }

  static ShapeBorder borderForShape(
      AppIconButtonShape shape, AppActionSize size,
      {BorderSide side = BorderSide.none}) {
    return switch (shape) {
      AppIconButtonShape.circle => AppShapes.circle(side: side),
      AppIconButtonShape.roundedRect => AppShapes.smoothRect(
          size == AppActionSize.sm ? AppRadius.sm : AppRadius.button,
          side: side,
        ),
    };
  }
}
