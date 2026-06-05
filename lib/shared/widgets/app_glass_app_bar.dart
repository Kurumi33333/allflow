import 'dart:ui';

import 'package:allflow/core/theme/app_glass_tokens.dart';
import 'package:allflow/core/theme/app_motion.dart';
import 'package:allflow/core/theme/app_spacing.dart';
import 'package:allflow/shared/widgets/app_motion_blurred_transition.dart';
import 'package:flutter/material.dart';

class AppGlassAppBar extends StatelessWidget implements PreferredSizeWidget {
  const AppGlassAppBar({
    super.key,
    required this.title,
    this.subtitle,
    this.centerTitle = false,
  });

  final String title;
  final String? subtitle;
  final bool centerTitle;

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight);

  @override
  Widget build(BuildContext context) {
    return AppBar(
      title: _AppGlassAppBarTitle(
        title: title,
        subtitle: subtitle,
        centerTitle: centerTitle,
      ),
      automaticallyImplyLeading: false,
      centerTitle: centerTitle,
      titleSpacing: AppSpacing.none,
      backgroundColor: Colors.transparent,
      elevation: 0,
      scrolledUnderElevation: 0,
      shadowColor: Colors.transparent,
      surfaceTintColor: Colors.transparent,
      flexibleSpace: const _AppGlassAppBarBackground(),
    );
  }
}

class _AppGlassAppBarTitle extends StatelessWidget {
  const _AppGlassAppBarTitle({
    required this.title,
    required this.subtitle,
    required this.centerTitle,
  });

  final String title;
  final String? subtitle;
  final bool centerTitle;

  @override
  Widget build(BuildContext context) {
    final titleContent = subtitle == null
        ? Text(title)
        : Column(
            crossAxisAlignment: centerTitle
                ? CrossAxisAlignment.center
                : CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(title),
              Text(
                subtitle!,
                style: Theme.of(context).textTheme.bodySmall,
              ),
            ],
          );
    final titleWidget = AppMotionBlurredTransition(
      transitionKey: Object.hash(title, subtitle, centerTitle),
      child: titleContent,
    );

    if (centerTitle) {
      return Stack(
        alignment: Alignment.center,
        children: [Center(child: titleWidget)],
      );
    }

    return Row(
      children: [
        const SizedBox(width: AppSpacing.pageHorizontal),
        Expanded(child: titleWidget),
      ],
    );
  }
}

class _AppGlassAppBarBackground extends StatelessWidget {
  const _AppGlassAppBarBackground();

  @override
  Widget build(BuildContext context) {
    if (AppMotion.reduceExpensiveEffects(context)) {
      return Container(color: AppGlassTokens.backdropColor(context));
    }

    return RepaintBoundary(
      child: ClipRect(
        child: BackdropFilter(
          filter: ImageFilter.blur(
            sigmaX: AppGlassTokens.blurSigma,
            sigmaY: AppGlassTokens.blurSigma,
          ),
          child: Container(color: AppGlassTokens.backdropColor(context)),
        ),
      ),
    );
  }
}
