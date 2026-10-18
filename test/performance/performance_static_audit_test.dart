import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

void main() {
  group('performance static audit', () {
    test('keeps raw scroll views restricted to approved scroll owners', () {
      final dartFiles = Directory('lib')
          .listSync(recursive: true)
          .whereType<File>()
          .where((file) => file.path.endsWith('.dart'));
      final allowedFiles = {
        'lib/shared/widgets/app_embedded_grid_view.dart',
        'lib/shared/widgets/app_page_scaffold.dart',
      };
      final hits = <String>[];
      final rawScrollablePattern =
          RegExp(r'\b(?:ListView|GridView)(?:\.[A-Za-z]+)?\s*\(');
      for (final file in dartFiles) {
        final path = _normalizedPath(file);
        if (allowedFiles.contains(path)) {
          continue;
        }
        final source = file.readAsStringSync();
        if (rawScrollablePattern.hasMatch(source)) {
          hits.add(path);
        }
      }

      expect(hits, isEmpty);
    });

    test('embedded grid wrapper opts out of nested scroll defaults', () {
      final source = File(
        'lib/shared/widgets/app_embedded_grid_view.dart',
      ).readAsStringSync();

      expect(source, contains('GridView.builder('));
      expect(source, contains('primary: false'));
      expect(source, contains('shrinkWrap: true'));
      expect(source, contains('physics: const NeverScrollableScrollPhysics()'));
      expect(source, contains('padding: EdgeInsets.zero'));
    });

    test('keeps expensive raster primitives in approved shared files', () {
      final allowedFiles = {
        'lib/core/theme/app_shadows.dart',
        'lib/shared/widgets/actions/app_action_style.dart',
        'lib/shared/widgets/actions/app_capture_fab.dart',
        'lib/shared/widgets/actions/app_icon_button.dart',
        'lib/shared/widgets/actions/app_morph_menu.dart',
        'lib/shared/widgets/actions/app_pressable_surface.dart',
        'lib/shared/widgets/app_card.dart',
        'lib/shared/widgets/app_motion_blurred_transition.dart',
        'lib/shared/widgets/app_task_card.dart',
      };
      final dartFiles = Directory('lib')
          .listSync(recursive: true)
          .whereType<File>()
          .where((file) => file.path.endsWith('.dart'));
      final hits = <String>[];
      for (final file in dartFiles) {
        final source = file.readAsStringSync();
        if (source.contains('BackdropFilter') ||
            source.contains('ImageFilter.blur') ||
            source.contains('BoxShadow')) {
          hits.add(_normalizedPath(file));
        }
      }

      expect(hits.toSet(), allowedFiles);
    });

    test('keeps Opacity usage inside shared motion and feedback wrappers', () {
      final allowedFiles = {
        'lib/features/tasks/presentation/widgets/edit_task_recurrence_picker.dart',
        'lib/shared/widgets/actions/_app_slidable_action_row_internals.dart',
        'lib/shared/widgets/app_dialog.dart',
        'lib/shared/widgets/app_feedback_snack_bar.dart',
        'lib/shared/widgets/app_motion_blurred_transition.dart',
        'lib/shared/widgets/app_motion_opacity.dart',
        'lib/shared/widgets/app_motion_reveal.dart',
        'lib/shared/widgets/app_motion_scale_fade_out.dart',
        'lib/shared/widgets/app_motion_text_pulse.dart',
        'lib/shared/widgets/app_task_list_motion_item.dart',
      };
      final dartFiles = Directory('lib')
          .listSync(recursive: true)
          .whereType<File>()
          .where((file) => file.path.endsWith('.dart'));
      final hits = <String>[];
      for (final file in dartFiles) {
        final source = file.readAsStringSync();
        if (RegExp(r'\bOpacity\s*\(').hasMatch(source)) {
          hits.add(_normalizedPath(file));
        }
      }

      expect(hits.toSet(), allowedFiles);
    });

    test('large title and inbox hot paths avoid full-page effects', () {
      final largeTitleScaffold = File(
        'lib/shared/widgets/app_large_title_page_scaffold.dart',
      ).readAsStringSync();
      final inboxSections = File(
        'lib/features/home/presentation/widgets/inbox_page_sections.dart',
      ).readAsStringSync();
      final stackList = File(
        'lib/shared/widgets/app_stacked_task_list.dart',
      ).readAsStringSync();

      expect(largeTitleScaffold, isNot(contains('ShaderMask')));
      expect(largeTitleScaffold, isNot(contains('BackdropFilter')));
      expect(largeTitleScaffold, isNot(contains('ImageFiltered')));
      expect(largeTitleScaffold, contains('AppSoftEdgeBlur.edges'));
      expect(largeTitleScaffold, contains('bottomEdgeBlurExtent'));
      expect(largeTitleScaffold, isNot(contains('AppEdgeFadeGradient')));

      expect(inboxSections, contains('AppDiffTaskSliverListMotion<Task>'));
      expect(inboxSections, isNot(contains('_InboxPendingTaskList')));
      expect(inboxSections, isNot(contains('AppDiffTaskListMotion<Task>')));
      expect(stackList, contains('BoundedSingleMotionController'));
      expect(stackList, contains('RenderSliverList'));
      expect(stackList, contains('SliverChildBuilderDelegate'));
      expect(stackList, isNot(contains('Flow(')));
      expect(stackList, isNot(contains('MotionBuilder<')));
    });

    test('main runtime diagnostics keeps per-frame logging opt-in', () {
      final main =
          File('lib/main.dart').readAsStringSync().replaceAll('\r\n', '\n');

      expect(main, contains('addTimingsCallback'));
      expect(main, contains("'ALLFLOW_LOG_FRAME_TIMINGS'"));
      expect(main, contains('!_frameTimingsEnabled'));
      expect(
          main, contains('DisplayRefreshRateService.getRefreshRateSnapshot'));
      expect(main, contains('FrameTiming'));
      expect(main, contains("AppLog.info(\n        'display'"));
      expect(main, contains("AppLog.info(\n        'frame'"));
    });

    test('keeps motion primitives inside shared motion tokens', () {
      final allowedFiles = {
        'lib${Platform.pathSeparator}core${Platform.pathSeparator}theme${Platform.pathSeparator}app_motion.dart',
        'lib${Platform.pathSeparator}core${Platform.pathSeparator}theme${Platform.pathSeparator}app_task_stack_tokens.dart',
        'lib${Platform.pathSeparator}features${Platform.pathSeparator}capture${Platform.pathSeparator}presentation${Platform.pathSeparator}widgets${Platform.pathSeparator}capture_flow.dart',
        'lib${Platform.pathSeparator}features${Platform.pathSeparator}capture${Platform.pathSeparator}presentation${Platform.pathSeparator}widgets${Platform.pathSeparator}capture_tokens.dart',
        'lib${Platform.pathSeparator}features${Platform.pathSeparator}settings${Platform.pathSeparator}presentation${Platform.pathSeparator}widgets${Platform.pathSeparator}settings_interactive_sections.dart',
        'lib${Platform.pathSeparator}shared${Platform.pathSeparator}widgets${Platform.pathSeparator}actions${Platform.pathSeparator}app_slidable_action_row.dart',
        'lib${Platform.pathSeparator}shared${Platform.pathSeparator}widgets${Platform.pathSeparator}actions${Platform.pathSeparator}_app_slidable_action_row_internals.dart',
        'lib${Platform.pathSeparator}shared${Platform.pathSeparator}widgets${Platform.pathSeparator}app_motion_opacity.dart',
        'lib${Platform.pathSeparator}shared${Platform.pathSeparator}widgets${Platform.pathSeparator}app_motion_indexed_stack.dart',
        'lib${Platform.pathSeparator}shared${Platform.pathSeparator}widgets${Platform.pathSeparator}app_motion_blurred_transition.dart',
        'lib${Platform.pathSeparator}shared${Platform.pathSeparator}widgets${Platform.pathSeparator}app_motion_reveal.dart',
        'lib${Platform.pathSeparator}shared${Platform.pathSeparator}widgets${Platform.pathSeparator}app_bottom_sheet_scaffold.dart',
        'lib${Platform.pathSeparator}shared${Platform.pathSeparator}widgets${Platform.pathSeparator}app_modal_bottom_panel.dart',
        'lib${Platform.pathSeparator}shared${Platform.pathSeparator}widgets${Platform.pathSeparator}app_stacked_task_list.dart',
        'lib${Platform.pathSeparator}shared${Platform.pathSeparator}widgets${Platform.pathSeparator}app_task_list_motion_item.dart',
        'lib${Platform.pathSeparator}shared${Platform.pathSeparator}navigation${Platform.pathSeparator}app_page_route.dart',
        'lib${Platform.pathSeparator}shared${Platform.pathSeparator}widgets${Platform.pathSeparator}app_dialog.dart',
      };
      final bannedPatterns = [
        'Animated',
        'AnimationController',
        'Curves.',
        'Duration(milliseconds',
        'MaterialSpringMotion',
        'CupertinoMotion.bouncy',
        'Motion.bouncySpring',
      ];
      final dartFiles = Directory('lib')
          .listSync(recursive: true)
          .whereType<File>()
          .where((file) => file.path.endsWith('.dart'));
      final hits = <String>[];

      for (final file in dartFiles) {
        if (allowedFiles.contains(file.path)) {
          continue;
        }
        // The data layer builds no widgets; its millisecond durations are
        // retry/debounce/timestamp values, not motion.
        final isDataLayer = _normalizedPath(file).split('/').contains('data');
        final source = file.readAsStringSync();
        for (final pattern in bannedPatterns) {
          if (isDataLayer && pattern == 'Duration(milliseconds') {
            continue;
          }
          if (source.contains(pattern)) {
            hits.add('${file.path}: $pattern');
          }
        }
      }

      expect(hits, isEmpty);
    });

    test('keeps dynamic page collections lazy', () {
      final expectedBuilders = {
        'lib/features/tasks/presentation/pages/review_drafts_page.dart',
        'lib/features/spaces/presentation/pages/shared_pool_page.dart',
        'lib/features/spaces/presentation/pages/spaces_page.dart',
        'lib/features/spaces/presentation/pages/space_detail_page.dart',
        'lib/features/spaces/presentation/pages/space_member_management_page.dart',
        'lib/features/calendar/presentation/widgets/calendar_task_list_section.dart',
      };

      for (final path in expectedBuilders) {
        final source = File(path).readAsStringSync();
        expect(source, contains('SliverList.builder'), reason: path);
      }

      final calendarList = File(
        'lib/features/calendar/presentation/widgets/calendar_task_list_section.dart',
      ).readAsStringSync();
      expect(calendarList, contains('completed.length'));
      expect(calendarList, isNot(contains('InboxCompletedGroup(')));
      expect(calendarList, isNot(contains('AppTaskListMotionItem(')));
    });

    test('disposes scoped provider families after pages leave', () {
      final calendarProviders = File(
        'lib/features/calendar/presentation/providers/calendar_tasks_provider.dart',
      ).readAsStringSync();
      final spaceProviders = File(
        'lib/features/spaces/presentation/providers/spaces_provider.dart',
      ).readAsStringSync();
      final sharedTaskProviders = File(
        'lib/features/spaces/presentation/providers/shared_tasks_provider.dart',
      ).readAsStringSync();

      expect(calendarProviders, contains('Provider.autoDispose.family'));
      expect(spaceProviders, contains('StreamProvider.autoDispose'));
      expect(spaceProviders, contains('FutureProvider.autoDispose'));
      expect(spaceProviders, contains('.family<'));
      expect(
        sharedTaskProviders,
        contains('StreamProvider.autoDispose'),
      );
      expect(
        sharedTaskProviders,
        contains('FutureProvider.autoDispose'),
      );
      expect(sharedTaskProviders, contains('.family<'));
      expect(
        sharedTaskProviders,
        contains('Provider.autoDispose'),
      );
    });

    test('inactive tab pages stop tickers after transition', () {
      final source = File(
        'lib/shared/widgets/app_motion_indexed_stack.dart',
      ).readAsStringSync();

      expect(source, contains('Offstage('));
      expect(source, contains('TickerMode('));
      expect(source, contains('enabled: widget.animate ? _rendered'));
      expect(source, isNot(contains('maintainAnimation: true')));
    });

    test('scroll hot paths avoid full-content raster effects', () {
      final topFade = File(
        'lib/shared/widgets/app_top_fade_mask.dart',
      ).readAsStringSync();
      final largeTitle = File(
        'lib/shared/widgets/app_large_title_sliver_header.dart',
      ).readAsStringSync();
      final card = File(
        'lib/shared/widgets/app_card.dart',
      ).readAsStringSync();
      final captureFab = File(
        'lib/shared/widgets/actions/app_capture_fab.dart',
      ).readAsStringSync();
      final inlineSearch = File(
        'lib/shared/widgets/app_inline_header_search.dart',
      ).readAsStringSync();
      final calendarGrid = File(
        'lib/features/calendar/presentation/widgets/calendar_month_grid.dart',
      ).readAsStringSync();
      final lottieLoader = File(
        'lib/shared/widgets/animations/app_lottie_loader.dart',
      ).readAsStringSync();
      final permissionGuide = File(
        'lib/features/onboarding/presentation/pages/permission_guide_page.dart',
      ).readAsStringSync();

      expect(topFade, isNot(contains('ShaderMask')));
      expect(topFade, contains('AppSoftEdgeBlur'));
      expect(largeTitle, isNot(contains('Opacity(')));
      expect(card, contains('AppShadows.surfaceCard(isDark)'));
      expect(captureFab, contains('AppMotion.reduceExpensiveEffects(context)'));
      expect(inlineSearch, isNot(contains('Opacity(')));
      expect(calendarGrid, contains('RepaintBoundary('));
      expect(calendarGrid, contains('OverflowBox('));
      expect(lottieLoader, contains('Timer.periodic'));
      expect(lottieLoader, contains('FrameRate.composition'));
      expect(lottieLoader, contains('AlwaysStoppedAnimation'));
      expect(permissionGuide, contains('RepaintBoundary('));
    });

    test('keyboard insets do not relayout main large-title pages', () {
      final pageScaffold = File(
        'lib/shared/widgets/app_page_scaffold.dart',
      ).readAsStringSync();
      final largeTitleScaffold = File(
        'lib/shared/widgets/app_large_title_page_scaffold.dart',
      ).readAsStringSync();
      final navigationShell = File(
        'lib/features/navigation/presentation/widgets/main_navigation_shell.dart',
      ).readAsStringSync();
      final bottomNav = File(
        'lib/shared/widgets/app_bottom_nav.dart',
      ).readAsStringSync();

      expect(pageScaffold, contains('resizeToAvoidBottomInset'));
      expect(
        largeTitleScaffold,
        contains('resizeToAvoidBottomInset: false'),
      );
      expect(
        navigationShell,
        contains('resizeToAvoidBottomInset: false'),
      );
      expect(
        navigationShell,
        contains('MediaQuery.viewPaddingOf(context).bottom'),
      );
      expect(
        bottomNav,
        contains('MediaQuery.viewPaddingOf(context).bottom'),
      );
    });

    test('main navigation reuses tab page widgets across its rebuilds', () {
      // A fresh InboxPage/CalendarPage instance on every holder setState made
      // each tab switch (and each quick-capture keystroke) rebuild ~7000
      // elements of the visited pages.
      final holder = File(
        'lib/features/navigation/presentation/pages/main_navigation_holder.dart',
      ).readAsStringSync();
      final pagesStart = holder.indexOf('pages: [');
      final pagesEnd = holder.indexOf('],', pagesStart);
      final pages = holder.substring(pagesStart, pagesEnd);

      expect(pages, contains('_inboxPage'));
      expect(pages, contains('_cachedCalendarPage'));
      expect(pages, isNot(contains('InboxPage(')));
      expect(pages, isNot(contains('CalendarPage(')));
    });

    test('keeps page navigation on shared motion routes', () {
      final dartFiles = Directory('lib')
          .listSync(recursive: true)
          .whereType<File>()
          .where((file) => file.path.endsWith('.dart'));
      final hits = <String>[];

      for (final file in dartFiles) {
        final source = file.readAsStringSync();
        if (source.contains('MaterialPageRoute') ||
            source.contains('NoTransitionPage')) {
          hits.add(file.path);
        }
      }

      expect(hits, isEmpty);
    });
  });
}

String _normalizedPath(File file) => file.path.replaceAll('\\', '/');
