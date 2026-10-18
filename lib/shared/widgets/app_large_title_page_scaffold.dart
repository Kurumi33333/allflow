import 'package:allflow/core/theme/app_colors.dart';
import 'package:allflow/core/theme/app_large_title_tokens.dart';
import 'package:allflow/core/theme/app_page_layout_tokens.dart';
import 'package:allflow/shared/widgets/app_edge_fade.dart';
import 'package:allflow/shared/widgets/app_large_title_sliver_header.dart';
import 'package:allflow/shared/widgets/app_page_scaffold.dart';
import 'package:allflow/shared/widgets/app_soft_edge_blur.dart';
import 'package:flutter/cupertino.dart' show CupertinoSliverRefreshControl;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

class AppLargeTitlePageScaffold extends StatefulWidget {
  const AppLargeTitlePageScaffold({
    super.key,
    required this.title,
    required this.slivers,
    this.expandedHeight = AppLargeTitleTokens.expandedHeight,
    this.subtitle,
    this.leading,
    this.actions = const <Widget>[],
    this.overlays = const <Widget>[],
    this.backgroundColor,
    this.physics = const BouncingScrollPhysics(),
    this.controller,
    this.onRefresh,
  });

  static const overlayChromeKey = Key('app-large-title-overlay-chrome');

  final String title;
  final double expandedHeight;
  final String? subtitle;
  final Widget? leading;
  final List<Widget> actions;
  final List<Widget> slivers;
  final List<Widget> overlays;
  final Color? backgroundColor;
  final ScrollPhysics physics;
  final ScrollController? controller;

  /// Enables iOS-style pull-to-refresh below the title header.
  final Future<void> Function()? onRefresh;

  @override
  State<AppLargeTitlePageScaffold> createState() =>
      _AppLargeTitlePageScaffoldState();
}

class _AppLargeTitlePageScaffoldState extends State<AppLargeTitlePageScaffold> {
  late final ValueNotifier<double> _collapseProgress;

  @override
  void initState() {
    super.initState();
    widget.controller?.addListener(_handleControllerScroll);
    _collapseProgress = ValueNotifier(
      _progressForOffset(widget.controller?.initialScrollOffset ?? 0),
    );
  }

  @override
  void didUpdateWidget(covariant AppLargeTitlePageScaffold oldWidget) {
    super.didUpdateWidget(oldWidget);
    final controllerChanged = oldWidget.controller != widget.controller;
    if (controllerChanged) {
      oldWidget.controller?.removeListener(_handleControllerScroll);
      widget.controller?.addListener(_handleControllerScroll);
    }
    if (controllerChanged ||
        oldWidget.expandedHeight != widget.expandedHeight) {
      _updateProgress(widget.controller?.hasClients == true
          ? widget.controller!.offset
          : widget.controller?.initialScrollOffset ?? 0);
    }
  }

  @override
  void dispose() {
    widget.controller?.removeListener(_handleControllerScroll);
    _collapseProgress.dispose();
    super.dispose();
  }

  void _handleControllerScroll() {
    final controller = widget.controller;
    if (controller == null || !controller.hasClients) return;
    _updateProgress(controller.offset);
  }

  bool _handleScrollNotification(ScrollNotification notification) {
    if (notification.depth != 0 || notification.metrics.axis != Axis.vertical) {
      return false;
    }
    _updateProgress(notification.metrics.pixels);
    return false;
  }

  // Content resizes and position corrections move the offset without a
  // ScrollNotification; resync so the nav title never sticks half-faded.
  bool _handleMetricsNotification(ScrollMetricsNotification notification) {
    if (notification.depth != 0 || notification.metrics.axis != Axis.vertical) {
      return false;
    }
    _updateProgress(notification.metrics.pixels);
    return false;
  }

  void _updateProgress(double offset) {
    final nextProgress = _progressForOffset(offset);
    if ((nextProgress - _collapseProgress.value).abs() < 0.001) return;
    _collapseProgress.value = nextProgress;
  }

  double _progressForOffset(double offset) {
    final collapseRange =
        widget.expandedHeight - AppLargeTitleTokens.collapsedHeight;
    return collapseRange <= 0
        ? 1.0
        : (offset / collapseRange).clamp(0.0, 1.0).toDouble();
  }

