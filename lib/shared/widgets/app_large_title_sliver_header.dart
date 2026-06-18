import 'dart:math' as math;

import 'package:allflow/core/theme/app_colors.dart';
import 'package:allflow/core/theme/app_large_title_tokens.dart';
import 'package:allflow/core/theme/app_typography.dart';
import 'package:allflow/shared/widgets/app_edge_fade_overlay.dart';
import 'package:flutter/material.dart';

class AppLargeTitleSliverHeader extends StatelessWidget {
  const AppLargeTitleSliverHeader({
    super.key,
    required this.title,
    this.subtitle,
    this.leading,
    this.actions = const <Widget>[],
    this.expandedHeight = AppLargeTitleTokens.expandedHeight,
    this.collapsedHeight = AppLargeTitleTokens.collapsedHeight,
  }) : assert(expandedHeight >= collapsedHeight);

  static const largeTitleKey = Key('app-large-title');
  static const subtitleKey = Key('app-large-title-subtitle');
  static const navTitleKey = Key('app-large-title-nav-title');
  static const backgroundKey = Key('app-large-title-background');
  static const hairlineKey = Key('app-large-title-hairline');
  static const leadingKey = Key('app-large-title-leading');
  static const actionsKey = Key('app-large-title-actions');
  static const largeTitleTransformKey = Key('app-large-title-transform');

  static double hairlineOpacity({
    required double progress,
    required bool overlapsContent,
  }) {
    if (!overlapsContent) return 0;
    return ((progress - AppLargeTitleTokens.hairlineFadeStart) /
            AppLargeTitleTokens.hairlineFadeRange)
        .clamp(0.0, 1.0)
        .toDouble();
  }

  final String title;
  final String? subtitle;
  final Widget? leading;
  final List<Widget> actions;
  final double expandedHeight;
  final double collapsedHeight;

  @override
  Widget build(BuildContext context) {
    final topPadding = MediaQuery.paddingOf(context).top;
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    return SliverPersistentHeader(
      pinned: true,
      delegate: _AppLargeTitleHeaderDelegate(
        title: title,
        subtitle: subtitle,
        leading: leading,
        actions: actions,
        expandedHeight: expandedHeight,
        collapsedHeight: collapsedHeight,
        topPadding: topPadding,
        surfaceColor: isDark ? AppColors.darkSurface : AppColors.background,
        titleColor: isDark ? AppColors.darkTextPrimary : AppColors.textPrimary,
        subtitleColor:
            isDark ? AppColors.darkTextSecondary : AppColors.textSecondary,
        hairlineColor: theme.colorScheme.onSurface.withValues(
          alpha: AppLargeTitleTokens.hairlineColorOpacity,
        ),
      ),
    );
  }
}

class _AppLargeTitleHeaderDelegate extends SliverPersistentHeaderDelegate {
  const _AppLargeTitleHeaderDelegate({
    required this.title,
    required this.subtitle,
    required this.leading,
    required this.actions,
    required this.expandedHeight,
    required this.collapsedHeight,
    required this.topPadding,
    required this.surfaceColor,
    required this.titleColor,
    required this.subtitleColor,
    required this.hairlineColor,
  });

  final String title;
  final String? subtitle;
  final Widget? leading;
  final List<Widget> actions;
  final double expandedHeight;
  final double collapsedHeight;
  final double topPadding;
  final Color surfaceColor;
  final Color titleColor;
  final Color subtitleColor;
  final Color hairlineColor;

  @override
  double get minExtent => topPadding + collapsedHeight;

  @override
  double get maxExtent => topPadding + expandedHeight;

