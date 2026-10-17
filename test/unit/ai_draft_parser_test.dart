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
      // 18:30+08:00 is 10:30Z; it must be stored as that instant in the host
      // time zone, whatever the zone is.
      expect(dueAt!.isUtc, isFalse);
      expect(dueAt.isAtSameMomentAs(DateTime.utc(2026, 6, 22, 10, 30)), isTrue);
      final expectedLocal = DateTime.utc(2026, 6, 22, 10, 30).toLocal();
      expect(dueAt.hour, expectedLocal.hour);
      expect(dueAt.minute, expectedLocal.minute);
    });

    test('prefers structured category fields over legacy course_name', () {
      final result = AiDraftParser.parseResponse({
        'tasks': [
          {
            'title': '准备周会',
            'due_at': null,
            'category_key': 'work',
            'category_name': '工作',
            'category_confidence': 0.94,
            'course_name': '软件工程',
            'is_important': false,
            'note': null,
            'confidence': {
              'title': 0.95,
              'due_at': 0.2,
              'course_name': 0.95,
            },
          },
        ],
        'invalid_tasks': [],
        'source_summary': '',
      });

      final task = result.tasks.single;
      expect(task.categoryKey, 'work');
      expect(task.courseName, '工作');
      expect(task.confidence.courseName, 0.94);
    });

    test('falls back to other when category confidence is low', () {
      final result = AiDraftParser.parseResponse({
        'tasks': [
          {
            'title': '整理东西',
            'due_at': null,
            'category_key': 'life',
            'category_name': '生活',
            'category_confidence': 0.1,
            'course_name': null,
            'is_important': false,
            'note': null,
            'confidence': {
              'title': 0.9,
              'due_at': 0,
              'course_name': 0,
            },
          },
        ],
        'invalid_tasks': [],
        'source_summary': '',
      });

      expect(result.tasks.single.categoryKey, 'other');
      expect(result.tasks.single.courseName, '其他');
    });
  });
}
