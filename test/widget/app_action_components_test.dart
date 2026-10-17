import 'dart:io';

import 'package:allflow/core/theme/app_action_tokens.dart';
import 'package:allflow/core/theme/app_colors.dart';
import 'package:allflow/core/theme/app_icons.dart';
import 'package:allflow/core/theme/app_icon_tokens.dart';
import 'package:allflow/core/theme/app_motion.dart';
import 'package:allflow/core/theme/app_radius.dart';
import 'package:allflow/core/theme/app_shapes.dart';
import 'package:allflow/core/theme/app_spacing.dart';
import 'package:allflow/core/theme/app_theme.dart';
import 'package:allflow/data/sync/sync_runtime_status.dart';
import 'package:allflow/features/auth/presentation/widgets/auth_text_field.dart';
import 'package:allflow/features/capture/presentation/widgets/capture_round_icon_action.dart';
import 'package:allflow/features/capture/presentation/widgets/capture_tokens.dart';
import 'package:allflow/shared/navigation/app_page_route.dart';
import 'package:allflow/shared/widgets/actions/app_danger_round_icon_action.dart';
import 'package:allflow/shared/widgets/actions/app_header_round_icon_action.dart';
import 'package:allflow/shared/widgets/actions/app_header_round_menu_action.dart';
import 'package:allflow/shared/widgets/actions/app_action_row.dart';
import 'package:allflow/shared/widgets/actions/app_button.dart';
import 'package:allflow/shared/widgets/actions/app_chip.dart';
import 'package:allflow/shared/widgets/actions/app_icon_button.dart';
import 'package:allflow/shared/widgets/actions/app_pressable_surface.dart';
import 'package:allflow/shared/widgets/actions/app_segmented_control.dart';
import 'package:allflow/shared/widgets/app_card.dart';
import 'package:allflow/shared/widgets/app_empty_state.dart';
import 'package:allflow/shared/widgets/app_glass_app_bar.dart';
import 'package:allflow/shared/widgets/app_header_action_slot.dart';
import 'package:allflow/shared/widgets/app_icon_badge.dart';
import 'package:allflow/shared/widgets/app_inline_header_search.dart';
import 'package:allflow/shared/widgets/app_motion_opacity.dart';
import 'package:allflow/shared/widgets/app_motion_reveal.dart';
import 'package:allflow/shared/widgets/app_page_scaffold.dart';
import 'package:allflow/shared/widgets/app_section_header.dart';
import 'package:allflow/shared/widgets/app_edge_fade_overlay.dart';
import 'package:allflow/shared/widgets/app_soft_edge_blur.dart';
import 'package:allflow/shared/widgets/app_top_fade_mask.dart';
import 'package:allflow/shared/widgets/app_task_card.dart';
import 'package:allflow/shared/widgets/sync_status_banner.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:figma_squircle/figma_squircle.dart';
import 'package:motor/motor.dart';

