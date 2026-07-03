import 'package:allflow/core/theme/app_action_tokens.dart';
import 'package:allflow/core/theme/app_bottom_nav_tokens.dart';
import 'package:allflow/core/theme/app_icon_tokens.dart';
import 'package:allflow/core/theme/app_icons.dart';
import 'package:allflow/core/theme/app_large_title_tokens.dart';
import 'package:allflow/core/theme/app_colors.dart';
import 'package:allflow/core/theme/app_motion.dart';
import 'package:allflow/shared/widgets/app_bottom_nav.dart';
import 'package:allflow/core/theme/app_spacing.dart';
import 'package:allflow/shared/widgets/app_motion_indexed_stack.dart';
import 'package:allflow/shared/widgets/app_notification_dot.dart';
import 'package:allflow/shared/widgets/app_press_motion.dart';
import 'package:allflow/shared/widgets/app_glass_app_bar.dart';
import 'package:allflow/shared/widgets/sync_status_banner.dart';
import 'package:allflow/shared/widgets/animations/app_lottie_loader.dart';
import 'package:allflow/shared/widgets/actions/app_icon_button.dart';
import 'package:allflow/data/sync/sync_runtime_status.dart';
import 'package:allflow/features/navigation/presentation/widgets/main_navigation_shell.dart';
import 'package:figma_squircle/figma_squircle.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:motor/motor.dart';
import 'package:solar_icons/solar_icons.dart';