  @override
  Widget build(BuildContext context) {
    final viewportWidth = MediaQuery.sizeOf(context).width;
    final contentInset =
        AppPageLayoutTokens.contentHorizontalInset(viewportWidth);
    final contentWidth = AppPageLayoutTokens.contentWidth(viewportWidth);
    final colors = AppColors.of(context);
    final effectiveBackground = widget.backgroundColor ?? colors.surface;
    final titleColor = colors.textPrimary;
    final scrollView = NotificationListener<ScrollMetricsNotification>(
      onNotification: _handleMetricsNotification,
      child: NotificationListener<ScrollNotification>(
        onNotification: _handleScrollNotification,
        child: CustomScrollView(
          controller: widget.controller,
          physics: widget.physics,
          slivers: [
            AppLargeTitleSliverHeader(
              title: widget.title,
              subtitle: widget.subtitle,
              expandedHeight: widget.expandedHeight,
              collapsedHeight: AppLargeTitleTokens.collapsedHeight,
              showCollapsedChrome: false,
            ),
            if (widget.onRefresh != null)
              CupertinoSliverRefreshControl(
                onRefresh: () {
                  HapticFeedback.lightImpact();
                  return widget.onRefresh!();
                },
              ),
            ...widget.slivers,
          ],
        ),
      ),
    );
    final edgeTint = effectiveBackground.withValues(
      alpha: AppPageLayoutTokens.softEdgeTintAlpha,
    );
    final blurredScrollView = ValueListenableBuilder<double>(
      valueListenable: _collapseProgress,
      builder: (context, progress, child) => _LargeTitleScrollEdgeBlur(
        progress: progress,
        tintColor: edgeTint,
        topTintColor: effectiveBackground.withValues(
          alpha: AppLargeTitleTokens.topEdgeTintAlpha,
        ),
        child: scrollView,
      ),
    );
    final chromeOverlay = ValueListenableBuilder<double>(
      valueListenable: _collapseProgress,
      builder: (context, progress, child) => _LargeTitleOverlayChrome(
        title: widget.title,
        leading: widget.leading,
        actions: widget.actions,
        progress: progress,
        titleColor: titleColor,
        horizontalInset: contentInset,
      ),
    );

    return AppPageScaffold(
      safeArea: false,
      padding: EdgeInsets.zero,
      resizeToAvoidBottomInset: false,
      backgroundColor: effectiveBackground,
      body: Stack(
        fit: StackFit.expand,
        children: [
          Align(
            alignment: Alignment.topCenter,
            child: SizedBox(
              width: contentWidth,
              child: blurredScrollView,
            ),
          ),
          ...widget.overlays,
          chromeOverlay,
        ],
      ),
    );
  }
}

class _LargeTitleScrollEdgeBlur extends StatelessWidget {
  const _LargeTitleScrollEdgeBlur({
    required this.progress,
    required this.tintColor,
    required this.topTintColor,
    required this.child,
  });

  final double progress;
  final Color tintColor;
  final Color topTintColor;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final topPadding = MediaQuery.paddingOf(context).top;
    final topEdgeExtent =
        topPadding + AppLargeTitleTokens.topFadeOverlayExtentFor(progress);
    final topSolidExtent = topPadding + AppLargeTitleTokens.topFadeSolidExtent;
    final topVisibleUntil = topEdgeExtent <= 0
        ? AppPageLayoutTokens.softEdgeVisibleStop
        : (topSolidExtent / topEdgeExtent).clamp(
            AppPageLayoutTokens.softEdgeVisibleStop,
            AppPageLayoutTokens.softEdgeTransparentStop,
          );

    return AppSoftEdgeBlur.edges(
      edges: [
        AppSoftEdgeBlurEdge(
          direction: AppEdgeFadeDirection.top,
          edgeExtent: topEdgeExtent,
          tintColor: topTintColor,
          visibleUntil: topVisibleUntil.toDouble(),
        ),
        AppSoftEdgeBlurEdge(
          direction: AppEdgeFadeDirection.bottom,
          edgeExtent: AppLargeTitleTokens.bottomEdgeBlurExtent,
          tintColor: tintColor,
        ),
      ],
      child: child,
    );
  }
}

class _LargeTitleOverlayChrome extends StatelessWidget {
  const _LargeTitleOverlayChrome({
    required this.title,
    required this.leading,
    required this.actions,
    required this.progress,
    required this.titleColor,
    required this.horizontalInset,
  });

  final String title;
  final Widget? leading;
  final List<Widget> actions;
  final double progress;
  final Color titleColor;
  final double horizontalInset;

  @override
  Widget build(BuildContext context) {
    final topPadding = MediaQuery.paddingOf(context).top;
    final navTitleOpacity =
        ((progress - AppLargeTitleTokens.navTitleFadeStart) /
                AppLargeTitleTokens.navTitleFadeRange)
            .clamp(0.0, 1.0)
            .toDouble();

    return Positioned(
      key: AppLargeTitlePageScaffold.overlayChromeKey,
      left: horizontalInset,
      right: horizontalInset,
      top: 0,
      height: topPadding + AppLargeTitleTokens.collapsedHeight,
      child: Padding(
        padding: EdgeInsets.only(top: topPadding),
        child: AppLargeTitleCollapsedChrome(
          title: title,
          titleOpacity: navTitleOpacity,
          titleColor: titleColor,
          leading: leading,
          actions: actions,
        ),
      ),
    );
  }
}
