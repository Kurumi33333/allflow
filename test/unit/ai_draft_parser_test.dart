import 'package:allflow/services/ai/ai_draft_parser.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('AiDraftParser', () {
    test('parses offset due_at into local wall-clock time', () {
      final result = AiDraftParser.parseResponse({
        'tasks': [
          {
            'title': '习思考试',
            'due_at': '2026-06-22T18:30:00+08:00',
            'course_name': '习思',
            'is_important': false,
            'note': '18:30-20:30，2-401',
            'confidence': {
              'title': 0.95,
              'due_at': 0.95,
              'course_name': 0.95,
            },
          },
        ],
        'invalid_tasks': [],
        'source_summary': '',
      });

      final dueAt = result.tasks.single.dueAt;
      expect(dueAt, isNotNull);
      expect(dueAt!.year, 2026);
      expect(dueAt.month, 6);
      expect(dueAt.day, 22);
      expect(dueAt.hour, 18);
      expect(dueAt.minute, 30);
    });
  });
}
