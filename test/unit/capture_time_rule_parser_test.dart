import 'package:allflow/features/capture/presentation/services/capture_submission_service.dart';
import 'package:allflow/features/capture/presentation/services/capture_time_rule_parser.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('CaptureTimeRuleParser', () {
    const parser = CaptureTimeRuleParser();

    test('parses relative date plus period time and enables direct create', () {
      final now = DateTime(2026, 5, 25, 10, 0);
      final result = parser.parse('明天下午3点提交数学作业', now: now);

      expect(result.dueAt, DateTime(2026, 5, 26, 15, 0));
      expect(result.cleanedText, '提交数学作业');
      expect(result.canDirectCreate, isTrue);
      expect(result.confidence, CaptureParseConfidence.high);
    });

    test('parses full date and hh:mm', () {
      final now = DateTime(2026, 5, 25, 10, 0);
      final result = parser.parse('2026-06-02 14:30 项目汇报', now: now);

      expect(result.dueAt, DateTime(2026, 6, 2, 14, 30));
      expect(result.cleanedText, '项目汇报');
      expect(result.canDirectCreate, isTrue);
    });

    test('parses next weekday and evening time', () {
      final now = DateTime(2026, 5, 25, 10, 0); // Monday
      final result = parser.parse('下周三晚上8点项目评审', now: now);

      expect(result.dueAt, DateTime(2026, 6, 3, 20, 0));
      expect(result.canDirectCreate, isTrue);
    });

    test('parses chinese digit morning time', () {
      final now = DateTime(2026, 5, 25, 10, 0);
      final result = parser.parse('明天早上八点交作业', now: now);

      expect(result.dueAt, DateTime(2026, 5, 26, 8, 0));
      expect(result.cleanedText, '交作业');
      expect(result.canDirectCreate, isTrue);
      expect(result.confidence, CaptureParseConfidence.high);
    });

    test('time span should include period token like 上午', () {
      final now = DateTime(2026, 5, 25, 10, 0);
      final result = parser.parse('后天上午八点拉屎', now: now);

      expect(result.dueAt, DateTime(2026, 5, 27, 8, 0));
      expect(result.cleanedText, '拉屎');
      expect(
        result.matchedSpans.any(
          (span) => span.type == 'time' && span.text.contains('上午八点'),
        ),
        isTrue,
      );
    });

    test('parses chinese one-thirty with afternoon period', () {
      final now = DateTime(2026, 5, 25, 10, 0);
      final result = parser.parse('后天下午一点半进行测试', now: now);

      expect(result.dueAt, DateTime(2026, 5, 27, 13, 30));
      expect(result.cleanedText, '进行测试');
      expect(result.canDirectCreate, isTrue);
    });

    test('returns no direct create when no time expression', () {
      final now = DateTime(2026, 5, 25, 10, 0);
      final result = parser.parse('复习操作系统', now: now);

      expect(result.dueAt, isNull);
      expect(result.canDirectCreate, isFalse);
      expect(result.confidence, CaptureParseConfidence.none);
    });

    test('disables direct create for multi-task text', () {
      final now = DateTime(2026, 5, 25, 10, 0);
      final result = parser.parse('明天3点交作业，然后晚上8点开会', now: now);

      expect(result.dueAt, isNotNull);
      expect(result.isSingleTaskCandidate, isFalse);
      expect(result.canDirectCreate, isFalse);
    });

    test('disables direct create when multiple date anchors have no separator',
        () {
      final now = DateTime(2026, 5, 25, 10, 0);
      final result = parser.parse('明天上午九点交作业 后天上午六点交实验报告', now: now);

      expect(result.dueAt, isNotNull);
      expect(result.isSingleTaskCandidate, isFalse);
      expect(result.canDirectCreate, isFalse);
    });
  });

  group('CaptureSubmissionService', () {
    const service = CaptureSubmissionService();

    test('routes to direct create for single task with clear due time', () {
      final decision = service.evaluate(
        '明天下午3点提交数学作业',
        now: DateTime(2026, 5, 25, 10, 0),
      );

      expect(decision.route, CaptureSubmissionRoute.directCreate);
      expect(decision.resolvedTitle, '提交数学作业');
    });

    test('routes to ai review when time not found', () {
      final decision = service.evaluate(
        '整理课堂笔记',
        now: DateTime(2026, 5, 25, 10, 0),
      );

      expect(decision.route, CaptureSubmissionRoute.aiReview);
    });

    test('routes to ai review for joined multi-task sentence', () {
      final decision = service.evaluate(
        '明天3点交作业，然后晚上8点开会',
        now: DateTime(2026, 5, 25, 10, 0),
      );

      expect(decision.route, CaptureSubmissionRoute.aiReview);
    });

    test('routes to ai review for whitespace-joined multi-date sentence', () {
      final decision = service.evaluate(
        '明天上午九点交作业 后天上午六点交实验报告',
        now: DateTime(2026, 5, 25, 10, 0),
      );

      expect(decision.route, CaptureSubmissionRoute.aiReview);
    });
  });
}