  @override
  Widget build(
    BuildContext context,
    double shrinkOffset,
    bool overlapsContent,
  ) {
    final collapseRange =
        math.max(maxExtent - minExtent, AppLargeTitleTokens.extentEpsilon);
    final progress = (shrinkOffset / collapseRange).clamp(0.0, 1.0).toDouble();
    final largeTitleOpacity =
        (1 - progress * AppLargeTitleTokens.largeTitleFadeMultiplier)
            .clamp(0.0, 1.0)
            .toDouble();
    final navTitleOpacity =
        ((progress - AppLargeTitleTokens.navTitleFadeStart) /
                AppLargeTitleTokens.navTitleFadeRange)
            .clamp(0.0, 1.0)
            .toDouble();
    final hairlineOpacity = AppLargeTitleSliverHeader.hairlineOpacity(
      progress: progress,
      overlapsContent: overlapsContent,
    );
    final hairlineHeight = 1 / MediaQuery.devicePixelRatioOf(context);
    final leadingWidth = leading == null ? 0.0 : AppLargeTitleTokens.actionSize;
    final actionsWidth = AppLargeTitleTokens.actionGroupWidth(actions.length);
    final sideReserve = AppLargeTitleTokens.horizontalPadding +
        math.max(leadingWidth, actionsWidth);

    return Stack(
      fit: StackFit.expand,
      children: [
        Opacity(
          key: AppLargeTitleSliverHeader.backgroundKey,
          opacity: progress,
          child: AppEdgeFadeOverlay(
            direction: AppEdgeFadeDirection.top,
            surfaceColor: surfaceColor,
          ),
        ),
        Positioned(
          left: 0,
          right: 0,
          top: topPadding,
          height: collapsedHeight,
          child: Stack(
            alignment: Alignment.center,
            children: [
              Positioned(
                left: sideReserve,
                right: sideReserve,
                top: 0,
                bottom: 0,
                child: Center(
                  child: Opacity(
                    key: AppLargeTitleSliverHeader.navTitleKey,
                    opacity: navTitleOpacity,
                    child: navTitleOpacity == 0
                        ? const SizedBox.shrink()
                        : Text(
                            title,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: AppTypography.navTitle.copyWith(
                              color: titleColor,
                            ),
                          ),
                  ),
                ),
              ),
              if (leading != null)
                Positioned(
                  key: AppLargeTitleSliverHeader.leadingKey,
                  left: AppLargeTitleTokens.horizontalPadding,
                  child: leading!,
                ),
              if (actions.isNotEmpty)
                Positioned(
                  key: AppLargeTitleSliverHeader.actionsKey,
                  right: AppLargeTitleTokens.horizontalPadding,
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      for (var index = 0; index < actions.length; index++) ...[
                        if (index > 0)
                          const SizedBox(
                            width: AppLargeTitleTokens.actionGap,
                          ),
                        actions[index],
                      ],
                    ],
                  ),
                ),
            ],
          ),
        ),
        Positioned(
          left: AppLargeTitleTokens.horizontalPadding,
          right: AppLargeTitleTokens.horizontalPadding,
          bottom: AppLargeTitleTokens.expandedContentBottomPadding,
          child: Transform.translate(
            key: AppLargeTitleSliverHeader.largeTitleTransformKey,
            offset: Offset(
              0,
              -AppLargeTitleTokens.largeTitleTranslation * progress,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Opacity(
                  key: AppLargeTitleSliverHeader.largeTitleKey,
                  opacity: largeTitleOpacity,
                  child: largeTitleOpacity == 0
                      ? const SizedBox.shrink()
                      : Text(
                          title,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: AppTypography.displayLarge.copyWith(
                            color: titleColor,
                          ),
                        ),
                ),
                if (subtitle != null && subtitle!.isNotEmpty) ...[
                  const SizedBox(
                    height: AppLargeTitleTokens.titleSubtitleGap,
                  ),
                  Opacity(
                    key: AppLargeTitleSliverHeader.subtitleKey,
                    opacity: largeTitleOpacity,
                    child: Text(
                      subtitle!,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTypography.bodySmall.copyWith(
                        color: subtitleColor,
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
        Positioned(
          left: 0,
          right: 0,
          bottom: 0,
          height: hairlineHeight,
          child: Opacity(
            key: AppLargeTitleSliverHeader.hairlineKey,
            opacity: hairlineOpacity,
            child: ColoredBox(color: hairlineColor),
          ),
        ),
      ],
    );
  }

  @override
  bool shouldRebuild(covariant _AppLargeTitleHeaderDelegate oldDelegate) {
    return title != oldDelegate.title ||
        subtitle != oldDelegate.subtitle ||
        leading != oldDelegate.leading ||
        actions != oldDelegate.actions ||
        expandedHeight != oldDelegate.expandedHeight ||
        collapsedHeight != oldDelegate.collapsedHeight ||
        topPadding != oldDelegate.topPadding ||
        surfaceColor != oldDelegate.surfaceColor ||
        titleColor != oldDelegate.titleColor ||
        subtitleColor != oldDelegate.subtitleColor ||
        hairlineColor != oldDelegate.hairlineColor;
  }
}
