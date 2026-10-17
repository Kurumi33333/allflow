import 'package:allflow/core/theme/app_motion.dart';
import 'package:flutter/material.dart';

/// Drop-in replacement for [showDialog] with an iOS-style entrance: the dialog
/// settles in from slightly larger while fading up, and leaves by shrinking
/// back a touch as it fades out. Material's default is a plain fade.
Future<T?> showAppDialog<T>({
  required BuildContext context,
  required WidgetBuilder builder,
  bool barrierDismissible = true,
  Color? barrierColor,
  bool useRootNavigator = true,
  bool useSafeArea = true,
  RouteSettings? routeSettings,
}) {
  final navigator = Navigator.of(context, rootNavigator: useRootNavigator);
  return navigator.push<T>(
    AppDialogRoute<T>(
      context: context,
      builder: builder,
      themes: InheritedTheme.capture(from: context, to: navigator.context),
      barrierColor: barrierColor ?? Colors.black45,
      barrierDismissible: barrierDismissible,
      useSafeArea: useSafeArea,
      settings: routeSettings,
      animationStyle: const AnimationStyle(duration: AppMotion.dialog),
    ),
  );
}

class AppDialogRoute<T> extends DialogRoute<T> {
  AppDialogRoute({
    required super.context,
    required super.builder,
    super.themes,
    super.barrierColor,
    super.barrierDismissible,
    super.useSafeArea,
    super.settings,
    super.animationStyle,
  });

  static const double _enterScale = 1.12;
  static const double _exitScale = 0.94;

  @override
  Widget buildTransitions(
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
    Widget child,
  ) {
    final reduced = AppMotion.reduced(context);
    return AnimatedBuilder(
      animation: animation,
      child: child,
      builder: (context, child) {
        final t = Curves.easeOutCubic.transform(animation.value);
        final leaving = animation.status == AnimationStatus.reverse;
        final scale = reduced
            ? 1.0
            : leaving
                ? _exitScale + (1 - _exitScale) * t
                : _enterScale + (1 - _enterScale) * t;
        return Opacity(
          opacity: t,
          child: Transform.scale(scale: scale, child: child),
        );
      },
    );
  }
}
