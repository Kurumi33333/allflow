import 'package:allflow/core/theme/app_motion.dart';
import 'package:flutter/cupertino.dart';

/// Secondary pages push like iOS: the page slides in over a parallaxed
/// parent and can be dragged back from the left edge.
Route<T> appSecondaryPageRoute<T>({
  required WidgetBuilder builder,
  RouteSettings? settings,
}) {
  return AppSecondaryPageRoute<T>(builder: builder, settings: settings);
}

class AppSecondaryPageRoute<T> extends PageRoute<T>
    with CupertinoRouteTransitionMixin<T> {
  AppSecondaryPageRoute({required this.builder, super.settings});

  final WidgetBuilder builder;

  @override
  Widget buildContent(BuildContext context) => builder(context);

  @override
  String? get title => null;

  @override
  bool get maintainState => true;

  @override
  Duration get transitionDuration => AppMotion.pageTransition;

  @override
  Duration get reverseTransitionDuration => AppMotion.pageTransition;

  @override
  Widget buildTransitions(
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
    Widget child,
  ) {
    if (AppMotion.reduced(context)) return child;
    return super.buildTransitions(
      context,
      animation,
      secondaryAnimation,
      child,
    );
  }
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