void main() {
  test('AppTheme uses standard InkRipple in light and dark modes', () {
    expect(AppTheme.light.splashFactory, same(InkRipple.splashFactory));
    expect(AppTheme.dark.splashFactory, same(InkRipple.splashFactory));
  });

  testWidgets('AppShapes exposes shared Figma smooth corner tokens',
      (tester) async {
    final shape = AppShapes.smoothRect(AppRadius.card);

    expect(AppRadius.sm, 12);
    expect(AppRadius.dayCell, 16);
    expect(AppRadius.taskCard, 16);
    expect(AppRadius.card, 18);
    expect(AppRadius.button, AppRadius.taskCard);
    expect(AppRadius.input, AppRadius.taskCard);
    expect(AppRadius.pageOptionCard, 20);
    expect(AppRadius.dialog, 20);
    expect(AppRadius.sheet, 20);
    expect(AppShapeTokens.cornerSmoothing, 0.65);
    expect(shape, isA<SmoothRectangleBorder>());
    expect(shape.borderRadius, isA<SmoothBorderRadius>());
  });

  test('lib rounded rectangles stay on AppShapes smooth corners', () {
    final offenders = <String>[];
    final bannedPatterns = <String>[
      'BorderRadius.circular(',
      'BorderRadius.only(',
      'BorderRadius.all(',
      'RoundedRectangleBorder(',
      'ContinuousRectangleBorder(',
      'ClipRRect(',
      'RRect.',
      'drawRRect(',
      'addRRect(',
      'OutlineInputBorder(',
    ];
    final allowlistedFiles = <String>{
      _normalizedPath('lib/core/theme/app_shapes.dart'),
    };

    for (final file in _dartFilesUnder('lib')) {
      final normalizedPath = _normalizedPath(file.path);
      if (allowlistedFiles.contains(normalizedPath)) continue;

      final lines = file.readAsLinesSync();
      for (var i = 0; i < lines.length; i += 1) {
        final trimmed = lines[i].trimLeft();
        if (trimmed.startsWith('//')) continue;
        for (final pattern in bannedPatterns) {
          if (trimmed.contains(pattern)) {
            offenders.add('$normalizedPath:${i + 1}: $pattern');
          }
        }
      }
    }

    expect(
      offenders,
      isEmpty,
      reason: 'Rounded rectangles must use AppShapes Figma smooth helpers.',
    );
  });

  testWidgets('AppCard renders with Figma smooth rectangle shape',
      (tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: AppCard(
            child: Text('卡片'),
          ),
        ),
      ),
    );

    final material = tester.widget<Material>(
      find.descendant(
          of: find.byType(AppCard), matching: find.byType(Material)),
    );
    expect(material.shape, isA<SmoothRectangleBorder>());
  });

  testWidgets('AppCard lets its InkWell ripple paint over the card surface',
      (tester) async {
    var tapped = false;
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: AppCard(
            onTap: () => tapped = true,
            child: const Text('可点击卡片'),
          ),
        ),
      ),
    );

    final inkWell = find.descendant(
      of: find.byType(AppCard),
      matching: find.byType(InkWell),
    );
    expect(inkWell, findsOneWidget);
    expect(
      find.descendant(of: inkWell, matching: find.byType(Material)),
      findsNothing,
    );

    await tester.tap(find.text('可点击卡片'));
    expect(tapped, isTrue);
  });

  testWidgets('AppTaskCard dark surface matches sampled Reminders card grey',
      (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: ThemeData.dark(),
        home: const Scaffold(
          body: AppTaskCard(title: '任务'),
        ),
      ),
    );

    final material = tester.widget<Material>(
      find.descendant(
        of: find.byType(AppTaskCard),
        matching: find.byType(Material),
      ),
    );
    expect(AppColors.darkTaskCardSurface, const Color(0xFF2C2C2E));
    expect(material.color, AppColors.darkTaskCardSurface);
  });

  testWidgets('AppPressableSurface uses smooth shape unless customBorder wins',
      (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: Column(
            children: [
              AppPressableSurface(
                backgroundColor: AppColors.surfaceRaised,
                borderRadius: BorderRadius.circular(AppRadius.sm),
                child: const Text('smooth'),
              ),
              AppPressableSurface(
                backgroundColor: AppColors.surfaceRaised,
                customBorder: const StadiumBorder(),
                child: const Text('custom'),
              ),
            ],
          ),
        ),
      ),
    );

    final smoothMaterial = tester
        .widgetList<Material>(
          find.ancestor(
              of: find.text('smooth'), matching: find.byType(Material)),
        )
        .firstWhere((material) => material.shape is SmoothRectangleBorder);
    final customMaterial = tester
        .widgetList<Material>(
          find.ancestor(
              of: find.text('custom'), matching: find.byType(Material)),
        )
        .firstWhere((material) => material.shape is StadiumBorder);
    expect(smoothMaterial.shape, isA<SmoothRectangleBorder>());
    expect(customMaterial.shape, isA<StadiumBorder>());
    expect(smoothMaterial.clipBehavior, Clip.antiAlias);
    expect(customMaterial.clipBehavior, Clip.antiAlias);
  });

  testWidgets('circle icon buttons remain true circles', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: AppIconButton(
            icon: Icons.search,
            tooltip: '搜索',
            onPressed: () {},
          ),
        ),
      ),
    );

    final material = tester.widget<Material>(
      find.descendant(
        of: find.byType(AppIconButton),
        matching: find.byType(Material),
      ),
    );
    expect(material.shape, isA<CircleBorder>());
  });

  testWidgets('AppTheme core shapes use Figma smooth corners', (tester) async {
    final theme = AppTheme.light;

    expect(theme.cardTheme.shape, isA<SmoothRectangleBorder>());
    expect(theme.snackBarTheme.shape, isA<SmoothRectangleBorder>());
    expect(theme.chipTheme.shape, isA<SmoothRectangleBorder>());
    expect(theme.inputDecorationTheme.border, isA<AppSmoothInputBorder>());
    expect(
      theme.inputDecorationTheme.enabledBorder,
      isA<AppSmoothInputBorder>(),
    );
    expect(
      theme.inputDecorationTheme.focusedBorder,
      isA<AppSmoothInputBorder>(),
    );
  });

  testWidgets('AppTheme dark uses pure black base surface only',
      (tester) async {
    final theme = AppTheme.dark;

    expect(AppColors.darkSurface, Colors.black);
    expect(theme.scaffoldBackgroundColor, Colors.black);
    expect(theme.colorScheme.surface, Colors.black);
    expect(theme.colorScheme.primary, AppColors.darkPrimary);
    expect(AppColors.primary, const Color(0xFF007AFF));
    expect(AppColors.darkPrimaryLight, const Color(0xFF1D2D4A));
    expect(AppColors.darkSurfaceRaised, const Color(0xFF1C1C1E));
    expect(AppColors.darkSurfaceSecondary, const Color(0xFF252A35));
    expect(AppColors.darkSurfaceMuted, const Color(0xFF2A3040));
  });

  testWidgets('AppShapes supports non-uniform smooth rectangle corners',
      (tester) async {
    final shape = AppShapes.smoothRectOnly(topLeft: AppRadius.sheet);

    expect(shape, isA<SmoothRectangleBorder>());
    expect(shape.borderRadius, isA<SmoothBorderRadius>());
    expect(shape.borderRadius.topLeft.x, AppRadius.sheet);
    expect(shape.borderRadius.topRight.x, 0);
    expect(shape.borderRadius.bottomLeft.x, 0);
    expect(shape.borderRadius.bottomRight.x, 0);
  });

  testWidgets('shared rounded surfaces use smooth rectangle decorations',
      (tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: Column(
            children: [
              AppEmptyState(
                icon: Icons.inbox_outlined,
                message: '无任务',
              ),
              AppIconBadge(
                icon: Icons.star,
                backgroundColor: AppColors.surfaceMuted,
                iconColor: AppColors.textPrimary,
              ),
              AppSectionHeader(title: '任务', count: 3),
              SyncStatusBanner(
                status: SyncRuntimeStatus(
                  phase: SyncPhase.pulling,
                  completed: 1,
                  total: 2,
                ),
              ),
            ],
          ),
        ),
      ),
    );

    final emptyShell = tester.widget<Container>(
      find.byKey(AppEmptyState.standardShellKey),
    );
    expect(emptyShell.decoration, isA<ShapeDecoration>());
    expect(
      (emptyShell.decoration! as ShapeDecoration).shape,
      isA<SmoothRectangleBorder>(),
    );

    final roundedBadge = tester
        .widgetList<Container>(
          find.descendant(
            of: find.byType(AppIconBadge),
            matching: find.byType(Container),
          ),
        )
        .firstWhere((container) => container.decoration is ShapeDecoration);
    expect(roundedBadge.decoration, isA<ShapeDecoration>());
    expect(
      (roundedBadge.decoration! as ShapeDecoration).shape,
      isA<SmoothRectangleBorder>(),
    );

    final sectionBadge = tester
        .widgetList<Container>(
          find.descendant(
            of: find.byType(AppSectionHeader),
            matching: find.byType(Container),
          ),
        )
        .firstWhere((container) => container.decoration != null);
    expect(sectionBadge.decoration, isA<ShapeDecoration>());
    expect(
      (sectionBadge.decoration! as ShapeDecoration).shape,
      isA<SmoothRectangleBorder>(),
    );

    final syncBanner = tester
        .widgetList<Container>(
          find.descendant(
            of: find.byType(SyncStatusBanner),
            matching: find.byType(Container),
          ),
        )
        .firstWhere((container) => container.decoration != null);
    expect(syncBanner.decoration, isA<ShapeDecoration>());
    expect(
      (syncBanner.decoration! as ShapeDecoration).shape,
      isA<SmoothRectangleBorder>(),
    );
  });

  testWidgets('shared circle badges remain true circles', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: AppIconBadge(
            icon: Icons.star,
            backgroundColor: AppColors.surfaceMuted,
            iconColor: AppColors.textPrimary,
            shape: AppIconBadgeShape.circle,
          ),
        ),
      ),
    );

    final badge = tester.widget<Container>(
      find.descendant(
        of: find.byType(AppIconBadge),
        matching: find.byType(Container),
      ),
    );
    expect(badge.decoration, isA<BoxDecoration>());
    expect((badge.decoration! as BoxDecoration).shape, BoxShape.circle);
  });

  testWidgets('feature text fields use smooth input borders', (tester) async {
    final controller = TextEditingController();
    addTearDown(controller.dispose);

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: AuthTextField(
            controller: controller,
            label: '邮箱',
            hint: '请输入邮箱',
          ),
        ),
      ),
    );

    final field = tester.widget<TextField>(
      find.descendant(
        of: find.byType(TextFormField),
        matching: find.byType(TextField),
      ),
    );
    expect(field.decoration!.enabledBorder, isA<AppSmoothInputBorder>());
    expect(field.decoration!.focusedBorder, isA<AppSmoothInputBorder>());
    final enabledBorder =
        field.decoration!.enabledBorder! as AppSmoothInputBorder;
    final focusedBorder =
        field.decoration!.focusedBorder! as AppSmoothInputBorder;
    expect(enabledBorder.radius, AppRadius.input);
    expect(focusedBorder.radius, AppRadius.input);
  });

  testWidgets('password text fields toggle visibility with Solar icons',
      (tester) async {
    final controller = TextEditingController(text: 'secret');
    addTearDown(controller.dispose);

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: AuthTextField(
            controller: controller,
            label: '密码',
            hint: '请输入密码',
            isPassword: true,
          ),
        ),
      ),
    );

    TextField field() => tester.widget<TextField>(
          find.descendant(
            of: find.byType(TextFormField),
            matching: find.byType(TextField),
          ),
        );

    expect(field().obscureText, isTrue);
    expect(find.byIcon(AppIcons.visibility), findsOneWidget);
    expect(find.byIcon(AppIcons.visibility_off), findsNothing);
    expect(find.byType(IconButton), findsNothing);
    final fieldRect = tester.getRect(find.byType(TextFormField));
    final visibilityRect = tester.getRect(find.byIcon(AppIcons.visibility));
    expect(fieldRect.right - visibilityRect.center.dx, lessThan(56));
    expect(visibilityRect.center.dx, greaterThan(fieldRect.center.dx));

    await tester.tap(find.byTooltip('显示密码'));
    await tester.pump();

    expect(field().obscureText, isFalse);
    expect(find.byIcon(AppIcons.visibility_off), findsOneWidget);
    expect(find.byIcon(AppIcons.visibility), findsNothing);
  });

  testWidgets('AppInlineHeaderSearch expands with shared motor motion', (
    tester,
  ) async {
    var query = '';
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: StatefulBuilder(
            builder: (context, setState) {
              return AppInlineHeaderSearch(
                query: query,
                hintText: '搜索',
                tooltip: '搜索',
                onQueryChanged: (value) => setState(() => query = value),
              );
            },
          ),
        ),
      ),
    );

    await tester.tap(find.byTooltip('搜索'));
    await tester.pump();

    final motionBuilder = tester.widget<SingleMotionBuilder>(
      find.byKey(AppInlineHeaderSearch.motionKey),
    );
    expect(motionBuilder.motion, isA<CupertinoMotion>());
    expect(find.byType(AlertDialog), findsNothing);
  });

  testWidgets('AppMotion exposes iOS-like motor presets and reduced motion', (
    tester,
  ) async {
    late BuildContext capturedContext;

    await tester.pumpWidget(
      MaterialApp(
        home: Builder(
          builder: (context) {
            capturedContext = context;
            return const SizedBox.shrink();
          },
        ),
      ),
    );

    expect(
      AppMotion.motion(capturedContext, AppMotionPreset.effect),
      isA<CupertinoMotion>(),
    );
    expect(
      AppMotion.motion(capturedContext, AppMotionPreset.spatial),
      isA<CupertinoMotion>(),
    );
    expect(
      AppMotion.motion(capturedContext, AppMotionPreset.interactive),
      isA<CupertinoMotion>(),
    );
    final taskStackMotion = AppMotion.taskStackMotion(capturedContext);
    expect(taskStackMotion, isA<CupertinoMotion>());
    expect((taskStackMotion as CupertinoMotion).bounce, 0);

    final selectionMotion =
        AppMotion.segmentedControlIndicatorMotion(capturedContext);
    expect(selectionMotion, isA<CupertinoMotion>());
    expect((selectionMotion as CupertinoMotion).bounce, 0);

    final tabActiveMotion = AppMotion.bottomNavActiveMotion(capturedContext);
    expect(tabActiveMotion, isA<CupertinoMotion>());
    expect((tabActiveMotion as CupertinoMotion).bounce, greaterThan(0));

    final slidableRevealMotion =
        AppMotion.slidableActionRevealMotion(capturedContext);
    expect(slidableRevealMotion, isA<CupertinoMotion>());
    final slidableRevealSpring = slidableRevealMotion as CupertinoMotion;
    expect(slidableRevealSpring.duration, AppMotion.slidableActionReveal);
    expect(
      slidableRevealSpring.bounce,
      0.3 + AppMotion.slidableActionRevealBounce,
    );
    expect(slidableRevealSpring.snapToEnd, isFalse);

    final pageSwitchMotion = AppMotion.pageSwitchMotion(capturedContext);
    expect(pageSwitchMotion, isA<CurvedMotion>());
    final pageSwitchCurve = pageSwitchMotion as CurvedMotion;
    expect(pageSwitchCurve.duration, AppMotion.pageSwitch);
    expect(AppMotion.pageSwitch, AppMotion.normal);
    expect(AppMotion.pageSwitchOffset, 24);
    expect(pageSwitchCurve.curve, Curves.easeOutCubic);
    expect(AppMotion.pageSwitchMinOpacity, greaterThanOrEqualTo(0.95));

    await tester.pumpWidget(
      MaterialApp(
        home: AppMotionScope(
          reduceMotion: true,
          child: Builder(
            builder: (context) {
              capturedContext = context;
              return const SizedBox.shrink();
            },
          ),
        ),
      ),
    );

    expect(
      AppMotion.motion(capturedContext, AppMotionPreset.interactive),
      isA<NoMotion>(),
    );
  });

  testWidgets('appSecondaryPageRoute uses shared page switch motion tokens', (
    tester,
  ) async {
    final route = appSecondaryPageRoute<void>(
      builder: (_) => const Text('目标页面'),
    ) as PageRoute<void>;

    expect(route.transitionDuration, AppMotion.pageTransition);
    expect(route.reverseTransitionDuration, AppMotion.pageTransition);
    expect(route.opaque, isTrue);
  });

  testWidgets('appRouteTransition uses the shared Motor-driven page slide', (
    tester,
  ) async {
    await tester.pumpWidget(
      Directionality(
        textDirection: TextDirection.ltr,
        child: Builder(
          builder: (context) => appRouteTransition(
            context,
            const AlwaysStoppedAnimation<double>(
              AppMotion.pageSwitchMidProgress,
            ),
            const AlwaysStoppedAnimation<double>(
              AppMotion.pageSwitchMidProgress,
            ),
            const Text('二级页面'),
          ),
        ),
      ),
    );

    expect(find.byType(CupertinoPageTransition), findsOneWidget);
    expect(find.byType(FadeTransition), findsNothing);
  });

  testWidgets('appRouteTransition respects the reduced-motion setting', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        home: AppMotionScope(
          reduceMotion: true,
          child: Builder(
            builder: (context) => appRouteTransition(
              context,
              const AlwaysStoppedAnimation<double>(
                AppMotion.pageSwitchMidProgress,
              ),
              const AlwaysStoppedAnimation<double>(
                AppMotion.pageSwitchMidProgress,
              ),
              const Text('低动态效果页面'),
            ),
          ),
        ),
      ),
    );

    expect(find.byType(CupertinoPageTransition), findsNothing);
    expect(find.text('低动态效果页面'), findsOneWidget);
  });

  testWidgets('app route transition curve has stable endpoints', (
    tester,
  ) async {
    late BuildContext capturedContext;

    await tester.pumpWidget(
      MaterialApp(
        home: Builder(
          builder: (context) {
            capturedContext = context;
            return const SizedBox.shrink();
          },
        ),
      ),
    );

    final curve = AppMotion.routeTransitionCurve(capturedContext);
    expect(curve.transform(0), 0);
    expect(curve.transform(1), 1);
    expect(curve.transform(AppMotion.pageSwitchMidProgress), greaterThan(0));
    expect(curve.transform(AppMotion.pageSwitchMidProgress), lessThan(1));
  });

  testWidgets('AppPressableSurface keeps InkWell ripple without press scaling',
      (
    tester,
  ) async {
    var pressed = false;
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: AppPressableSurface(
            onPressed: () => pressed = true,
            child: const SizedBox(width: 80, height: 40),
          ),
        ),
      ),
    );

    expect(find.byType(SingleMotionBuilder), findsNothing);

    final gesture = await tester.startGesture(
      tester.getCenter(find.byType(AppPressableSurface)),
    );
    await tester.pump();

    final inkWell = tester.widget<InkWell>(
      find.descendant(
        of: find.byType(AppPressableSurface),
        matching: find.byType(InkWell),
      ),
    );
    expect(inkWell.onTap, isNotNull);
    expect(inkWell.splashFactory, isNull);

    await gesture.up();
    await tester.pumpAndSettle();
    expect(pressed, isTrue);
  });

  testWidgets('AppPressableSurface ignores stale pointer up after disposal', (
    tester,
  ) async {
    var visible = true;

    await tester.pumpWidget(
      MaterialApp(
        home: StatefulBuilder(
          builder: (context, setState) {
            return Scaffold(
              body: visible
                  ? AppPressableSurface(
                      onPressed: () {},
                      child: const SizedBox(width: 80, height: 40),
                    )
                  : const SizedBox.shrink(),
              floatingActionButton: FloatingActionButton(
                onPressed: () => setState(() => visible = false),
              ),
            );
          },
        ),
      ),
    );

    final gesture = await tester.startGesture(
      tester.getCenter(find.byType(AppPressableSurface)),
    );
    await tester.pump();

    await tester.tap(find.byType(FloatingActionButton));
    await tester.pump();
    await gesture.up();
    await tester.pump();

    expect(tester.takeException(), isNull);
  });

  testWidgets(
      'AppPressableSurface keeps ripple feedback when reduceMotion is enabled',
      (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: AppMotionScope(
          reduceMotion: true,
          child: Scaffold(
            body: AppPressableSurface(
              onPressed: () {},
              child: const SizedBox(width: 80, height: 40),
            ),
          ),
        ),
      ),
    );

    expect(
      find.descendant(
        of: find.byType(AppPressableSurface),
        matching: find.byType(InkWell),
      ),
      findsOneWidget,
    );
    expect(find.byType(SingleMotionBuilder), findsNothing);
  });

  testWidgets('AppPressableSurface honors system reduced motion',
      (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: MediaQuery(
          data: const MediaQueryData(disableAnimations: true),
          child: Scaffold(
            body: AppPressableSurface(
              onPressed: () {},
              child: const SizedBox(width: 80, height: 40),
            ),
          ),
        ),
      ),
    );

    expect(find.byType(SingleMotionBuilder), findsNothing);
    expect(find.byType(InkWell), findsOneWidget);
  });

  testWidgets('AppMotion keeps motion for accessible navigation only',
      (tester) async {
    late BuildContext capturedContext;

    await tester.pumpWidget(
      MaterialApp(
        home: MediaQuery(
          data: const MediaQueryData(accessibleNavigation: true),
          child: Builder(
            builder: (context) {
              capturedContext = context;
              return const SizedBox.shrink();
            },
          ),
        ),
      ),
    );

    expect(AppMotion.systemReduced(capturedContext), isFalse);
    expect(
      AppMotion.motion(capturedContext, AppMotionPreset.interactive),
      isA<CupertinoMotion>(),
    );
  });

  testWidgets('AppMotionReveal renders visible content through motor', (
    tester,
  ) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: AppMotionReveal(
            visible: true,
            child: Text('展开内容'),
          ),
        ),
      ),
    );

    expect(find.byType(SingleMotionBuilder), findsOneWidget);
    expect(find.text('展开内容'), findsOneWidget);
  });

  testWidgets('AppMotionReveal has a visible expand midpoint', (
    tester,
  ) async {
    var visible = false;

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: StatefulBuilder(
            builder: (context, setState) {
              return Column(
                children: [
                  AppButton(
                    label: '展开',
                    onPressed: () => setState(() => visible = !visible),
                  ),
                  AppMotionReveal(
                    visible: visible,
                    child: const SizedBox(
                      key: Key('reveal-content'),
                      height: 80,
                    ),
                  ),
                ],
              );
            },
          ),
        ),
      ),
    );

    expect(find.byKey(const Key('reveal-content')), findsNothing);

    await tester.tap(find.text('展开'));
    await tester.pump();
    await tester.pump(AppMotion.fast);

    final align = tester.widget<Align>(
      find.byWidgetPredicate(
        (widget) => widget is Align && widget.heightFactor != null,
      ),
    );
    final opacity = tester.widget<Opacity>(
      find.descendant(
        of: find.byType(AppMotionReveal),
        matching: find.byType(Opacity),
      ),
    );

    expect(align.heightFactor, greaterThan(AppMotion.hiddenProgress));
    expect(align.heightFactor, lessThan(AppMotion.visibleProgress));
    expect(opacity.opacity, greaterThan(AppMotion.hiddenProgress));
    expect(opacity.opacity, lessThan(AppMotion.visibleProgress));
    expect(opacity.opacity, lessThan(align.heightFactor!));
  });

  testWidgets(
      'AppMotionReveal keeps subtle motion when user reduceMotion is on',
      (tester) async {
    var visible = false;

    await tester.pumpWidget(
      MaterialApp(
        home: AppMotionScope(
          reduceMotion: true,
          child: Scaffold(
            body: StatefulBuilder(
              builder: (context, setState) {
                return Column(
                  children: [
                    AppButton(
                      label: '展开',
                      onPressed: () => setState(() => visible = !visible),
                    ),
                    AppMotionReveal(
                      visible: visible,
                      child: const SizedBox(height: 80),
                    ),
                  ],
                );
              },
            ),
          ),
        ),
      ),
    );

    await tester.tap(find.text('展开'));
    await tester.pump();

    expect(
      find.descendant(
        of: find.byType(AppMotionReveal),
        matching: find.byType(SingleMotionBuilder),
      ),
      findsOneWidget,
    );
  });

  testWidgets(
      'AppMotionOpacity uses direct opacity when reduceMotion is enabled',
      (tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: AppMotionScope(
          reduceMotion: true,
          child: Scaffold(
            body: AppMotionOpacity(
              visible: false,
              child: Text('同步中'),
            ),
          ),
        ),
      ),
    );

    expect(find.byType(SingleMotionBuilder), findsNothing);
    final opacity = tester.widget<Opacity>(find.byType(Opacity));
    expect(opacity.opacity, AppMotion.hiddenProgress);
  });

  testWidgets('AppButton renders loading and leading content correctly', (
    tester,
  ) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: Column(
            children: [
              AppButton(
                label: '保存',
                leading: Icon(Icons.save_outlined),
                onPressed: null,
              ),
              AppButton(
                label: '提交',
                loading: true,
              ),
            ],
          ),
        ),
      ),
    );

    expect(find.text('保存'), findsOneWidget);
    expect(find.byIcon(Icons.save_outlined), findsOneWidget);
    expect(find.text('提交'), findsOneWidget);
    expect(find.byType(CircularProgressIndicator), findsOneWidget);
  });

  testWidgets('AppButton responds to taps without press scaling',
      (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: AppButton(
            label: '保存',
            onPressed: () {},
          ),
        ),
      ),
    );

    final gesture = await tester.startGesture(
      tester.getCenter(find.byType(AppButton)),
    );
    await tester.pump();

    expect(find.byType(SingleMotionBuilder), findsNothing);

    final inkWell = tester.widget<InkWell>(
      find.descendant(
        of: find.byType(AppButton),
        matching: find.byType(InkWell),
      ),
    );
    expect(inkWell.onTap, isNotNull);
    expect(inkWell.splashFactory, isNull);
    await gesture.up();
    await tester.pumpAndSettle();
  });

  testWidgets('AppButton uses size-aware smooth rectangle radii', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: Column(
            children: [
              AppButton(
                label: '小按钮',
                size: AppActionSize.sm,
                onPressed: () {},
              ),
              AppButton(
                label: '中按钮',
                size: AppActionSize.md,
                onPressed: () {},
              ),
              AppButton(
                label: '大按钮',
                size: AppActionSize.lg,
                onPressed: () {},
              ),
            ],
          ),
        ),
      ),
    );

    SmoothRectangleBorder shapeFor(String label) {
      return tester
          .widgetList<Material>(
            find.ancestor(
                of: find.text(label), matching: find.byType(Material)),
          )
          .map((material) => material.shape)
          .whereType<SmoothRectangleBorder>()
          .single;
    }

    expect(shapeFor('小按钮').borderRadius.topLeft.x, AppRadius.dialogAction);
    expect(shapeFor('中按钮').borderRadius.topLeft.x, AppRadius.sm);
    expect(shapeFor('大按钮').borderRadius.topLeft.x, AppRadius.button);
  });

  testWidgets('AppIconButton keeps tooltip, semantics and minimum tap target', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: AppIconButton(
            icon: Icons.search,
            tooltip: '搜索',
            semanticLabel: '搜索按钮',
            onPressed: () {},
          ),
        ),
      ),
    );

    expect(find.byTooltip('搜索'), findsOneWidget);
    expect(find.bySemanticsLabel('搜索按钮'), findsOneWidget);
    expect(
      tester.getSize(find.byType(AppIconButton)),
      const Size(48, 48),
    );
  });

  testWidgets('AppIconButton can render a custom icon widget', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: AppIconButton(
            icon: Icons.add,
            iconWidget: const Text('+', textAlign: TextAlign.center),
            tooltip: '新增',
            semanticLabel: '新增按钮',
            onPressed: () {},
          ),
        ),
      ),
    );

    expect(find.text('+'), findsOneWidget);
    expect(find.byTooltip('新增'), findsOneWidget);
    expect(find.bySemanticsLabel('新增按钮'), findsOneWidget);
  });

  testWidgets('circle icon actions render with lightweight default shadows',
      (tester) async {
    Future<bool> circleIconHasShadowFor(AppActionVariant variant) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: Column(
              children: [
                AppButton(
                  label: '操作',
                  variant: variant,
                  onPressed: () {},
                ),
                AppIconButton(
                  icon: Icons.search,
                  tooltip: '搜索',
                  variant: variant,
                  onPressed: () {},
                ),
                AppSegmentedControl<int>(
                  items: const [
                    AppSegmentedControlItem(value: 0, label: '待办'),
                    AppSegmentedControlItem(value: 1, label: '共享'),
                  ],
                  value: 0,
                  onChanged: (_) {},
                ),
              ],
            ),
          ),
        ),
      );

      final iconButton = find.byType(AppIconButton);
      return find
          .descendant(of: iconButton, matching: find.byType(DecoratedBox))
          .evaluate()
          .map((element) => element.widget)
          .whereType<DecoratedBox>()
          .any((box) {
        final decoration = box.decoration;
        return decoration is ShapeDecoration &&
            decoration.shadows != null &&
            decoration.shadows!.isNotEmpty;
      });
    }

    expect(await circleIconHasShadowFor(AppActionVariant.primary), isTrue);
    expect(await circleIconHasShadowFor(AppActionVariant.secondary), isTrue);
    expect(await circleIconHasShadowFor(AppActionVariant.tertiary), isTrue);
    expect(await circleIconHasShadowFor(AppActionVariant.danger), isTrue);
    expect(await circleIconHasShadowFor(AppActionVariant.neutral), isTrue);
  });

  testWidgets('AppIconButton retains its action shadow without scaling',
      (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: AppIconButton(
            icon: Icons.search,
            tooltip: '搜索',
            onPressed: () {},
          ),
        ),
      ),
    );

    final shadow = find
        .descendant(
          of: find.byType(AppIconButton),
          matching: find.byType(DecoratedBox),
        )
        .evaluate()
        .map((element) => element.widget)
        .whereType<DecoratedBox>()
        .where((box) {
      final decoration = box.decoration;
      return decoration is ShapeDecoration &&
          decoration.shadows != null &&
          decoration.shadows!.isNotEmpty;
    });
    expect(shadow, isNotEmpty);
  });

  testWidgets('AppIconButton responds to taps without press scaling',
      (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: AppIconButton(
            icon: Icons.search,
            tooltip: '搜索',
            onPressed: () {},
          ),
        ),
      ),
    );

    final gesture = await tester.startGesture(
      tester.getCenter(find.byType(AppIconButton)),
    );
    await tester.pump();

    expect(find.byType(SingleMotionBuilder), findsNothing);

    final inkWell = tester.widget<InkWell>(
      find.descendant(
        of: find.byType(AppIconButton),
        matching: find.byType(InkWell),
      ),
    );
    expect(inkWell.onTap, isNotNull);
    expect(inkWell.splashFactory, isNull);
    await gesture.up();
    await tester.pumpAndSettle();
  });

  testWidgets('AppHeaderRoundIconAction enforces standard header style', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: AppHeaderRoundIconAction(
            icon: Icons.search,
            tooltip: '搜索',
            onPressed: () {},
          ),
        ),
      ),
    );

    final button = tester.widget<AppIconButton>(find.byType(AppIconButton));
    expect(button.variant, AppActionVariant.secondary);
    expect(button.shape, AppIconButtonShape.circle);
    expect(button.size, AppActionSize.md);
    expect(button.buttonSize, AppActionTokens.iconBtnSizeMd);
    expect(button.iconSize, AppActionTokens.iconBtnIconSizeMd);
  });

  testWidgets('AppDangerRoundIconAction enforces danger style', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: AppDangerRoundIconAction(
            icon: Icons.logout,
            tooltip: '退出',
            onPressed: () {},
          ),
        ),
      ),
    );

    final button = tester.widget<AppIconButton>(find.byType(AppIconButton));
    expect(button.variant, AppActionVariant.danger);
    expect(button.shape, AppIconButtonShape.circle);
    expect(button.size, AppActionSize.md);
  });

  testWidgets(
      'AppHeaderRoundMenuAction uses standard header trigger and opens menu',
      (tester) async {
    String? selected;

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: AppHeaderRoundMenuAction<String>(
            icon: Icons.add,
            tooltip: '空间操作',
            items: const [
              AppHeaderRoundMenuActionItem(
                value: 'join',
                label: '加入空间',
                icon: Icons.group_outlined,
              ),
              AppHeaderRoundMenuActionItem(
                value: 'create',
                label: '创建空间',
                icon: Icons.add_box_outlined,
              ),
            ],
            onSelected: (value) => selected = value,
          ),
        ),
      ),
    );

    final button = tester.widget<AppIconButton>(find.byType(AppIconButton));
    expect(button.variant, AppActionVariant.secondary);
    expect(button.shape, AppIconButtonShape.circle);
    expect(button.size, AppActionSize.md);
    expect(find.byType(PopupMenuButton<String>), findsNothing);
    expect(find.byType(PopupMenuButton<String>), findsNothing);

    await tester.tap(find.byTooltip('空间操作'));
    await tester.pump();

    await tester.pumpAndSettle();

    expect(find.text('加入空间'), findsOneWidget);
    expect(find.text('创建空间'), findsOneWidget);
    expect(find.byType(PopupMenuButton<String>), findsNothing);

    await tester.tap(find.text('加入空间'));
    await tester.pumpAndSettle();

    expect(selected, 'join');
  });

  testWidgets('AppHeaderRoundMenuAction animates out before dismissing',
      (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: AppHeaderRoundMenuAction<String>(
            icon: Icons.add,
            tooltip: '空间操作',
            items: const [
              AppHeaderRoundMenuActionItem(value: 'join', label: '加入空间'),
            ],
            onSelected: (_) {},
          ),
        ),
      ),
    );

    await tester.tap(find.byTooltip('空间操作'));
    await tester.pumpAndSettle();
    expect(find.text('加入空间'), findsOneWidget);

    await tester.tapAt(const Offset(1, 1));
    await tester.pump();

    expect(find.text('加入空间'), findsOneWidget);

    await tester.pumpAndSettle();
    expect(find.text('加入空间'), findsNothing);
  });

  testWidgets('AppHeaderRoundMenuAction can open above its trigger',
      (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: Center(
            child: AppHeaderRoundMenuAction<String>(
              icon: Icons.add,
              tooltip: '附件操作',
              placement: AppHeaderRoundMenuPlacement.above,
              items: const [
                AppHeaderRoundMenuActionItem(value: 'photo', label: '拍照'),
                AppHeaderRoundMenuActionItem(value: 'gallery', label: '相册'),
              ],
              onSelected: (_) {},
            ),
          ),
        ),
      ),
    );

    final triggerRect = tester.getRect(find.byTooltip('附件操作'));
    await tester.tap(find.byTooltip('附件操作'));
    await tester.pumpAndSettle();

    // The panel grows upward out of the trigger, so it reaches above it.
    expect(tester.getRect(find.text('拍照')).top, lessThan(triggerRect.top));
  });

  testWidgets('tap menu morphs open, reports the choice once it has closed',
      (tester) async {
    final selected = <String>[];
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: Align(
            alignment: Alignment.topRight,
            child: AppHeaderRoundMenuAction<String>(
              icon: Icons.add,
              tooltip: '更多',
              items: const [
                AppHeaderRoundMenuActionItem(value: 'a', label: '选项甲'),
                AppHeaderRoundMenuActionItem(value: 'b', label: '选项乙'),
              ],
              onSelected: selected.add,
            ),
          ),
        ),
      ),
    );

    await tester.tap(find.byTooltip('更多'));
    await tester.pump(const Duration(milliseconds: 30));
    // Mid-morph the panel is still smaller than its final size.
    final early = tester.getSize(find.byType(DecoratedBox).last);
    await tester.pumpAndSettle();
    expect(find.text('选项乙'), findsOneWidget);
    expect(early.height, lessThan(tester.getRect(find.text('选项乙')).bottom));

    await tester.tap(find.text('选项乙'));
    await tester.pump();
    expect(selected, isEmpty);
    await tester.pumpAndSettle();
    expect(selected, ['b']);
    expect(find.text('选项乙'), findsNothing);
  });

  testWidgets('tapping outside closes the tap menu without choosing',
      (tester) async {
    final selected = <String>[];
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: Align(
            alignment: Alignment.topRight,
            child: AppHeaderRoundMenuAction<String>(
              icon: Icons.add,
              tooltip: '更多',
              items: const [
                AppHeaderRoundMenuActionItem(value: 'a', label: '选项甲'),
              ],
              onSelected: selected.add,
            ),
          ),
        ),
      ),
    );

    await tester.tap(find.byTooltip('更多'));
    await tester.pumpAndSettle();
    await tester.tapAt(const Offset(20, 400));
    await tester.pumpAndSettle();

    expect(find.text('选项甲'), findsNothing);
    expect(selected, isEmpty);
  });

  testWidgets('AppGlassAppBar only renders title chrome', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: ThemeData(platform: TargetPlatform.iOS),
        home: Scaffold(
          appBar: const AppGlassAppBar(title: '设置'),
        ),
      ),
    );

    expect(find.text('设置'), findsOneWidget);
    final appBar = tester.widget<AppBar>(find.byType(AppBar));
    expect(appBar.centerTitle, isTrue);
    expect(appBar.backgroundColor, Colors.transparent);
    expect(find.byType(AppBar), findsOneWidget);
    expect(find.byType(BackdropFilter), findsNothing);
    expect(find.byType(AppEdgeFadeOverlay), findsNothing);
    expect(tester.getSize(find.byType(AppBar)).height, kToolbarHeight);

    final appBarRect = tester.getRect(find.byType(AppBar));
    final titleRect = tester.getRect(find.text('设置'));
    expect(
      (titleRect.center.dx - appBarRect.center.dx).abs(),
      lessThan(AppSpacing.micro),
    );
  });

  testWidgets('AppPageScaffold keeps header actions below the top bar', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        home: AppPageScaffold(
          title: '编辑任务',
          leading: AppHeaderRoundIconAction(
            icon: Icons.arrow_back_ios_new,
            tooltip: '返回',
            onPressed: () {},
          ),
          actions: [
            AppHeaderRoundIconAction(
              icon: Icons.save_outlined,
              tooltip: '保存',
              onPressed: () {},
            ),
          ],
          body: const SizedBox.shrink(),
        ),
      ),
    );

    expect(find.byType(AppGlassAppBar), findsOneWidget);
    expect(find.text('编辑任务'), findsOneWidget);
    expect(
      find.descendant(of: find.byType(AppBar), matching: find.byTooltip('保存')),
      findsNothing,
    );
    expect(find.byTooltip('返回'), findsOneWidget);
    expect(find.byTooltip('保存'), findsOneWidget);
    expect(find.byKey(AppTopFadeMask.scaffoldKey), findsOneWidget);
    final fadeOverlay = tester.widget<AppSoftEdgeBlur>(
      find.descendant(
        of: find.byKey(AppTopFadeMask.scaffoldKey),
        matching: find.byType(AppSoftEdgeBlur),
      ),
    );
    expect(fadeOverlay.direction, AppEdgeFadeDirection.top);
    expect(find.byType(ShaderMask), findsNothing);
    expect(find.byType(BackdropFilter), findsNothing);
  });

  testWidgets('AppHeaderActionSlot fixes leading and actions positions', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: AppHeaderActionSlot(
            leading: AppHeaderRoundIconAction(
              icon: Icons.close,
              tooltip: '关闭',
              onPressed: () {},
            ),
            actions: [
              AppHeaderRoundIconAction(
                icon: Icons.delete_outline,
                tooltip: '删除',
                onPressed: () {},
              ),
              AppHeaderRoundIconAction(
                icon: Icons.save_outlined,
                tooltip: '保存',
                onPressed: () {},
              ),
            ],
          ),
        ),
      ),
    );

    final closeRect = tester.getRect(find.byTooltip('关闭'));
    final deleteRect = tester.getRect(find.byTooltip('删除'));
    final saveRect = tester.getRect(find.byTooltip('保存'));

    final slotRect = tester.getRect(find.byType(AppHeaderActionSlot));

    expect(closeRect.left, slotRect.left);
    expect(deleteRect.left, greaterThan(closeRect.right));
    expect(saveRect.right, slotRect.right);
    expect(saveRect.left - deleteRect.right, AppSpacing.sm);
  });

  testWidgets('CaptureRoundIconAction only uses token sizes', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: Column(
            children: [
              CaptureRoundIconAction(
                key: const Key('capture-round-standard'),
                icon: Icons.mic,
                tooltip: '标准',
                onPressed: () {},
              ),
              CaptureRoundIconAction(
                key: const Key('capture-round-quick'),
                icon: Icons.camera_alt,
                tooltip: '快速',
                size: CaptureRoundIconActionSize.quick,
                onPressed: () {},
              ),
            ],
          ),
        ),
      ),
    );

    expect(
      tester.getSize(find.byKey(const Key('capture-round-standard'))),
      const Size(AppActionTokens.iconBtnSizeMd, AppActionTokens.iconBtnSizeMd),
    );
    expect(
      tester.getSize(find.byKey(const Key('capture-round-quick'))),
      const Size(
        CaptureTokens.quickRoundActionSize,
        CaptureTokens.quickRoundActionSize,
      ),
    );
  });

  testWidgets('AppEmptyState icon uses AppIconBadge token sizes',
      (tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: AppEmptyState(
            icon: Icons.inbox_outlined,
            message: '当前没有任务',
          ),
        ),
      ),
    );

    final badge = tester.widget<AppIconBadge>(find.byType(AppIconBadge));
    expect(badge.shape, AppIconBadgeShape.circle);
    expect(badge.size, AppIconTokens.badgeSizeLg);
    expect(badge.iconSize, AppIconTokens.iconSizeLg);
  });

  testWidgets('AppEmptyState quiet variant uses muted grey icon styling',
      (tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: AppEmptyState(
            icon: Icons.inbox_outlined,
            message: '当前没有任务',
            variant: AppEmptyStateVariant.quiet,
          ),
        ),
      ),
    );

    final badge = tester.widget<AppIconBadge>(find.byType(AppIconBadge));
    expect(badge.backgroundColor, AppColors.surfaceMuted);
    expect(badge.iconColor, AppColors.textTertiary);
    expect(find.byKey(AppEmptyState.quietShellKey), findsOneWidget);
    expect(find.byKey(AppEmptyState.standardShellKey), findsNothing);
    final content = tester.widget<Column>(
      find.descendant(
        of: find.byType(AppEmptyState),
        matching: find.byType(Column),
      ),
    );
    expect(content.children.first, isA<AppIconBadge>());
  });

  testWidgets('AppActionRow uses whole row tap target', (tester) async {
    var tapCount = 0;

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: AppActionRow(
            leading: const Icon(Icons.settings_outlined),
            title: '提醒设置',
            subtitle: '管理每日提醒',
            trailing: const Icon(Icons.chevron_right),
            onTap: () => tapCount += 1,
          ),
        ),
      ),
    );

    final rect = tester.getRect(find.byType(AppActionRow));
    await tester.tapAt(Offset(rect.left + 8, rect.center.dy));
    await tester.pump();
    await tester.tapAt(Offset(rect.right - 8, rect.center.dy));
    await tester.pump();

    expect(tapCount, 2);
  });

  testWidgets('AppActionRow supports fixed settings row height',
      (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: Column(
            children: [
              AppActionRow(
                leading: const Icon(Icons.settings_outlined),
                title: '应用主题',
                trailingValue: '跟随系统',
                trailing: const Icon(Icons.chevron_right),
                fixedHeight: AppActionTokens.settingsRowHeight,
                onTap: () {},
              ),
              AppActionRow(
                leading: const Icon(Icons.notifications_outlined),
                title: '每日摘要',
                trailing: const Switch(value: true, onChanged: null),
                fixedHeight: AppActionTokens.settingsRowHeight,
              ),
            ],
          ),
        ),
      ),
    );

    final rows = find.byType(AppActionRow);

    expect(
        tester.getSize(rows.first).height, AppActionTokens.settingsRowHeight);
    expect(tester.getSize(rows.last).height, AppActionTokens.settingsRowHeight);
    expect(find.text('跟随系统'), findsOneWidget);
  });

  testWidgets('AppChip reflects selected state and handles taps',
      (tester) async {
    var selected = false;

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: StatefulBuilder(
            builder: (context, setState) {
              return AppChip(
                label: '课程',
                selected: selected,
                onTap: () => setState(() => selected = !selected),
              );
            },
          ),
        ),
      ),
    );

    expect(find.text('课程'), findsOneWidget);
    await tester.tap(find.byType(AppChip));
    await tester.pump();
    expect(selected, isTrue);
  });

  testWidgets('AppSegmentedControl switches selection with motor pill motion', (
    tester,
  ) async {
    var selected = 0;

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: StatefulBuilder(
            builder: (context, setState) {
              return AppSegmentedControl<int>(
                items: const [
                  AppSegmentedControlItem(value: 0, label: '待办任务'),
                  AppSegmentedControlItem(value: 1, label: '共享任务'),
                ],
                value: selected,
                onChanged: (value) => setState(() => selected = value),
              );
            },
          ),
        ),
      ),
    );

    expect(find.text('待办任务'), findsOneWidget);
    expect(find.text('共享任务'), findsOneWidget);
    expect(
      find.byKey(AppSegmentedControl.selectedIndicatorMotionKey),
      findsOneWidget,
    );
    final indicator = tester.widget<DecoratedBox>(
      find.descendant(
        of: find.byKey(AppSegmentedControl.selectedIndicatorMotionKey),
        matching: find.byType(DecoratedBox),
      ),
    );
    final indicatorDecoration = indicator.decoration as ShapeDecoration;
    expect(indicatorDecoration.color, AppColors.primaryLight);

    await tester.tap(find.text('共享任务'));
    await tester.pump();

    expect(selected, 1);
    final indicatorMotion = tester.widget<SingleMotionBuilder>(
      find.byKey(AppSegmentedControl.selectedIndicatorMotionKey),
    );
    expect(indicatorMotion.motion, isA<CupertinoMotion>());
    final indicatorMotionCurve = indicatorMotion.motion as CupertinoMotion;
    expect(indicatorMotionCurve.bounce, 0);
    expect(
      indicatorMotionCurve.duration,
      AppMotion.segmentedControlIndicator,
    );

    await tester.pump(AppMotion.fast);
    final movingPill = tester.widget<FractionalTranslation>(
      find.descendant(
        of: find.byKey(AppSegmentedControl.selectedIndicatorMotionKey),
        matching: find.byType(FractionalTranslation),
      ),
    );
    expect(movingPill.translation.dx, greaterThan(0));
    expect(movingPill.translation.dx, lessThan(1.2));
  });
}

Iterable<File> _dartFilesUnder(String path) {
  return Directory(path)
      .listSync(recursive: true)
      .whereType<File>()
      .where((file) => file.path.endsWith('.dart'));
}

String _normalizedPath(String path) {
  return path.replaceAll(r'\', '/');
}
