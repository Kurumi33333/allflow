import 'package:allflow/features/capture/presentation/services/capture_time_rule_parser.dart';
import 'package:allflow/features/tasks/domain/task_category_rule_matcher.dart';
import 'package:allflow/models/task.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('capture rule regression samples stay covered', () {
    const timeParser = CaptureTimeRuleParser();
    const categoryMatcher = TaskCategoryRuleMatcher();
    final now = DateTime(2026, 6, 11, 10, 5);
    final samples = <({
      String input,
      DateTime? dueAt,
      String? title,
      String? category,
    })>[
      (
        input: '一分钟后喝水',
        dueAt: DateTime(2026, 6, 11, 10, 6),
        title: '喝水',
        category: '健康',
      ),
      (
        input: '一小时后开会',
        dueAt: DateTime(2026, 6, 11, 11, 5),
        title: '开会',
        category: '工作',
      ),
      (
        input: '三小时后交稿',
        dueAt: DateTime(2026, 6, 11, 13, 5),
        title: '交稿',
        category: '工作',
      ),
      (
        input: '一小时后打游戏',
        dueAt: DateTime(2026, 6, 11, 11, 5),
        title: '打游戏',
        category: '生活',
      ),
      (
        input: '半小时后跑步训练',
        dueAt: DateTime(2026, 6, 11, 10, 35),
        title: '跑步训练',
        category: '健康',
      ),
    ];

    for (final sample in samples) {
      final parsed = timeParser.parse(sample.input, now: now);
      final title = sample.title ?? sample.input;
      final category = categoryMatcher.matchTask(_task(title));

      expect(parsed.dueAt, sample.dueAt, reason: sample.input);
      expect(parsed.cleanedText, sample.title, reason: sample.input);
      expect(parsed.canDirectCreate, isTrue, reason: sample.input);
      expect(category?.name, sample.category, reason: sample.input);
    }
  });
}

Task _task(String title) {
  return Task(
    id: 'task-id',
    userId: 'user-1',
    title: title,
    dueAt: DateTime(2026, 6, 11, 10),
  );
}
