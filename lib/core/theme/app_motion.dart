import 'package:flutter/material.dart';
import 'package:motor/motor.dart';

import 'app_task_stack_tokens.dart';

enum AppMotionPreset {
  effect,
  spatial,
  interactive,
  route,
  none,
}

abstract final class AppMotion {
  const AppMotion._();

  static const double restScale = 1;
  static const double feedbackSnackBarEnterScale = 0.9;
  static const double restOpacity = 1;
  static const double taskCompleteScale = 0.985;
  static const double recurrenceCustomPanelEnterScale = 0.96;
  static const double pageSwitchMinOpacity = 0.96;
  static const double pageSwitchOffset = 24;
  static const double taskListTransitionBounce = 0;
  static const double slidableActionRevealBounce = 0.22;
  static const double textPulseStartScale = 0.985;
  static const double textPulseLift = 3;
  static const double draftExitMinScale = 0.82;
  static const double hiddenProgress = 0;
  static const double visibleProgress = 1;
  static const double pageSwitchMidProgress = 0.5;
  static const double titleBlurSigma = 6;
  static const Duration fast = Duration(milliseconds: 180);
  static const Duration normal = Duration(milliseconds: 250);
  static const Duration pageSwitch = normal;
  static const Duration segmentedControlIndicator = fast;
  static const Duration bottomSheetResize = normal;
  static const Duration slidableActionReveal = fast;
  static const Duration inlineSearchTransition = Duration(milliseconds: 360);
  static const Duration inlineSearchDebounce = Duration(milliseconds: 300);
  static const Duration textPulseTransition = Duration(milliseconds: 420);
  static const Duration pressMinVisible = Duration(milliseconds: 90);
  static const Duration checkComplete = Duration(milliseconds: 600);
  static const Duration checkboxPress = Duration(milliseconds: 160);
  static const Duration checkboxBorder = Duration(milliseconds: 220);
  static const Duration checkboxFill = Duration(milliseconds: 260);
  static const Duration checkboxStroke = Duration(milliseconds: 270);
  static const Duration checkboxStrokeDelay = Duration(milliseconds: 95);
  static const Duration checkboxSettle = Duration(milliseconds: 470);
  static const Duration checkboxRing = Duration(milliseconds: 570);
  static const Duration checkboxBurst = Duration(milliseconds: 490);
  static const Duration checkboxUncheck = Duration(milliseconds: 360);
  static const Duration checkboxSparkDelayTwo = Duration(milliseconds: 40);
  static const Duration checkboxSparkDelayThree = Duration(milliseconds: 75);
  static const Duration taskEnter = Duration(milliseconds: 240);
  static const Duration taskExit = Duration(milliseconds: 220);
  static const Duration draftExit = Duration(milliseconds: 280);
  static const Duration morphMenu = Duration(milliseconds: 380);
  static const Duration morphMenuClose = Duration(milliseconds: 200);

  /// Progress at which a closing morph menu is visually back on its button,
  /// so the route can be released and the real button taps again.
  static const double morphMenuHandoffProgress = 0.04;

  /// Push and pop of secondary pages (iOS uses ~0.5s with a long ease-out).
  static const Duration dialog = Duration(milliseconds: 260);

  /// Idle wait after launch before unvisited tabs are built offstage, and the
  /// gap between them.
  static const Duration tabWarmUpDelay = Duration(milliseconds: 1500);
  static const Duration tabWarmUpGap = Duration(milliseconds: 600);
  static const Duration pageTransition = Duration(milliseconds: 420);
  static const Duration draftCollapse = Duration(milliseconds: 320);
  static const Duration taskStateFade = Duration(milliseconds: 160);
  static const Duration sectionExpand = Duration(milliseconds: 240);
  static const Duration feedbackSnackBarDuration = Duration(seconds: 2);

  /// Time a notice gets to spring away after its visible duration.
  static const Duration noticeExitLead = Duration(milliseconds: 320);
  static const int maxStaggerItems = 12;

  static const Curve enter = Curves.easeOutCubic;
  static const Curve emphasized = Curves.easeOutBack;
  static const Curve standard = Curves.easeInOut;

