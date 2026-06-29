import 'package:allflow/core/theme/app_colors.dart';
import 'package:allflow/core/theme/app_large_title_tokens.dart';
import 'package:allflow/shared/widgets/app_edge_fade.dart';
import 'package:allflow/shared/widgets/app_large_title_sliver_header.dart';
import 'package:allflow/shared/widgets/app_page_scaffold.dart';
import 'package:flutter/material.dart';

class AppLargeTitlePageScaffold extends StatefulWidget {
  const AppLargeTitlePageScaffold({
    super.key,
    required this.title,
    required this.slivers,
    this.subtitle,
    this.leading,
    this.actions = const <Widget>[],
    this.overlays = const <Widget>[],
    this.backgroundColor,
    this.physics = const BouncingScrollPhysics(),
    this.controller,
  });

  static const contentMaskKey = Key('app-large-title-content-mask');
  static const contentFadeSolidKey = Key('app-large-title-content-fade-solid');
  static const contentFadeTailKey = Key('app-large-title-content-fade-tail');
  static const overlayChromeKey = Key('app-large-title-overlay-chrome');

  final String title;
  final String? subtitle;
  final Widget? leading;
  final List<Widget> actions;
  final List<Widget> slivers;
  final List<Widget> overlays;
  final Color? backgroundColor;
  final ScrollPhysics physics;
  final ScrollController? controller;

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
    if (oldWidget.controller == widget.controller) return;
    oldWidget.controller?.removeListener(_handleControllerScroll);
    widget.controller?.addListener(_handleControllerScroll);
    _updateProgress(widget.controller?.hasClients == true
        ? widget.controller!.offset
        : widget.controller?.initialScrollOffset ?? 0);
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

  void _updateProgress(double offset) {
    final nextProgress = _progressForOffset(offset);
    if ((nextProgress - _collapseProgress.value).abs() < 0.001) return;
    _collapseProgress.value = nextProgress;
  }

  double _progressForOffset(double offset) {
    final collapseRange = AppLargeTitleTokens.expandedHeight -
        AppLargeTitleTokens.collapsedHeight;
    return collapseRange <= 0
        ? 1.0
        : (offset / collapseRange).clamp(0.0, 1.0).toDouble();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final effectiveBackground = widget.backgroundColor ??
        (isDark ? AppColors.darkSurface : AppColors.background);
    final titleColor =
        isDark ? AppColors.darkTextPrimary : AppColors.textPrimary;
    final scrollView = NotificationListener<ScrollNotification>(
      onNotification: _handleScrollNotification,
      child: CustomScrollView(
        controller: widget.controller,
        physics: widget.physics,
        slivers: [
          AppLargeTitleSliverHeader(
            title: widget.title,
            subtitle: widget.subtitle,
            expandedHeight: AppLargeTitleTokens.expandedHeight,
            collapsedHeight: AppLargeTitleTokens.collapsedHeight,
            showCollapsedChrome: false,
          ),
          ...widget.slivers,
        ],
      ),
    );
    final topFadeOverlay = _LargeTitleTopFadeOverlay(
      backgroundColor: effectiveBackground,
    );
    final chromeOverlay = ValueListenableBuilder<double>(
      valueListenable: _collapseProgress,
      builder: (context, progress, child) => _LargeTitleOverlayChrome(
        title: widget.title,
        leading: widget.leading,
        actions: widget.actions,
        progress: progress,
        titleColor: titleColor,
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
          scrollView,
          topFadeOverlay,
          ...widget.overlays,
          chromeOverlay,
        ],
      ),
    );
  }
}

class _LargeTitleTopFadeOverlay extends StatelessWidget {
  const _LargeTitleTopFadeOverlay({
    required this.backgroundColor,
  });

  final Color backgroundColor;

  @override
  Widget build(BuildContext context) {
    final topPadding = MediaQuery.paddingOf(context).top;
    final fadeHeight = topPadding + AppLargeTitleTokens.topFadeOverlayExtent;
    return Positioned(
      key: AppLargeTitlePageScaffold.contentMaskKey,
      left: 0,
      right: 0,
      top: 0,
      height: fadeHeight,
      child: IgnorePointer(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            SizedBox(
              height: topPadding + AppLargeTitleTokens.topFadeSolidExtent,
              child: ColoredBox(
                key: AppLargeTitlePageScaffold.contentFadeSolidKey,
                color: backgroundColor,
              ),
            ),
            SizedBox(
              height: AppLargeTitleTokens.topFadeTailExtent,
              child: DecoratedBox(
                key: AppLargeTitlePageScaffold.contentFadeTailKey,
                decoration: BoxDecoration(
                  gradient: AppEdgeFadeGradient.vertical(
                    direction: AppEdgeFadeDirection.top,
                    color: backgroundColor,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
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
  });

  final String title;
  final Widget? leading;
  final List<Widget> actions;
  final double progress;
  final Color titleColor;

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
      left: 0,
      right: 0,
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
