import 'package:allflow/core/theme/app_motion.dart';
import 'package:flutter/cupertino.dart';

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
      return appSecondaryPageRouteTransition(
        context,
        animation,
        secondaryAnimation,
        child,
      );
    },
  );
}

Widget appSecondaryPageRouteTransition(
  BuildContext context,
  Animation<double> animation,
  Animation<double> secondaryAnimation,
  Widget child,
) {
  if (AppMotion.systemReduced(context)) return child;

  return CupertinoPageTransition(
    primaryRouteAnimation: animation,
    secondaryRouteAnimation: secondaryAnimation,
    linearTransition: false,
    child: child,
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
  final scaleAnimation = curvedAnimation.drive(
    Tween<double>(
      begin: AppMotion.hiddenProgress,
      end: AppMotion.visibleProgress,
    ).chain(CurveTween(curve: _AppPageRouteScaleCurve())),
  );

  return FadeTransition(
    opacity: opacityAnimation,
    child: ScaleTransition(
      scale: scaleAnimation,
      child: child,
    ),
  );
}

class _AppPageRouteOpacityCurve extends Curve {
  @override
  double transformInternal(double t) {
    return AppMotion.pageSwitchOpacity(t);
  }
}

class _AppPageRouteScaleCurve extends Curve {
  @override
  double transformInternal(double t) {
    return AppMotion.pageSwitchScaleValue(t);
  }
}
