import 'package:allflow/core/theme/app_motion.dart';
import 'package:flutter/cupertino.dart';

Route<T> appSecondaryPageRoute<T>({
  required WidgetBuilder builder,
  RouteSettings? settings,
}) {
  return PageRouteBuilder<T>(
    settings: settings,
    transitionDuration: AppMotion.normal,
    reverseTransitionDuration: AppMotion.fast,
    pageBuilder: (context, animation, secondaryAnimation) => builder(context),
    transitionsBuilder: (context, animation, secondaryAnimation, child) {
      return appRouteTransition(
        context,
        animation,
        secondaryAnimation,
        child,
      );
    },
  );
}

class AppPageTransitionsBuilder extends PageTransitionsBuilder {
  const AppPageTransitionsBuilder();

  @override
  Widget buildTransitions<T>(
    PageRoute<T> route,
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
    Widget child,
  ) {
    return appRouteTransition(
      context,
      animation,
      secondaryAnimation,
      child,
    );
  }
}

Widget appRouteTransition(
  BuildContext context,
  Animation<double> animation,
  Animation<double> secondaryAnimation,
  Widget child,
) {
  if (AppMotion.reduced(context)) return child;

  final duration = animation.status == AnimationStatus.reverse
      ? AppMotion.fast
      : AppMotion.normal;
  final routeCurve = AppMotion.routeTransitionCurve(
    context,
    duration: duration,
  );

  return CupertinoPageTransition(
    primaryRouteAnimation: animation.drive(CurveTween(curve: routeCurve)),
    secondaryRouteAnimation:
        secondaryAnimation.drive(CurveTween(curve: routeCurve)),
    linearTransition: true,
    child: child,
  );
}
