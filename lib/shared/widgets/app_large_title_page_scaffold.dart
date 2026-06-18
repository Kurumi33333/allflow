import 'package:allflow/core/theme/app_colors.dart';
import 'package:allflow/shared/widgets/app_large_title_sliver_header.dart';
import 'package:allflow/shared/widgets/app_page_scaffold.dart';
import 'package:flutter/material.dart';

class AppLargeTitlePageScaffold extends StatelessWidget {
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
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final effectiveBackground = backgroundColor ??
        (isDark ? AppColors.darkSurface : AppColors.background);
    final scrollView = CustomScrollView(
      controller: controller,
      physics: physics,
      slivers: [
        AppLargeTitleSliverHeader(
          title: title,
          subtitle: subtitle,
          leading: leading,
          actions: actions,
        ),
        ...slivers,
      ],
    );

    return AppPageScaffold(
      safeArea: false,
      padding: EdgeInsets.zero,
      backgroundColor: effectiveBackground,
      body: overlays.isEmpty
          ? scrollView
          : Stack(
              fit: StackFit.expand,
              children: [
                scrollView,
                ...overlays,
              ],
            ),
    );
  }
}
