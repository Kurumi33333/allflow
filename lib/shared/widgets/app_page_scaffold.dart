import 'package:flutter/material.dart';
import 'package:allflow/core/theme/app_colors.dart';
import 'package:allflow/core/theme/app_page_layout_tokens.dart';
import 'package:allflow/core/theme/app_spacing.dart';
import 'package:allflow/shared/widgets/app_glass_app_bar.dart';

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
    this.topOverlay,
    this.topOverlayPadding,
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
  final Widget? topOverlay;
  final EdgeInsetsGeometry? topOverlayPadding;
  final AlignmentGeometry topOverlayAlignment;

  @override
  Widget build(BuildContext context) {
    final effectiveAppBar = appBar ??
        (title == null
            ? null
            : AppGlassAppBar(
                title: title!,
              ));
    final headerOverlay = _buildHeaderOverlay();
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
    final stackedContent = headerOverlay == null
        ? content
        : Stack(
            fit: StackFit.expand,
            children: [
              content,
              Positioned.fill(
                child: IgnorePointer(
                  ignoring: false,
                  child: Padding(
                    padding: topOverlayPadding ??
                        (effectiveAppBar == null
                            ? EdgeInsets.zero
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
      backgroundColor: backgroundColor ?? AppColors.background,
      extendBody: extendBody,
      extendBodyBehindAppBar: extendBodyBehindAppBar,
      appBar: effectiveAppBar,
      floatingActionButton: floatingActionButton,
      bottomNavigationBar: bottomNavigationBar,
      body: safeArea ? SafeArea(child: stackedContent) : stackedContent,
    );
  }

  Widget? _buildHeaderOverlay() {
    final overlayActions = [
      if (topOverlay != null) topOverlay!,
      ...?actions,
    ];
    if (leading == null && overlayActions.isEmpty) return null;
    if (leading == null && overlayActions.length == 1) {
      return overlayActions.single;
    }
    return Row(
      children: [
        if (leading != null) leading! else const Spacer(),
        const Spacer(),
        if (overlayActions.isNotEmpty)
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              for (var index = 0; index < overlayActions.length; index++) ...[
                if (index > 0) const SizedBox(width: AppSpacing.sm),
                overlayActions[index],
              ],
            ],
          ),
      ],
    );
  }
}
