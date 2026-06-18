import 'dart:math' as math;

import 'package:allflow/core/theme/app_colors.dart';
import 'package:allflow/core/theme/app_large_title_tokens.dart';
import 'package:allflow/core/theme/app_typography.dart';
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
    this.showCollapsedChrome = true,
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
  final bool showCollapsedChrome;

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
        titleColor: isDark ? AppColors.darkTextPrimary : AppColors.textPrimary,
        subtitleColor:
            isDark ? AppColors.darkTextSecondary : AppColors.textSecondary,
        hairlineColor: theme.colorScheme.onSurface.withValues(
          alpha: AppLargeTitleTokens.hairlineColorOpacity,
        ),
        showCollapsedChrome: showCollapsedChrome,
      ),
    );
  }
}

class AppLargeTitleCollapsedChrome extends StatelessWidget {
  const AppLargeTitleCollapsedChrome({
    super.key,
    required this.title,
    required this.titleOpacity,
    required this.titleColor,
    this.leading,
    this.actions = const <Widget>[],
  });

  final String title;
  final double titleOpacity;
  final Color titleColor;
  final Widget? leading;
  final List<Widget> actions;

  @override
  Widget build(BuildContext context) {
    return CustomMultiChildLayout(
      delegate: _CollapsedHeaderLayoutDelegate(
        hasLeading: leading != null,
        hasActions: actions.isNotEmpty,
      ),
      children: [
        LayoutId(
          id: _CollapsedHeaderSlot.title,
          child: Opacity(
            key: AppLargeTitleSliverHeader.navTitleKey,
            opacity: titleOpacity,
            child: titleOpacity == 0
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
        if (leading != null)
          LayoutId(
            id: _CollapsedHeaderSlot.leading,
            child: KeyedSubtree(
              key: AppLargeTitleSliverHeader.leadingKey,
              child: leading!,
            ),
          ),
        if (actions.isNotEmpty)
          LayoutId(
            id: _CollapsedHeaderSlot.actions,
            child: KeyedSubtree(
              key: AppLargeTitleSliverHeader.actionsKey,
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
          ),
      ],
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
    required this.titleColor,
    required this.subtitleColor,
    required this.hairlineColor,
    required this.showCollapsedChrome,
  });

  final String title;
  final String? subtitle;
  final Widget? leading;
  final List<Widget> actions;
  final double expandedHeight;
  final double collapsedHeight;
  final double topPadding;
  final Color titleColor;
  final Color subtitleColor;
  final Color hairlineColor;
  final bool showCollapsedChrome;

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
    return Stack(
      fit: StackFit.expand,
      children: [
        if (showCollapsedChrome)
          Positioned(
            left: 0,
            right: 0,
            top: topPadding,
            height: collapsedHeight,
            child: AppLargeTitleCollapsedChrome(
              title: title,
              titleOpacity: navTitleOpacity,
              titleColor: titleColor,
              leading: leading,
              actions: actions,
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
        if (showCollapsedChrome)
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
        titleColor != oldDelegate.titleColor ||
        subtitleColor != oldDelegate.subtitleColor ||
        hairlineColor != oldDelegate.hairlineColor ||
        showCollapsedChrome != oldDelegate.showCollapsedChrome;
  }
}

enum _CollapsedHeaderSlot { title, leading, actions }

class _CollapsedHeaderLayoutDelegate extends MultiChildLayoutDelegate {
  _CollapsedHeaderLayoutDelegate({
    required this.hasLeading,
    required this.hasActions,
  });

  final bool hasLeading;
  final bool hasActions;

  @override
  void performLayout(Size size) {
    const childConstraints = BoxConstraints();
    Size leadingSize = Size.zero;
    Size actionsSize = Size.zero;

    if (hasLeading && hasChild(_CollapsedHeaderSlot.leading)) {
      leadingSize = layoutChild(_CollapsedHeaderSlot.leading, childConstraints);
      positionChild(
        _CollapsedHeaderSlot.leading,
        Offset(
          AppLargeTitleTokens.horizontalPadding,
          (size.height - leadingSize.height) / 2,
        ),
      );
    }

    if (hasActions && hasChild(_CollapsedHeaderSlot.actions)) {
      actionsSize = layoutChild(_CollapsedHeaderSlot.actions, childConstraints);
      positionChild(
        _CollapsedHeaderSlot.actions,
        Offset(
          size.width -
              AppLargeTitleTokens.horizontalPadding -
              actionsSize.width,
          (size.height - actionsSize.height) / 2,
        ),
      );
    }

    final leadingEnd = hasLeading
        ? AppLargeTitleTokens.horizontalPadding + leadingSize.width
        : AppLargeTitleTokens.horizontalPadding;
    final actionsStart = hasActions
        ? size.width - AppLargeTitleTokens.horizontalPadding - actionsSize.width
        : size.width - AppLargeTitleTokens.horizontalPadding;
    final titleLeftLimit =
        leadingEnd + (hasLeading ? AppLargeTitleTokens.actionGap : 0);
    final titleRightLimit =
        actionsStart - (hasActions ? AppLargeTitleTokens.actionGap : 0);
    final titleWidth = math.max(0.0, titleRightLimit - titleLeftLimit);
    final titleSize = layoutChild(
      _CollapsedHeaderSlot.title,
      BoxConstraints.loose(Size(titleWidth, size.height)),
    );
    final idealTitleLeft = (size.width - titleSize.width) / 2;
    final minTitleLeft = titleLeftLimit;
    final maxTitleLeft = titleRightLimit - titleSize.width;
    final titleLeft = maxTitleLeft >= minTitleLeft
        ? idealTitleLeft.clamp(minTitleLeft, maxTitleLeft).toDouble()
        : minTitleLeft;
    positionChild(
      _CollapsedHeaderSlot.title,
      Offset(
        titleLeft,
        (size.height - titleSize.height) / 2,
      ),
    );
  }

  @override
  bool shouldRelayout(covariant _CollapsedHeaderLayoutDelegate oldDelegate) {
    return hasLeading != oldDelegate.hasLeading ||
        hasActions != oldDelegate.hasActions;
  }
}
