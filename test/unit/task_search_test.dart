import 'package:allflow/features/tasks/utils/task_search.dart';
import 'package:allflow/models/task.dart';
import 'package:allflow/shared/utils/search_text_matcher.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('searchTasks matches title, course, note and source text', () {
    final tasks = [
      Task(
        id: 'title-match',
        userId: 'user-1',
        title: '提交实验报告',
        dueAt: DateTime(2026, 6, 17),
      ),
      Task(
        id: 'course-match',
        userId: 'user-1',
        title: '复习',
        courseName: '提交训练',
        dueAt: DateTime(2026, 6, 17),
      ),
      Task(
        id: 'note-match',
        userId: 'user-1',
        title: '题库练习',
        note: '摘要里包含提交',
        dueAt: DateTime(2026, 6, 17),
      ),
      Task(
        id: 'source-match',
        userId: 'user-1',
        title: '阅读材料',
        sourceText: '原文里包含提交',
        dueAt: DateTime(2026, 6, 17),
      ),
    ];

    final result = searchTasks(tasks, '提交');

    expect(result.map((task) => task.id), [
      'title-match',
      'course-match',
      'note-match',
      'source-match',
    ]);
  });

  test('searchTasks matches ordered non-contiguous Chinese characters', () {
    final tasks = [
      Task(
        id: 'badminton',
        userId: 'user-1',
        title: '打羽毛球',
        dueAt: DateTime(2026, 6, 17),
      ),
      Task(
        id: 'wrong-order',
        userId: 'user-1',
        title: '球拍练习',
        dueAt: DateTime(2026, 6, 17),
      ),
    ];

    final result = searchTasks(tasks, '打球');

    expect(result.map((task) => task.id), ['badminton']);
  });

  test('matchSearchText returns highlight indices for fuzzy match', () {
    final match = matchSearchText('打羽毛球', '打球');

    expect(match.matches, isTrue);
    expect(match.indices, {0, 3});
  });
}
