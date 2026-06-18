import 'package:allflow/core/theme/app_action_tokens.dart';
import 'package:allflow/core/theme/app_icon_tokens.dart';
import 'package:allflow/core/theme/app_icons.dart';
import 'package:allflow/core/theme/app_large_title_tokens.dart';
import 'package:allflow/core/theme/app_colors.dart';
import 'package:allflow/core/theme/app_motion.dart';
import 'package:allflow/core/theme/app_page_layout_tokens.dart';
import 'package:allflow/core/theme/app_spacing.dart';
import 'package:allflow/shared/widgets/app_motion_blurred_transition.dart';
import 'package:allflow/shared/widgets/app_motion_indexed_stack.dart';
import 'package:allflow/shared/widgets/app_notification_dot.dart';
import 'package:allflow/shared/widgets/app_edge_fade_overlay.dart';
import 'package:allflow/shared/widgets/app_glass_app_bar.dart';
import 'package:allflow/shared/widgets/sync_status_banner.dart';
import 'package:allflow/shared/widgets/animations/app_lottie_loader.dart';
import 'package:allflow/shared/widgets/actions/app_icon_button.dart';
import 'package:allflow/data/sync/sync_runtime_status.dart';
import 'package:allflow/features/navigation/presentation/widgets/main_navigation_shell.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:solar_icons/solar_icons.dart';

void main() {
  testWidgets('shows app bar title and switches tabs', (tester) async {
    await tester.pumpWidget(const MaterialApp(home: _NavigationHarness()));
    await tester.pumpAndSettle();

    expect(find.text('收集箱'), findsNothing);
    expect(find.text('page-0'), findsOneWidget);
    expect(find.byType(AppGlassAppBar), findsNothing);

    await tester.tap(find.byKey(const Key('bottom-tab-calendar')));
    await tester.pumpAndSettle();

    expect(find.text('日历'), findsWidgets);
    expect(find.text('page-1'), findsOneWidget);
    expect(find.byType(AppGlassAppBar), findsOneWidget);

    await tester.tap(find.byKey(const Key('bottom-tab-spaces')));
    await tester.pumpAndSettle();

    expect(find.text('空间'), findsWidgets);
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

  testWidgets('tab title switches with shared blur transition', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: ThemeData(platform: TargetPlatform.iOS),
        home: const _NavigationHarness(),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.byType(AppMotionBlurredTransition), findsNothing);

    await tester.tap(find.byKey(const Key('bottom-tab-calendar')));
    await tester.pump();

    expect(find.text('日历'), findsOneWidget);
    expect(find.byType(AppMotionBlurredTransition), findsOneWidget);

    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('bottom-tab-spaces')));
    await tester.pump();

    expect(find.text('日历'), findsOneWidget);
    expect(find.text('空间'), findsOneWidget);
    expect(find.byType(ImageFiltered), findsWidgets);
  });

  testWidgets('tab title remains centered during page switch animation', (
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
    await tester.pump();

    final appBarCenterX = tester.getCenter(find.byType(AppBar)).dx;
    final calendarTitleCenterX = tester.getCenter(find.text('日历')).dx;
    expect(calendarTitleCenterX, appBarCenterX);
  });

  testWidgets('capture button does not change current tab', (tester) async {
    await tester.pumpWidget(const MaterialApp(home: _NavigationHarness()));
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const Key('bottom-tab-profile')));
    await tester.pumpAndSettle();
    expect(find.text('page-3'), findsOneWidget);

    await tester.tap(find.byKey(const Key('bottom-tab-capture')));
    await tester.pumpAndSettle();

    expect(find.text('capture-tapped:1'), findsOneWidget);
    expect(find.text('page-3'), findsOneWidget);
    expect(find.text('我的'), findsWidgets);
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

  testWidgets('solid bars use page background and capture is outside tab bar', (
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

    final appBar = tester.widget<AppBar>(find.byType(AppBar));
    final scaffold = tester.widget<Scaffold>(find.byType(Scaffold));
    expect(scaffold.extendBodyBehindAppBar, isTrue);
    expect(scaffold.backgroundColor, AppColors.background);
    expect(appBar.elevation, 0);
    expect(appBar.scrolledUnderElevation, 0);
    expect(appBar.backgroundColor, Colors.transparent);
    expect(find.byType(BackdropFilter), findsNothing);
    final fadeDecoration = tester
        .widget<Container>(
          find.byKey(AppEdgeFadeOverlay.appBarKey),
        )
        .decoration! as BoxDecoration;
    final fadeGradient = fadeDecoration.gradient as LinearGradient;
    expect(fadeGradient.stops, AppPageLayoutTokens.topActionFadeStops);
    expect(fadeGradient.colors, [
      AppColors.background.withValues(
        alpha: AppPageLayoutTokens.topActionFadeTopOpacity,
      ),
      AppColors.background.withValues(
        alpha: AppPageLayoutTokens.topActionFadeMiddleOpacity,
      ),
      AppColors.background.withValues(
        alpha: AppPageLayoutTokens.topActionFadeBottomOpacity,
      ),
    ]);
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

    final tabBarContainer = tester.widget<Container>(tabBar);
    expect(tabBarContainer.decoration, isNull);
    expect(tabBarContainer.color, AppColors.background);
  });

  testWidgets('solid bars use dark surface in dark theme', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: ThemeData.dark(),
        home: const _NavigationHarness(),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const Key('bottom-tab-calendar')));
    await tester.pumpAndSettle();

    final appBar = tester.widget<AppBar>(find.byType(AppBar));
    final scaffold = tester.widget<Scaffold>(find.byType(Scaffold));
    final tabBarContainer =
        tester.widget<Container>(find.byKey(const Key('bottom-tab-bar')));

    expect(scaffold.backgroundColor, AppColors.darkSurface);
    expect(appBar.backgroundColor, Colors.transparent);
    final fadeDecoration = tester
        .widget<Container>(
          find.byKey(AppEdgeFadeOverlay.appBarKey),
        )
        .decoration! as BoxDecoration;
    final fadeGradient = fadeDecoration.gradient as LinearGradient;
    expect(fadeGradient.colors, [
      AppColors.darkSurface.withValues(
        alpha: AppPageLayoutTokens.topActionFadeTopOpacity,
      ),
      AppColors.darkSurface.withValues(
        alpha: AppPageLayoutTokens.topActionFadeMiddleOpacity,
      ),
      AppColors.darkSurface.withValues(
        alpha: AppPageLayoutTokens.topActionFadeBottomOpacity,
      ),
    ]);
    expect(tabBarContainer.color, AppColors.darkSurface);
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
    expect(find.text('收集箱'), findsNothing);

    await tester.tap(find.byKey(const Key('bottom-tab-calendar')));
    await tester.pump();

    expect(find.text('日历'), findsOneWidget);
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
