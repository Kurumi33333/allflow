import 'package:flutter/material.dart';

abstract final class AppMotion {
  const AppMotion._();

  static const Duration fast = Duration(milliseconds: 200);
  static const Duration normal = Duration(milliseconds: 250);
  static const Duration checkComplete = Duration(milliseconds: 500);
  static const Duration taskEnter = Duration(milliseconds: 450);
  static const Duration taskExit = Duration(milliseconds: 400);
  static const int largeListThreshold = 12;

  static const Curve enter = Curves.easeOutCubic;
  static const Curve emphasized = Curves.easeOutBack;
  static const Curve standard = Curves.easeInOut;

  static bool enabled(
    BuildContext context, {
    int itemCount = 0,
  }) {
    return !reduced(context, itemCount: itemCount);
  }

  static bool reduced(
    BuildContext context, {
    int itemCount = 0,
  }) {
    final scope = AppMotionScope.maybeOf(context);
    final mediaQuery = MediaQuery.maybeOf(context);
    final userReduced = scope?.reduceMotion ?? false;
    final systemReduced =
        mediaQuery?.disableAnimations == true || mediaQuery?.accessibleNavigation == true;
    final listTooLarge = itemCount >= largeListThreshold;
    return userReduced || systemReduced || listTooLarge;
  }

  static Duration duration(
    BuildContext context,
    Duration value, {
    Duration reducedValue = Duration.zero,
    int itemCount = 0,
  }) {
    return reduced(context, itemCount: itemCount) ? reducedValue : value;
  }

  static Curve curve(
    BuildContext context,
    Curve value, {
    Curve reducedValue = Curves.linear,
    int itemCount = 0,
  }) {
    return reduced(context, itemCount: itemCount) ? reducedValue : value;
  }
}

class AppMotionScope extends InheritedWidget {
  const AppMotionScope({
    super.key,
    required this.reduceMotion,
    required super.child,
  });

  final bool reduceMotion;

  static AppMotionScope? maybeOf(BuildContext context) {
    return context.dependOnInheritedWidgetOfExactType<AppMotionScope>();
  }

  @override
  bool updateShouldNotify(covariant AppMotionScope oldWidget) {
    return oldWidget.reduceMotion != reduceMotion;
  }
}
