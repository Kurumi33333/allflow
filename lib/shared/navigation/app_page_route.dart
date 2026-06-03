import 'package:allflow/core/theme/app_motion.dart';
import 'package:flutter/material.dart';

Route<T> appSecondaryPageRoute<T>({
  required WidgetBuilder builder,
  RouteSettings? settings,
}) {
  return PageRouteBuilder<T>(
    settings: settings,
    opaque: false,
    transitionDuration: AppMotion.normal,
    reverseTransitionDuration: AppMotion.fast,
    pageBuilder: (context, animation, secondaryAnimation) => builder(context),
    transitionsBuilder: (context, animation, secondaryAnimation, child) {
      return appPageRouteTransition(
        context,
        animation,
        secondaryAnimation,
        child,
      );
    },
  );
}

Widget appPageRouteTransition(
  BuildContext context,
  Animation<double> animation,
  Animation<double> secondaryAnimation,
  Widget child,
) {
  final routeCurve = AppMotion.routeFadeCurve(context);
  final curvedAnimation = animation.drive(CurveTween(curve: routeCurve));
  final opacityAnimation = curvedAnimation.drive(
    Tween<double>(
      begin: AppMotion.hiddenProgress,
      end: AppMotion.visibleProgress,
    ).chain(CurveTween(curve: _AppPageRouteOpacityCurve())),
  );

  return FadeTransition(
    opacity: opacityAnimation,
    child: child,
  );
}

class _AppPageRouteOpacityCurve extends Curve {
  @override
  double transformInternal(double t) {
    return AppMotion.pageSwitchOpacity(t);
  }
}
