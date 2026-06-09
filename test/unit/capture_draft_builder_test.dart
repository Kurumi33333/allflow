import 'package:allflow/features/capture/presentation/services/capture_draft_builder.dart';
import 'package:allflow/services/ai/ai_draft_parser.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('CaptureDraftBuilder', () {
    const builder = CaptureDraftBuilder();

    test('prefers local text time hint over AI dueAt when source is clear', () {
      final result = AiParseResult(
        tasks: [
          TaskDraft(
            title: '进行测试',
            dueAt: DateTime.utc(2026, 5, 28, 7, 30),
            dueAtRaw: '2026-05-28T07:30:00.000Z',
            confidence: const DraftConfidence(),
          ),
        ],
        invalidTasks: const [],
        sourceSummary: '',
      );

      final tasks = builder.buildFromAiResult(
        result,
        originalText: '后天下午一点半进行测试',
        userId: 'user-1',
        now: DateTime(2026, 5, 25, 10),
      );

      expect(tasks.single.dueAt, DateTime(2026, 5, 27, 13, 30));
    });
  });
}
