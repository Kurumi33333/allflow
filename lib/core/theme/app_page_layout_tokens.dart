import 'package:allflow/core/theme/app_action_tokens.dart';
import 'package:allflow/core/theme/app_spacing.dart';
import 'package:flutter/material.dart';

/// Page 顶部悬浮操作按钮与主内容的布局约束。
/// 新建 page 必须复用这里，禁止重复手写公式。
abstract final class AppPageLayoutTokens {
  const AppPageLayoutTokens._();

  static const double topOverlayOverlap = 30;
  static const double defaultBottomInsetExtra = 136;
  static const double headerActionContentGap = AppSpacing.md;
  static const double headerSectionContentGap = AppSpacing.sectionGap;
  static const List<double> edgeFadeStops = [0.0, 0.68, 1.0];
  static const double edgeFadeStrongOpacity = 0.92;
  static const double edgeFadeMiddleOpacity = 0.72;
  static const double edgeFadeTransparentOpacity = 0.0;
  static const List<double> edgeFadeOpacities = [
    edgeFadeStrongOpacity,
    edgeFadeMiddleOpacity,
    edgeFadeTransparentOpacity,
  ];
  static const List<double> bottomActionFadeStops = edgeFadeStops;
  static const double bottomActionFadeTopOpacity = edgeFadeTransparentOpacity;
  static const double bottomActionFadeMiddleOpacity = edgeFadeMiddleOpacity;
  static const double bottomActionFadeBottomOpacity = edgeFadeStrongOpacity;
  static const List<double> topActionFadeStops = edgeFadeStops;
  static const double topActionFadeTopOpacity = edgeFadeStrongOpacity;
  static const double topActionFadeMiddleOpacity = edgeFadeMiddleOpacity;
  static const double topActionFadeBottomOpacity = edgeFadeTransparentOpacity;

  static double bottomActionHeight() {
    return AppSpacing.md +
        AppActionTokens.buttonHeight(AppActionSize.lg) +
        AppSpacing.xl;
  }

  static double bottomActionListInset() {
    return bottomActionHeight() + AppSpacing.sectionGap;
  }

  static double topActionFadeHeight(
    BuildContext context, {
    required bool extendBodyBehindAppBar,
  }) {
    final contentInset = extendBodyBehindAppBar
        ? appBarHeaderActionContentInset(context)
        : appBarBodyHeaderActionContentInset();
    return contentInset + AppSpacing.sectionGap;
  }

  static double topOverlayInset(BuildContext context) {
    return MediaQuery.paddingOf(context).top +
        kToolbarHeight -
        AppSpacing.md -
        topOverlayOverlap;
  }

  static double bottomInset(
    BuildContext context, {
    double extra = defaultBottomInsetExtra,
  }) {
    return MediaQuery.paddingOf(context).bottom + extra;
  }

  static double headerActionContentInset(
    BuildContext context, {
    double gap = headerActionContentGap,
  }) {
    return topOverlayInset(context) + AppActionTokens.iconBtnSizeMd + gap;
  }

  static double appBarContentTopInset(
    BuildContext context, {
    double gap = headerSectionContentGap,
  }) {
    return MediaQuery.paddingOf(context).top + kToolbarHeight + gap;
  }

  static double appBarTopOverlayInset(
    BuildContext context, {
    double gap = AppSpacing.sm,
  }) {
    return MediaQuery.paddingOf(context).top + kToolbarHeight + gap;
  }

  static double appBarHeaderActionContentInset(
    BuildContext context, {
    double gap = headerActionContentGap,
  }) {
    return appBarTopOverlayInset(context) + AppActionTokens.iconBtnSizeMd + gap;
  }

  static double appBarBodyHeaderActionContentInset({
    double gap = headerActionContentGap,
  }) {
    return AppSpacing.sm + AppActionTokens.iconBtnSizeMd + gap;
  }

  static EdgeInsets topOverlayPadding(BuildContext context) {
    return EdgeInsets.only(
      top: topOverlayInset(context),
      left: AppSpacing.pageHorizontal,
      right: AppSpacing.pageHorizontal,
    );
  }

  static EdgeInsets appBarTopOverlayPadding(BuildContext context) {
    return EdgeInsets.only(
      top: appBarTopOverlayInset(context),
      left: AppSpacing.pageHorizontal,
      right: AppSpacing.pageHorizontal,
    );
  }

  static EdgeInsets appBarBodyTopOverlayPadding() {
    return const EdgeInsets.only(
      top: AppSpacing.sm,
      left: AppSpacing.pageHorizontal,
      right: AppSpacing.pageHorizontal,
    );
  }
}