void main() {
  testWidgets('switches tabs without shell-level app bar', (tester) async {
    await tester.pumpWidget(const MaterialApp(home: _NavigationHarness()));
    await tester.pumpAndSettle();

    expect(find.text('page-0'), findsOneWidget);
    expect(find.byType(AppGlassAppBar), findsNothing);

    await tester.tap(find.byKey(const Key('bottom-tab-calendar')));
    await tester.pumpAndSettle();

    expect(find.text('page-1'), findsOneWidget);
    expect(find.byType(AppGlassAppBar), findsNothing);
    final indicatorMotion = tester.widget<SingleMotionBuilder>(
      find.byKey(AppBottomNav.selectedIndicatorKey),
    );
    expect(indicatorMotion.motion, isA<CupertinoMotion>());
    final hiddenPage = find.text('page-0', skipOffstage: false);
    final hiddenOffstages = tester.widgetList<Offstage>(
      find.ancestor(
        of: hiddenPage,
        matching: find.byType(Offstage, skipOffstage: false),
      ),
    );
    expect(hiddenOffstages.any((widget) => widget.offstage), isTrue);
    final hiddenTickers = tester.widgetList<TickerMode>(
      find.ancestor(
        of: hiddenPage,
        matching: find.byType(TickerMode, skipOffstage: false),
      ),
    );
    expect(hiddenTickers.any((widget) => !widget.enabled), isTrue);

    await tester.tap(find.byKey(const Key('bottom-tab-spaces')));
    await tester.pumpAndSettle();

    expect(find.text('page-2'), findsOneWidget);
  });

  testWidgets('tab page switching uses shared motor scale transition', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: ThemeData(platform: TargetPlatform.iOS),
        home: const _NavigationHarness(),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.byType(AppMotionIndexedStack), findsOneWidget);

    await tester.tap(find.byKey(const Key('bottom-tab-calendar')));
    await tester.pump();

    expect(find.text('page-0'), findsOneWidget);
    expect(find.text('page-1'), findsOneWidget);

    final incomingScale = tester
        .widgetList<Transform>(
          find.ancestor(
            of: find.text('page-1'),
            matching: find.byType(Transform),
          ),
        )
        .first;
    final scale = incomingScale.transform.getMaxScaleOnAxis();
    expect(
      scale,
      inInclusiveRange(
        AppMotion.pageSwitchEnterScale,
        AppMotion.restScale,
      ),
    );
    expect(AppMotion.pageSwitchScaleValue(0), AppMotion.pageSwitchEnterScale);
    expect(AppMotion.pageSwitchScaleValue(1), AppMotion.restScale);
    expect(AppMotion.pageSwitchOpacity(0), AppMotion.pageSwitchMinOpacity);
    expect(AppMotion.pageSwitchOpacity(1), AppMotion.restOpacity);
  });

  testWidgets('reverse tab switch paints incoming page above outgoing page', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: ThemeData(platform: TargetPlatform.iOS),
        home: const _NavigationHarness(),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const Key('bottom-tab-calendar')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('bottom-tab-today')));
    await tester.pump();

    expect(find.text('page-0'), findsOneWidget);
    expect(find.text('page-1'), findsOneWidget);

    final transitionStack = tester.widget<Stack>(
      find
          .descendant(
            of: find.byType(AppMotionIndexedStack),
            matching: find.byType(Stack),
          )
          .first,
    );
    expect(transitionStack.children.last.key, const ValueKey<int>(0));
  });

  testWidgets('capture button does not change current tab', (tester) async {
    await tester.pumpWidget(const MaterialApp(home: _NavigationHarness()));
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const Key('bottom-tab-calendar')));
    await tester.pumpAndSettle();
    expect(find.text('page-1'), findsOneWidget);

    await tester.tap(find.byKey(const Key('bottom-tab-capture')));
    await tester.pumpAndSettle();

    expect(find.text('capture-tapped:1'), findsOneWidget);
    expect(find.text('page-1'), findsOneWidget);
  });

  testWidgets('capture button hides on spaces and profile tabs',
      (tester) async {
    await tester.pumpWidget(const MaterialApp(home: _NavigationHarness()));
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('bottom-tab-capture')), findsOneWidget);

    await tester.tap(find.byKey(const Key('bottom-tab-spaces')));
    await tester.pumpAndSettle();
    expect(find.text('page-2'), findsOneWidget);
    expect(find.byKey(const Key('bottom-tab-capture')), findsNothing);

    await tester.tap(find.byKey(const Key('bottom-tab-profile')));
    await tester.pumpAndSettle();
    expect(find.text('page-3'), findsOneWidget);
    expect(find.byKey(const Key('bottom-tab-capture')), findsNothing);

    await tester.tap(find.byKey(const Key('bottom-tab-calendar')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('bottom-tab-capture')), findsOneWidget);
  });

  testWidgets('spaces tab shows notification dot for pending shared tasks', (
    tester,
  ) async {
    await tester.pumpWidget(
      const MaterialApp(home: _NavigationHarness(hasPendingSharedTasks: true)),
    );
    await tester.pumpAndSettle();

    final dot = find.descendant(
      of: find.byKey(const Key('bottom-tab-spaces')),
      matching: find.byType(AppNotificationDot),
    );
    expect(dot, findsOneWidget);
    expect(
      tester.getSize(dot),
      const Size.square(AppIconTokens.notificationDotSize),
    );
    expect(find.text('1'), findsNothing);
  });

  testWidgets('shell background and capture stay outside tab bar', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: ThemeData(platform: TargetPlatform.iOS),
        home: const _NavigationHarness(),
      ),
    );
    await tester.pumpAndSettle();

    final scaffold = tester.widget<Scaffold>(find.byType(Scaffold));
    expect(scaffold.backgroundColor, AppColors.background);
    expect(find.byType(AppBar), findsNothing);
    expect(find.byType(BackdropFilter), findsNothing);
    expect(
      tester.getSize(find.byKey(const Key('bottom-tab-capture'))),
      const Size.square(AppActionTokens.captureFabSize),
    );
    final captureButton = tester.widget<AppIconButton>(
      find.byKey(const Key('bottom-tab-capture')),
    );
    expect(captureButton.shadow, isNotNull);
    expect(captureButton.shadow, isNotEmpty);
    expect(find.text('+'), findsNothing);
    expect(AppIcons.plus, Icons.add_rounded);
    expect(AppIcons.plus, isNot(SolarIconsBold.plus));
    expect(find.byIcon(AppIcons.plus), findsOneWidget);

    final tabBar = find.byKey(const Key('bottom-tab-bar'));
    expect(
      find.descendant(
        of: tabBar,
        matching: find.byKey(const Key('bottom-tab-capture')),
      ),
      findsNothing,
    );

    final tabBarRect = tester.getRect(tabBar);
    final scaffoldWidth = tester.getSize(find.byType(Scaffold)).width;
    expect(tabBarRect.left, AppBottomNavTokens.barHorizontalMargin);
    expect(
      tabBarRect.right,
      scaffoldWidth - AppBottomNavTokens.barHorizontalMargin,
    );
    expect(tabBarRect.width, lessThan(scaffoldWidth));

    final tabBarContainer = tester.widget<Container>(tabBar);
    expect(tabBarContainer.color, isNull);
    expect(tabBarContainer.decoration, isA<ShapeDecoration>());
    final tabBarDecoration = tabBarContainer.decoration! as ShapeDecoration;
    expect(tabBarDecoration.color, AppColors.card);
    expect(tabBarDecoration.shape, isA<SmoothRectangleBorder>());
    expect(tabBarDecoration.shadows, isNotNull);
    expect(tabBarDecoration.shadows, isNotEmpty);
    expect(find.byKey(AppBottomNav.selectedIndicatorKey), findsOneWidget);
    expect(
      find.ancestor(
        of: tabBar,
        matching: find.byType(AppPressMotion),
      ),
      findsOneWidget,
    );
    final tabPressMotion = tester.widget<AppPressMotion>(
      find.ancestor(
        of: tabBar,
        matching: find.byType(AppPressMotion),
      ),
    );
    expect(tabPressMotion.pressScale, AppMotion.bottomNavPressScale);
  });

  testWidgets('floating capsule tab grows with shared press spring',
      (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: ThemeData(platform: TargetPlatform.iOS),
        home: const _NavigationHarness(),
      ),
    );
    await tester.pumpAndSettle();

    final tabBar = find.byKey(const Key('bottom-tab-bar'));
    final gesture = await tester.startGesture(tester.getCenter(tabBar));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 80));

    final pressTransforms = tester
        .widgetList<Transform>(
          find.ancestor(
            of: tabBar,
            matching: find.byType(Transform),
          ),
        )
        .map((transform) => transform.transform.getMaxScaleOnAxis());
    expect(pressTransforms.any((scale) => scale > AppMotion.restScale), isTrue);

    await gesture.up();
    await tester.pumpAndSettle();
  });

  testWidgets('floating capsule tab uses dark raised surface in dark theme',
      (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: ThemeData.dark(),
        home: const _NavigationHarness(),
      ),
    );
    await tester.pumpAndSettle();

    final scaffold = tester.widget<Scaffold>(find.byType(Scaffold));
    final tabBarContainer =
        tester.widget<Container>(find.byKey(const Key('bottom-tab-bar')));
    final tabBarDecoration = tabBarContainer.decoration! as ShapeDecoration;

    expect(scaffold.backgroundColor, AppColors.darkSurface);
    expect(find.byType(AppBar), findsNothing);
    expect(tabBarContainer.color, isNull);
    expect(tabBarDecoration.color, AppColors.darkSurfaceRaised);
  });

  testWidgets('android navigation keeps unified scale without expensive blur', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: ThemeData(platform: TargetPlatform.android),
        home: const _NavigationHarness(),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.byType(BackdropFilter), findsNothing);
    expect(find.byType(AppMotionIndexedStack), findsOneWidget);

    await tester.tap(find.byKey(const Key('bottom-tab-calendar')));
    await tester.pump();

    expect(find.byType(ImageFiltered), findsNothing);
    expect(find.text('page-0'), findsOneWidget);
    expect(find.text('page-1'), findsOneWidget);
  });

  testWidgets('shows sync banner while syncing', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: _NavigationHarness(
          syncStatus: SyncRuntimeStatus(
            phase: SyncPhase.pushing,
            completed: 1,
            total: 4,
          ),
        ),
      ),
    );
    await tester.pump();

    expect(find.text('正在上传到 Supabase，请不要退出软件'), findsOneWidget);
    expect(find.text('25% (1/4)'), findsOneWidget);
    expect(find.byType(AppLottieLoader), findsOneWidget);
    final bannerPosition = tester.widget<Positioned>(
      find
          .ancestor(
            of: find.byType(SyncStatusBanner),
            matching: find.byType(Positioned),
          )
          .first,
    );
    expect(
      bannerPosition.top,
      AppLargeTitleTokens.expandedHeight + AppSpacing.xs,
    );
  });
}

class _NavigationHarness extends StatefulWidget {
  const _NavigationHarness({
    this.syncStatus = const SyncRuntimeStatus.idle(),
    this.hasPendingSharedTasks = false,
  });

  final SyncRuntimeStatus syncStatus;
  final bool hasPendingSharedTasks;

  @override
  State<_NavigationHarness> createState() => _NavigationHarnessState();
}

class _NavigationHarnessState extends State<_NavigationHarness> {
  int _selectedIndex = 0;
  int _captureTaps = 0;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Expanded(
          child: MainNavigationShell(
            selectedIndex: _selectedIndex,
            pages: const [
              Center(child: Text('page-0')),
              Center(child: Text('page-1')),
              Center(child: Text('page-2')),
              Center(child: Text('page-3')),
            ],
            onTabSelected: (index) => setState(() => _selectedIndex = index),
            onCaptureTap: () => setState(() => _captureTaps += 1),
            onBackToHome: () => setState(() => _selectedIndex = 0),
            syncStatus: widget.syncStatus,
            hasPendingSharedTasks: widget.hasPendingSharedTasks,
          ),
        ),
        Text('capture-tapped:$_captureTaps'),
      ],
    );
  }
}