  /// Drives the checkbox completion timeline; per-phase easing is applied on top.
  static const Curve checkTimeline = Curves.linear;
  static const Curve checkTextFade = Curves.ease;

  static Motion motion(BuildContext context, AppMotionPreset preset) {
    if (reduced(context) || preset == AppMotionPreset.none) {
      return const Motion.none();
    }

    return switch (preset) {
      AppMotionPreset.effect => const CupertinoMotion.smooth(),
      AppMotionPreset.spatial => const CupertinoMotion.smooth(),
      AppMotionPreset.interactive => const CupertinoMotion.interactive(),
      AppMotionPreset.route => const CupertinoMotion.snappy(),
      AppMotionPreset.none => const Motion.none(),
    };
  }

  static Curve motionCurve(BuildContext context, AppMotionPreset preset) {
    return motion(context, preset).toCurve;
  }

  static Motion revealMotion(BuildContext context) {
    return subtleMotion(context, AppMotionPreset.spatial);
  }

  static Motion taskRevealMotion(BuildContext context) {
    if (systemReduced(context)) return const Motion.none();
    return const CupertinoMotion.smooth(snapToEnd: true);
  }

  static Motion taskListTransitionMotion(BuildContext context) {
    if (systemReduced(context)) return const Motion.none();
    return const CupertinoMotion(
      duration: taskStateFade,
      bounce: taskListTransitionBounce,
      snapToEnd: true,
    );
  }

  static Motion taskCompleteMotion(BuildContext context) {
    if (systemReduced(context)) return const Motion.none();
    return const CupertinoMotion.snappy(snapToEnd: true);
  }

  static Motion taskInteractiveMotion(BuildContext context) {
    if (systemReduced(context)) return const Motion.none();
    return const CupertinoMotion.smooth(snapToEnd: true);
  }

  static Motion taskStackMotion(BuildContext context) {
    if (systemReduced(context)) return const Motion.none();
    return const CupertinoMotion.smooth(
      duration: AppTaskStackTokens.taskStackExpand,
      snapToEnd: true,
    );
  }

  static Motion segmentedControlIndicatorMotion(BuildContext context) {
    if (reduced(context)) return const Motion.none();
    return const CupertinoMotion.smooth(
      duration: segmentedControlIndicator,
      snapToEnd: true,
    );
  }

  static Motion bottomNavActiveMotion(BuildContext context) {
    if (reduced(context)) return const Motion.none();
    return const CupertinoMotion.bouncy(
      duration: segmentedControlIndicator,
    );
  }

  /// Springy pop-in for in-app notices (feedback toasts, status pills).
  static Motion noticeEnterMotion(BuildContext context) {
    if (reduced(context)) return const Motion.none();
    return const CupertinoMotion.bouncy(snapToEnd: true);
  }

  /// Quick, bounce-free spring that tucks a notice away.
  static Motion noticeExitMotion(BuildContext context) {
    if (reduced(context)) return const Motion.none();
    return const CupertinoMotion.snappy(
      duration: noticeExitLead,
      snapToEnd: true,
    );
  }

  static Motion contextMenuMotion(BuildContext context) {
    if (reduced(context)) return const Motion.none();
    return const CupertinoMotion.smooth(
      duration: fast,
      snapToEnd: true,
    );
  }

  /// Spring behind the tap menu that grows out of its button; the slight
  /// overshoot is what makes the surface feel liquid.
  static Motion morphMenuMotion(BuildContext context) {
    if (reduced(context)) return const Motion.none();
    return const CupertinoMotion.snappy(
      duration: morphMenu,
      snapToEnd: true,
    );
  }

  /// Quick, bounce-free return so the button is tappable again right away.
  static Motion morphMenuCloseMotion(BuildContext context) {
    if (reduced(context)) return const Motion.none();
    return const CupertinoMotion.snappy(
      duration: morphMenuClose,
      snapToEnd: true,
    );
  }

  static Motion bottomSheetResizeMotion(BuildContext context) {
    if (systemReduced(context)) return const Motion.none();
    return const CupertinoMotion.smooth(
      duration: bottomSheetResize,
      snapToEnd: true,
    );
  }

