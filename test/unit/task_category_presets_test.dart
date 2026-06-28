import 'package:allflow/features/tasks/domain/task_category_presets.dart';
import 'package:allflow/models/task.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('TaskCategoryPresets', () {
    test('exposes fixed single-category presets in display order', () {
      expect(
        TaskCategoryPresets.all.map((category) => category.name),
        ['学习', '工作', '生活', '健康', '购物', '出行', '财务', '其他'],
      );
      expect(TaskCategoryPresets.fallback.name, '其他');
    });

    test('uses deterministic per-user course ids for preset categories', () {
      final study = TaskCategoryPresets.byKey('study')!;

      expect(study.courseIdForUser('user-1'), study.courseIdForUser('user-1'));
      expect(
        study.courseIdForUser('user-1'),
        isNot(study.courseIdForUser('user-2')),
      );
      expect(
        study.courseIdForUser('user-1'),
        matches(RegExp(
          r'^[0-9a-f]{8}-[0-9a-f]{4}-5[0-9a-f]{3}-[89ab][0-9a-f]{3}-[0-9a-f]{12}$',
        )),
      );
    });

    test('resolves category key first and falls back on low confidence', () {
      expect(
        TaskCategoryPresets.resolveAiCategory(
          categoryKey: 'work',
          categoryName: '学习',
          legacyCourseName: 'Java',
          confidence: 0.9,
        ).name,
        '工作',
      );
      expect(
        TaskCategoryPresets.resolveAiCategory(
          categoryKey: 'work',
          categoryName: null,
          legacyCourseName: null,
          confidence: 0.1,
        ).name,
        '其他',
      );
    });

    test('legacy unknown course names resolve to fallback category', () {
      expect(
        TaskCategoryPresets.resolveAiCategory(
          categoryKey: null,
          categoryName: null,
          legacyCourseName: '单片机',
          confidence: null,
        ).name,
        '其他',
      );
    });
  });

  group('filterTasksByCategory', () {
    test('filters by preset category and keeps uncategorized tasks under other',
        () {
      final tasks = [
        Task(
          id: 'study',
          userId: 'user-1',
          title: '复习',
          courseName: '学习',
          dueAt: DateTime(2026, 6, 17),
        ),
        Task(
          id: 'legacy',
          userId: 'user-1',
          title: '旧课程',
          courseName: '单片机',
          dueAt: DateTime(2026, 6, 17),
        ),
        Task(
          id: 'empty',
          userId: 'user-1',
          title: '未分类',
          dueAt: DateTime(2026, 6, 17),
        ),
      ];

      expect(
        filterTasksByCategory(tasks, 'study').map((task) => task.id),
        ['study'],
      );
      expect(
        filterTasksByCategory(tasks, 'other').map((task) => task.id),
        ['legacy', 'empty'],
      );
      expect(filterTasksByCategory(tasks, null), tasks);
    });
  });
}
