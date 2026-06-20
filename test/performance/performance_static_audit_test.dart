import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

void main() {
  group('performance static audit', () {
    test(
        'keeps nested GridView/ListView behind shared wrappers or explicit padding',
        () {
      final dartFiles = Directory('lib')
          .listSync(recursive: true)
          .whereType<File>()
          .where((file) => file.path.endsWith('.dart'));

      final rawScrollableFiles = <String>[];
      for (final file in dartFiles) {
        if (file.path.endsWith('app_page_scaffold.dart')) {
          continue;
        }
        final source = file.readAsStringSync();
        if (!source.contains('ListView(') && !source.contains('GridView(')) {
          continue;
        }
        if (source.contains('AppEmbeddedGridView') ||
            source.contains('padding: EdgeInsets') ||
            source.contains('padding: const EdgeInsets')) {
          continue;
        }
        rawScrollableFiles.add(file.path);
      }

      expect(rawScrollableFiles, isEmpty);
    });

    test('tracks known expensive visual primitives', () {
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
          hits.add(file.path);
        }
      }

      expect(hits, isNotEmpty);
      expect(hits.length, lessThan(20));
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
      expect(largeTitleScaffold, contains('LinearGradient'));
      expect(largeTitleScaffold, contains('DecoratedBox'));

      expect(inboxSections, contains('AppDiffTaskSliverListMotion<Task>'));
      expect(inboxSections, isNot(contains('_InboxPendingTaskList')));
      expect(inboxSections, isNot(contains('AppDiffTaskListMotion<Task>')));
      expect(stackList, contains('BoundedSingleMotionController'));
      expect(stackList, contains('RenderSliverList'));
      expect(stackList, contains('SliverChildBuilderDelegate'));
      expect(stackList, isNot(contains('Flow(')));
      expect(stackList, isNot(contains('MotionBuilder<')));
    });

    test('main runtime diagnostics logs refresh rate and frame timing', () {
      final main = File('lib/main.dart').readAsStringSync();

      expect(main, contains('addTimingsCallback'));
      expect(
          main, contains('DisplayRefreshRateService.getRefreshRateSnapshot'));
      expect(main, contains('FrameTiming'));
      expect(main, contains('[allflow.display]'));
      expect(main, contains('[allflow.frame]'));
    });

    test('keeps motion primitives inside shared motion tokens', () {
      final allowedFiles = {
        'lib${Platform.pathSeparator}core${Platform.pathSeparator}theme${Platform.pathSeparator}app_motion.dart',
        'lib${Platform.pathSeparator}core${Platform.pathSeparator}theme${Platform.pathSeparator}app_task_stack_tokens.dart',
        'lib${Platform.pathSeparator}features${Platform.pathSeparator}capture${Platform.pathSeparator}presentation${Platform.pathSeparator}widgets${Platform.pathSeparator}capture_flow.dart',
        'lib${Platform.pathSeparator}features${Platform.pathSeparator}settings${Platform.pathSeparator}presentation${Platform.pathSeparator}widgets${Platform.pathSeparator}settings_interactive_sections.dart',
        'lib${Platform.pathSeparator}shared${Platform.pathSeparator}widgets${Platform.pathSeparator}actions${Platform.pathSeparator}app_slidable_action_row.dart',
        'lib${Platform.pathSeparator}shared${Platform.pathSeparator}widgets${Platform.pathSeparator}app_motion_opacity.dart',
        'lib${Platform.pathSeparator}shared${Platform.pathSeparator}widgets${Platform.pathSeparator}app_motion_indexed_stack.dart',
        'lib${Platform.pathSeparator}shared${Platform.pathSeparator}widgets${Platform.pathSeparator}app_motion_blurred_transition.dart',
        'lib${Platform.pathSeparator}shared${Platform.pathSeparator}widgets${Platform.pathSeparator}app_motion_reveal.dart',
        'lib${Platform.pathSeparator}shared${Platform.pathSeparator}widgets${Platform.pathSeparator}app_stacked_task_list.dart',
        'lib${Platform.pathSeparator}shared${Platform.pathSeparator}widgets${Platform.pathSeparator}app_task_list_motion_item.dart',
        'lib${Platform.pathSeparator}shared${Platform.pathSeparator}widgets${Platform.pathSeparator}app_press_motion.dart',
        'lib${Platform.pathSeparator}shared${Platform.pathSeparator}navigation${Platform.pathSeparator}app_page_route.dart',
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
        final source = file.readAsStringSync();
        for (final pattern in bannedPatterns) {
          if (source.contains(pattern)) {
            hits.add('${file.path}: $pattern');
          }
        }
      }

      expect(hits, isEmpty);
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
