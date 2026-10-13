import 'package:allflow/features/capture/presentation/services/capture_draft_builder.dart';
import 'package:allflow/services/ai/ai_draft_parser.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('CaptureDraftBuilder', () {
    const builder = CaptureDraftBuilder();

    test('uses local text time hint when AI dueAt is low confidence', () {
      final result = AiParseResult(
        tasks: [
          TaskDraft(
            title: '进行测试',
            dueAt: DateTime.utc(2026, 5, 28, 7, 30),
            dueAtRaw: '2026-05-28T07:30:00.000Z',
            confidence: const DraftConfidence(dueAt: 0.4),
          ),
        ],
        invalidTasks: const [],
        sourceSummary: '',
      );

      final tasks = builder.buildFromAiResult(
        result,
        originalText: '后天下午一点半进行测试',
        userId: 'user-1',
        defaultDueAt: DateTime(2026, 5, 29, 23, 59),
        now: DateTime(2026, 5, 25, 10),
      );

      expect(tasks.single.dueAt, DateTime(2026, 5, 27, 13, 30));
    });

    test('uses the calendar date when the task has no explicit date', () {
      final selectedDate = DateTime(2026, 5, 29, 23, 59);
      final result = AiParseResult(
        tasks: [
          TaskDraft(
            title: '整理资料',
            confidence: const DraftConfidence(),
          ),
        ],
        invalidTasks: const [],
        sourceSummary: '',
      );

      final tasks = builder.buildFromAiResult(
        result,
        originalText: '整理资料',
        userId: 'user-1',
        defaultDueAt: selectedDate,
        now: DateTime(2026, 5, 25, 10),
      );
      final fallbackTasks = builder.buildFromText(
        text: '整理资料',
        userId: 'user-1',
        defaultDueAt: selectedDate,
      );

      expect(tasks.single.dueAt, selectedDate);
      expect(fallbackTasks.single.dueAt, selectedDate);
    });

    test('keeps high-confidence AI exam dates over local week hints', () {
      final result = AiParseResult(
        tasks: [
          TaskDraft(
            title: '习思考试',
            dueAt: DateTime(2026, 6, 22, 18, 30),
            dueAtRaw: '2026-06-22T18:30:00+08:00',
            courseName: '习思',
            confidence: const DraftConfidence(dueAt: 0.95),
          ),
          TaskDraft(
            title: '单片机考试',
            dueAt: DateTime(2026, 6, 26, 18, 30),
            dueAtRaw: '2026-06-26T18:30:00+08:00',
            courseName: '单片机',
            confidence: const DraftConfidence(dueAt: 0.95),
          ),
          TaskDraft(
            title: 'Python考试',
            dueAt: DateTime(2026, 7, 6, 14, 30),
            dueAtRaw: '2026-07-06T14:30:00+08:00',
            courseName: 'Python',
            confidence: const DraftConfidence(dueAt: 0.95),
          ),
        ],
        invalidTasks: const [],
        sourceSummary: '',
      );

      final tasks = builder.buildFromAiResult(
        result,
        originalText: '''
📢考试预排表：
习思  6.22（第17周 周一）  18：30—20：30  2-401
单片机 6.26 （第17周 周五）18：30—20：30
python 7.6（第19周 周一）  14：30—16：30
''',
        userId: 'user-1',
        now: DateTime(2026, 6, 27, 10),
        defaultDueAt: DateTime(2026, 6, 30, 23, 59),
      );

      expect(tasks[0].dueAt, DateTime(2026, 6, 22, 18, 30));
      expect(tasks[1].dueAt, DateTime(2026, 6, 26, 18, 30));
      expect(tasks[2].dueAt, DateTime(2026, 7, 6, 14, 30));
    });

    test('applies a manually selected quick-add deadline to AI drafts', () {
      final result = AiParseResult(
        tasks: [
          TaskDraft(
            title: '交数学作业',
            dueAt: DateTime(2026, 6, 22, 18),
            dueAtRaw: '2026-06-22T18:00:00',
            confidence: const DraftConfidence(dueAt: 0.95),
          ),
        ],
        invalidTasks: const [],
        sourceSummary: '',
      );
      final selectedDueAt = DateTime(2026, 6, 24, 9, 30);

      final tasks = builder.buildFromAiResult(
        result,
        originalText: '明天下午3点交数学作业',
        userId: 'user-1',
        dueAtOverride: selectedDueAt,
        defaultDueAt: DateTime(2026, 6, 30, 23, 59),
        now: DateTime(2026, 6, 20, 10),
      );

      expect(tasks.single.dueAt, selectedDueAt);

      final fallbackTasks = builder.buildFromText(
        text: '明天下午3点交数学作业',
        userId: 'user-1',
        dueAtOverride: selectedDueAt,
        defaultDueAt: DateTime(2026, 6, 30, 23, 59),
      );

      expect(fallbackTasks.single.dueAt, selectedDueAt);
    });

    test('uses normalized task category from AI draft', () {
      final result = AiParseResult(
        tasks: [
          TaskDraft(
            title: '准备周会',
            categoryKey: 'work',
            courseName: '工作',
            confidence: const DraftConfidence(courseName: 0.9),
          ),
        ],
        invalidTasks: const [],
        sourceSummary: '',
      );

      final tasks = builder.buildFromAiResult(
        result,
        originalText: '准备周会',
        userId: 'user-1',
        now: DateTime(2026, 6, 17),
      );

      expect(tasks.single.courseName, '工作');
      expect(tasks.single.courseId, isNull);
    });

    test('uses local category rules when AI category resolves to fallback', () {
      final result = AiParseResult(
        tasks: [
          TaskDraft(
            title: '单片机考试',
            courseName: '单片机',
            confidence: const DraftConfidence(courseName: 0.9),
          ),
        ],
        invalidTasks: const [],
        sourceSummary: '',
      );

      final tasks = builder.buildFromAiResult(
        result,
        originalText: '单片机考试',
        userId: 'user-1',
        now: DateTime(2026, 6, 17),
      );

      expect(tasks.single.courseName, '学习');
    });

    test('legacy unknown course names stay other without local rule hit', () {
      final result = AiParseResult(
        tasks: [
          TaskDraft(
            title: '单片机',
            courseName: '单片机',
            confidence: const DraftConfidence(courseName: 0.9),
          ),
        ],
        invalidTasks: const [],
        sourceSummary: '',
      );

      final tasks = builder.buildFromAiResult(
        result,
        originalText: '单片机',
        userId: 'user-1',
        now: DateTime(2026, 6, 17),
      );

      expect(tasks.single.courseName, '其他');
    });

    test('splits expanded date anchors when matching local due hints', () {
      final result = AiParseResult(
        tasks: [
          TaskDraft(
            title: '交高数作业',
            dueAt: DateTime.utc(2026, 6, 1),
            dueAtRaw: '2026-06-01T00:00:00.000Z',
            confidence: const DraftConfidence(dueAt: 0.4),
          ),
          TaskDraft(
            title: '班会',
            dueAt: DateTime.utc(2026, 6, 1),
            dueAtRaw: '2026-06-01T00:00:00.000Z',
            confidence: const DraftConfidence(dueAt: 0.4),
          ),
        ],
        invalidTasks: const [],
        sourceSummary: '',
      );

      final tasks = builder.buildFromAiResult(
        result,
        originalText: '本周五晚上10点交高数作业 周日晚上7点班会',
        userId: 'user-1',
        now: DateTime(2026, 6, 11, 10),
      );

      expect(tasks[0].dueAt, DateTime(2026, 6, 12, 22));
      expect(tasks[1].dueAt, DateTime(2026, 6, 14, 19));
    });
  });
}