  static Motion slidableActionRevealMotion(BuildContext context) {
    if (systemReduced(context)) return const Motion.none();
    return const CupertinoMotion.bouncy(
      duration: slidableActionReveal,
      extraBounce: slidableActionRevealBounce,
    );
  }

  static Motion inlineSearchMotion(BuildContext context) {
    if (systemReduced(context)) return const Motion.none();
    return const CupertinoMotion.smooth(
      duration: inlineSearchTransition,
      snapToEnd: true,
    );
  }

  static Motion draftExitMotion(BuildContext context) {
    if (systemReduced(context)) return const Motion.none();
    return const CupertinoMotion.smooth(
      duration: draftExit,
      snapToEnd: true,
    );
  }

  // 高度收拢用临界阻尼弹簧：单调无过冲，下方兄弟项做纯物理减速平移，
  // 不会像 bouncy 弹簧那样过冲后被 clamp 截断成「手搓关键帧」的观感。
  static Motion draftCollapseMotion(BuildContext context) {
    if (systemReduced(context)) return const Motion.none();
    return const CupertinoMotion.smooth(
      duration: draftCollapse,
      snapToEnd: true,
    );
  }

  static Motion textPulseMotion(BuildContext context) {
    if (reduced(context)) return const Motion.none();
    return const CupertinoMotion.smooth(
      duration: textPulseTransition,
      snapToEnd: true,
    );
  }

  static Motion pageSwitchMotion(BuildContext context) {
    if (systemReduced(context)) return const Motion.none();
    return const Motion.curved(pageSwitch, Curves.easeOutCubic);
  }

  static Motion subtleMotion(BuildContext context, AppMotionPreset preset) {
    if (systemReduced(context) || preset == AppMotionPreset.none) {
      return const Motion.none();
    }

    return switch (preset) {
      AppMotionPreset.effect => const CupertinoMotion.smooth(),
      AppMotionPreset.spatial => const CupertinoMotion.smooth(),
      AppMotionPreset.interactive => const CupertinoMotion.interactive(),
      AppMotionPreset.route => const CupertinoMotion.snappy(),
      AppMotionPreset.none => const Motion.none(),
    };
  }

  static double revealOpacity(double progress) {
    final clamped = progress
        .clamp(
          hiddenProgress,
          visibleProgress,
        )
        .toDouble();
    return clamped * clamped;
  }

  static Curve routeTransitionCurve(
    BuildContext context, {
    Duration duration = normal,
  }) {
    if (systemReduced(context)) return Curves.linear;
    return _EndpointSafeCurve(
      CupertinoMotion.smooth(duration: duration, snapToEnd: true).toCurve,
      duration: duration,
    );
  }

  static double pageSwitchOpacity(double progress) {
    final clamped = progress
        .clamp(
          hiddenProgress,
          visibleProgress,
        )
        .toDouble();
    return pageSwitchMinOpacity +
        ((restOpacity - pageSwitchMinOpacity) * clamped);
  }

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
    return userReduced(context) || systemReduced(context);
  }

  static bool reduceExpensiveEffects(BuildContext context) {
    return Theme.of(context).platform == TargetPlatform.android;
  }

  static bool userReduced(BuildContext context) {
    final scope = AppMotionScope.maybeOf(context);
    return scope?.reduceMotion ?? false;
  }

  static bool systemReduced(BuildContext context) {
    final mediaQuery = MediaQuery.maybeOf(context);
    return mediaQuery?.disableAnimations == true;
  }

  static bool shouldStagger(
    BuildContext context, {
    int itemCount = 0,
  }) {
    return !reduced(context) && itemCount <= maxStaggerItems;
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

class _EndpointSafeCurve extends Curve {
  const _EndpointSafeCurve(
    this.parent, {
    required this.duration,
  });

  final Curve parent;
  final Duration duration;

  @override
  double transformInternal(double t) {
    if (t <= AppMotion.hiddenProgress) return AppMotion.hiddenProgress;
    if (t >= AppMotion.visibleProgress) return AppMotion.visibleProgress;
    final motionTime =
        t * duration.inMicroseconds / Duration.microsecondsPerSecond;
    return parent
        .transform(motionTime)
        .clamp(AppMotion.hiddenProgress, AppMotion.visibleProgress)
        .toDouble();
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
