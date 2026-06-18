import 'package:allflow/core/theme/app_colors.dart';
import 'package:allflow/core/theme/app_large_title_tokens.dart';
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
  double _collapseProgress = 0;

  @override
  void initState() {
    super.initState();
    widget.controller?.addListener(_handleControllerScroll);
    _collapseProgress =
        _progressForOffset(widget.controller?.initialScrollOffset ?? 0);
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
    super.dispose();
  }

  void _handleControllerScroll() {
    final controller = widget.controller;
    if (controller == null || !controller.hasClients) return;
    _updateProgress(controller.offset);
  }

  bool _handleScrollNotification(ScrollNotification notification) {
    _updateProgress(notification.metrics.pixels);
    return false;
  }

  void _updateProgress(double offset) {
    final nextProgress = _progressForOffset(offset);
    if ((nextProgress - _collapseProgress).abs() < 0.001) return;
    setState(() => _collapseProgress = nextProgress);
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
    final maskedScrollView = _LargeTitleContentMask(
      progress: _collapseProgress,
      child: scrollView,
    );
    final chromeOverlay = _LargeTitleOverlayChrome(
      title: widget.title,
      leading: widget.leading,
      actions: widget.actions,
      progress: _collapseProgress,
      titleColor: titleColor,
      hairlineColor: theme.colorScheme.onSurface.withValues(
        alpha: AppLargeTitleTokens.hairlineColorOpacity,
      ),
    );

    return AppPageScaffold(
      safeArea: false,
      padding: EdgeInsets.zero,
      backgroundColor: effectiveBackground,
      body: Stack(
        fit: StackFit.expand,
        children: [
          maskedScrollView,
          ...widget.overlays,
          chromeOverlay,
        ],
      ),
    );
  }
}

class _LargeTitleContentMask extends StatelessWidget {
  const _LargeTitleContentMask({
    required this.progress,
    required this.child,
  });

  final double progress;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final topbarHeight =
        MediaQuery.paddingOf(context).top + AppLargeTitleTokens.collapsedHeight;
    return ShaderMask(
      key: AppLargeTitlePageScaffold.contentMaskKey,
      blendMode: BlendMode.dstIn,
      shaderCallback: (rect) {
        final topbarStop =
            (topbarHeight / rect.height).clamp(0.0, 1.0).toDouble();
        final fadeEndStop =
            ((topbarHeight + AppLargeTitleTokens.contentFadeHeight) /
                    rect.height)
                .clamp(topbarStop, 1.0)
                .toDouble();
        final topAlpha = ((1 - progress) * 255).round();
        return LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            Colors.black.withAlpha(topAlpha),
            Colors.black.withAlpha(topAlpha),
            Colors.black,
          ],
          stops: [
            0.0,
            topbarStop,
            fadeEndStop,
          ],
        ).createShader(rect);
      },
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
    required this.hairlineColor,
  });

  final String title;
  final Widget? leading;
  final List<Widget> actions;
  final double progress;
  final Color titleColor;
  final Color hairlineColor;

  @override
  Widget build(BuildContext context) {
    final topPadding = MediaQuery.paddingOf(context).top;
    final hairlineHeight = 1 / MediaQuery.devicePixelRatioOf(context);
    final navTitleOpacity =
        ((progress - AppLargeTitleTokens.navTitleFadeStart) /
                AppLargeTitleTokens.navTitleFadeRange)
            .clamp(0.0, 1.0)
            .toDouble();
    final hairlineOpacity = AppLargeTitleSliverHeader.hairlineOpacity(
      progress: progress,
      overlapsContent: true,
    );

    return Positioned(
      key: AppLargeTitlePageScaffold.overlayChromeKey,
      left: 0,
      right: 0,
      top: 0,
      height: topPadding + AppLargeTitleTokens.collapsedHeight,
      child: Stack(
        fit: StackFit.expand,
        children: [
          Positioned(
            left: 0,
            right: 0,
            top: topPadding,
            height: AppLargeTitleTokens.collapsedHeight,
            child: AppLargeTitleCollapsedChrome(
              title: title,
              titleOpacity: navTitleOpacity,
              titleColor: titleColor,
              leading: leading,
              actions: actions,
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
      ),
    );
  }
}
