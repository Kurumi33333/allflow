import 'package:flutter/material.dart';
import 'package:allflow/core/theme/app_colors.dart';
import 'package:allflow/core/theme/app_page_layout_tokens.dart';
import 'package:allflow/core/theme/app_spacing.dart';
import 'package:allflow/shared/widgets/app_glass_app_bar.dart';
import 'package:allflow/shared/widgets/app_header_action_slot.dart';
import 'package:allflow/shared/widgets/app_top_fade_mask.dart';

class AppPageScaffold extends StatelessWidget {
  const AppPageScaffold({
    super.key,
    this.title,
    this.appBar,
    this.children,
    this.body,
    this.leading,
    this.actions,
    this.floatingActionButton,
    this.bottomNavigationBar,
    this.safeArea = true,
    this.padding,
    this.backgroundColor,
    this.extendBody = false,
    this.extendBodyBehindAppBar = false,
    this.resizeToAvoidBottomInset = true,
    @Deprecated('Use leading/actions so buttons stay in AppHeaderActionSlot.')
    this.topOverlay,
    @Deprecated('Use AppPageLayoutTokens through AppPageScaffold defaults.')
    this.topOverlayPadding,
    @Deprecated('Use leading/actions so slot alignment stays fixed.')
    this.topOverlayAlignment = Alignment.topRight,
  }) : assert(body != null || children != null);

  final String? title;
  final PreferredSizeWidget? appBar;
  final List<Widget>? children;
  final Widget? body;
  final Widget? leading;
  final List<Widget>? actions;
  final Widget? floatingActionButton;
  final Widget? bottomNavigationBar;
  final bool safeArea;
  final EdgeInsetsGeometry? padding;
  final Color? backgroundColor;
  final bool extendBody;
  final bool extendBodyBehindAppBar;
  final bool resizeToAvoidBottomInset;
  final Widget? topOverlay;
  final EdgeInsetsGeometry? topOverlayPadding;
  final AlignmentGeometry topOverlayAlignment;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final defaultBackgroundColor =
        isDark ? AppColors.darkSurface : AppColors.background;
    final effectiveBackgroundColor = backgroundColor ?? defaultBackgroundColor;
    final effectiveAppBar =
        appBar ?? (title == null ? null : AppGlassAppBar(title: title!));
    final headerOverlay = _buildHeaderActionSlot();
    final content = body ??
        ListView(
          padding: padding ??
              const EdgeInsets.only(
                left: AppSpacing.pageHorizontal,
                right: AppSpacing.pageHorizontal,
                top: AppSpacing.pageTop,
                bottom: 100,
              ),
          children: children ?? const <Widget>[],
        );
    final showTopFade = effectiveAppBar != null || headerOverlay != null;
    final fadedContent = showTopFade
        ? AppTopFadeMask(
            key: AppTopFadeMask.scaffoldKey,
            fadeHeight: AppPageLayoutTokens.topActionFadeHeight(
              context,
              extendBodyBehindAppBar: extendBodyBehindAppBar,
            ),
            backgroundColor: effectiveBackgroundColor,
            child: content,
          )
        : content;
    final stackedContent = headerOverlay == null
        ? fadedContent
        : Stack(
            fit: StackFit.expand,
            children: [
              fadedContent,
              Positioned.fill(
                child: IgnorePointer(
                  ignoring: false,
                  child: Padding(
                    padding: topOverlayPadding ??
                        (effectiveAppBar == null
                            ? AppPageLayoutTokens.topOverlayPadding(context)
                            : extendBodyBehindAppBar
                                ? AppPageLayoutTokens.appBarTopOverlayPadding(
                                    context,
                                  )
                                : AppPageLayoutTokens
                                    .appBarBodyTopOverlayPadding()),
                    child: Align(
                      alignment: topOverlayAlignment,
                      child: headerOverlay,
                    ),
                  ),
                ),
              ),
            ],
          );

    return Scaffold(
      backgroundColor: effectiveBackgroundColor,
      extendBody: extendBody,
      extendBodyBehindAppBar: extendBodyBehindAppBar,
      resizeToAvoidBottomInset: resizeToAvoidBottomInset,
      appBar: effectiveAppBar,
      floatingActionButton: floatingActionButton,
      bottomNavigationBar: bottomNavigationBar,
      body: safeArea ? SafeArea(child: stackedContent) : stackedContent,
    );
  }

  Widget? _buildHeaderActionSlot() {
    final overlayActions = [
      if (topOverlay != null) topOverlay!,
      ...?actions,
    ];
    if (leading == null && overlayActions.isEmpty) return null;
    return AppHeaderActionSlot(
      leading: leading,
      actions: overlayActions,
    );
  }
}
