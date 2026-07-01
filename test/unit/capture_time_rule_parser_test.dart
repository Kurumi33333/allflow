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

    test('parses this week weekday with exact evening time', () {
      final now = DateTime(2026, 6, 11, 10, 0); // Thursday
      final result = parser.parse('本周五晚上10点交高数作业', now: now);

      expect(result.dueAt, DateTime(2026, 6, 12, 22, 0));
      expect(result.cleanedText, '交高数作业');
      expect(result.canDirectCreate, isTrue);
      expect(result.confidence, CaptureParseConfidence.high);
    });

    test('parses bare weekday with exact evening time', () {
      final now = DateTime(2026, 6, 11, 10, 0); // Thursday
      final result = parser.parse('周日晚上7点班会', now: now);

      expect(result.dueAt, DateTime(2026, 6, 14, 19, 0));
      expect(result.cleanedText, '班会');
      expect(result.canDirectCreate, isTrue);
    });

    test('parses weekday aliases and chinese month-day dates', () {
      final now = DateTime(2026, 6, 11, 10, 0); // Thursday
      final nextMonday = parser.parse('下星期一上午9点汇报', now: now);
      final thisSunday = parser.parse('这个礼拜天晚上8点聚餐', now: now);
      final cnMonthDay = parser.parse('六月二十号下午3点考试', now: now);

      expect(nextMonday.dueAt, DateTime(2026, 6, 15, 9));
      expect(nextMonday.cleanedText, '汇报');
      expect(thisSunday.dueAt, DateTime(2026, 6, 14, 20));
      expect(thisSunday.cleanedText, '聚餐');
      expect(cnMonthDay.dueAt, DateTime(2026, 6, 20, 15));
      expect(cnMonthDay.cleanedText, '考试');
    });

    test('parses tonight and tomorrow night without direct create', () {
      final now = DateTime(2026, 6, 11, 10, 0);
      final tonight = parser.parse('今晚交报告', now: now);
      final tomorrowNight = parser.parse('明晚开会', now: now);

      expect(tonight.dueAt, DateTime(2026, 6, 11, 23, 59));
      expect(tonight.canDirectCreate, isFalse);
      expect(tonight.confidence, CaptureParseConfidence.medium);
      expect(tomorrowNight.dueAt, DateTime(2026, 6, 12, 23, 59));
      expect(tomorrowNight.canDirectCreate, isFalse);
    });

    test('date-only defaults to 23:59 and does not direct create', () {
      final now = DateTime(2026, 6, 11, 10, 0);
      final result = parser.parse('明天交 Java 作业', now: now);

      expect(result.dueAt, DateTime(2026, 6, 12, 23, 59));
      expect(result.canDirectCreate, isFalse);
      expect(result.confidence, CaptureParseConfidence.medium);
    });

    test('weekday with daypart only does not direct create', () {
      final now = DateTime(2026, 6, 11, 10, 0); // Thursday
      final result = parser.parse('下周一上午实验验收', now: now);

      expect(result.dueAt, DateTime(2026, 6, 15, 12, 0));
      expect(result.canDirectCreate, isFalse);
      expect(result.confidence, CaptureParseConfidence.medium);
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

    test('parses relative offsets and returns exact due values', () {
      final now = DateTime(2026, 6, 11, 10, 5);
      final cases = <({String input, DateTime dueAt, String title})>[
        (
          input: '一分钟后喝水',
          dueAt: DateTime(2026, 6, 11, 10, 6),
          title: '喝水',
        ),
        (
          input: '1分钟后喝水',
          dueAt: DateTime(2026, 6, 11, 10, 6),
          title: '喝水',
        ),
        (
          input: '五分钟后站起来',
          dueAt: DateTime(2026, 6, 11, 10, 10),
          title: '站起来',
        ),
        (
          input: '十五分钟后回电话',
          dueAt: DateTime(2026, 6, 11, 10, 20),
          title: '回电话',
        ),
        (
          input: '二十五分钟后出门',
          dueAt: DateTime(2026, 6, 11, 10, 30),
          title: '出门',
        ),
        (
          input: '三十分钟后提交日报',
          dueAt: DateTime(2026, 6, 11, 10, 35),
          title: '提交日报',
        ),
        (
          input: '45分钟后同步进度',
          dueAt: DateTime(2026, 6, 11, 10, 50),
          title: '同步进度',
        ),
        (
          input: '一百二十分钟后复盘',
          dueAt: DateTime(2026, 6, 11, 12, 5),
          title: '复盘',
        ),
        (
          input: '一小时后开会',
          dueAt: DateTime(2026, 6, 11, 11, 5),
          title: '开会',
        ),
        (
          input: '一个小时后开会',
          dueAt: DateTime(2026, 6, 11, 11, 5),
          title: '开会',
        ),
        (
          input: '三小时后交稿',
          dueAt: DateTime(2026, 6, 11, 13, 5),
          title: '交稿',
        ),
        (
          input: '两小时后取快递',
          dueAt: DateTime(2026, 6, 11, 12, 5),
          title: '取快递',
        ),
        (
          input: '2个小时后验收',
          dueAt: DateTime(2026, 6, 11, 12, 5),
          title: '验收',
        ),
        (
          input: '十二小时后检查',
          dueAt: DateTime(2026, 6, 11, 22, 5),
          title: '检查',
        ),
        (
          input: '二十四小时后提醒我',
          dueAt: DateTime(2026, 6, 12, 10, 5),
          title: '我',
        ),
        (
          input: '半小时后休息',
          dueAt: DateTime(2026, 6, 11, 10, 35),
          title: '休息',
        ),
        (
          input: '半个小时后休息',
          dueAt: DateTime(2026, 6, 11, 10, 35),
          title: '休息',
        ),
        (
          input: '一个半小时后出门',
          dueAt: DateTime(2026, 6, 11, 11, 35),
          title: '出门',
        ),
        (
          input: '1个半小时后出门',
          dueAt: DateTime(2026, 6, 11, 11, 35),
          title: '出门',
        ),
        (
          input: '两小时半后睡觉',
          dueAt: DateTime(2026, 6, 11, 12, 35),
          title: '睡觉',
        ),
        (
          input: '1.5小时后发消息',
          dueAt: DateTime(2026, 6, 11, 11, 35),
          title: '发消息',
        ),
        (
          input: '2.25小时后更新状态',
          dueAt: DateTime(2026, 6, 11, 12, 20),
          title: '更新状态',
        ),
        (
          input: '一小时三十分钟后训练',
          dueAt: DateTime(2026, 6, 11, 11, 35),
          title: '训练',
        ),
        (
          input: '1小时30分钟后训练',
          dueAt: DateTime(2026, 6, 11, 11, 35),
          title: '训练',
        ),
        (
          input: '一小时零五分钟后提醒吃药',
          dueAt: DateTime(2026, 6, 11, 11, 10),
          title: '吃药',
        ),
        (
          input: '1小时05分钟后提醒吃药',
          dueAt: DateTime(2026, 6, 11, 11, 10),
          title: '吃药',
        ),
        (
          input: '一小时又十五分钟后备份',
          dueAt: DateTime(2026, 6, 11, 11, 20),
          title: '备份',
        ),
        (
          input: '一天后交报告',
          dueAt: DateTime(2026, 6, 12, 10, 5),
          title: '交报告',
        ),
        (
          input: '三天后复查',
          dueAt: DateTime(2026, 6, 14, 10, 5),
          title: '复查',
        ),
        (
          input: '一周后续费',
          dueAt: DateTime(2026, 6, 18, 10, 5),
          title: '续费',
        ),
      ];

      for (final item in cases) {
        final result = parser.parse(item.input, now: now);

        expect(result.dueAt, item.dueAt, reason: item.input);
        expect(result.cleanedText, item.title, reason: item.input);
        expect(result.canDirectCreate, isTrue, reason: item.input);
        expect(result.confidence, CaptureParseConfidence.high);
        expect(result.matchedSpans.single.type, 'relative_offset');
      }
    });

    test('relative offset handles boundary rollovers', () {
      final cases = <({DateTime now, String input, DateTime dueAt})>[
        (
          now: DateTime(2026, 6, 11, 23, 59),
          input: '一分钟后跨天',
          dueAt: DateTime(2026, 6, 12),
        ),
        (
          now: DateTime(2026, 6, 30, 23, 30),
          input: '一小时后跨月',
          dueAt: DateTime(2026, 7, 1, 0, 30),
        ),
        (
          now: DateTime(2026, 12, 31, 23, 30),
          input: '一小时后跨年',
          dueAt: DateTime(2027, 1, 1, 0, 30),
        ),
        (
          now: DateTime(2028, 2, 28, 23, 30),
          input: '一天后闰年检查',
          dueAt: DateTime(2028, 2, 29, 23, 30),
        ),
        (
          now: DateTime(2026, 1, 31, 23, 0),
          input: '一天后月底检查',
          dueAt: DateTime(2026, 2, 1, 23, 0),
        ),
        (
          now: DateTime(2026, 6, 11, 10, 5),
          input: '九十九分钟后边界',
          dueAt: DateTime(2026, 6, 11, 11, 44),
        ),
        (
          now: DateTime(2026, 6, 11, 10, 5),
          input: '一百零五分钟后边界',
          dueAt: DateTime(2026, 6, 11, 11, 50),
        ),
      ];

      for (final item in cases) {
        final result = parser.parse(item.input, now: item.now);

        expect(result.dueAt, item.dueAt, reason: item.input);
        expect(result.confidence, CaptureParseConfidence.high);
      }
    });

    test('relative offset rejects ambiguous or invalid expressions', () {
      final now = DateTime(2026, 6, 11, 10, 5);
      final cases = [
        '0分钟后喝水',
        '零分钟后喝水',
        '一会儿后喝水',
        '稍后喝水',
        '三秒后喝水',
        '小时后喝水',
      ];

      for (final input in cases) {
        final result = parser.parse(input, now: now);

        expect(result.dueAt, isNull, reason: input);
        expect(result.canDirectCreate, isFalse, reason: input);
        expect(result.confidence, CaptureParseConfidence.none, reason: input);
      }
    });

    test('relative offset disables direct create for multiple offset anchors',
        () {
      final now = DateTime(2026, 6, 11, 10, 5);
      final result = parser.parse('一分钟后喝水 三小时后开会', now: now);

      expect(result.dueAt, DateTime(2026, 6, 11, 10, 6));
      expect(result.isSingleTaskCandidate, isFalse);
      expect(result.canDirectCreate, isFalse);
      expect(result.cleanedText, '喝水 三小时后开会');
    });

    test('disables direct create when multiple time anchors share one date',
        () {
      final now = DateTime(2026, 6, 11, 10, 0);
      final result = parser.parse('明天3点开会 晚上8点聚餐', now: now);

      expect(result.dueAt, DateTime(2026, 6, 12, 3));
      expect(result.isSingleTaskCandidate, isFalse);
      expect(result.canDirectCreate, isFalse);
      expect(result.cleanedText, '开会 晚上8点聚餐');
    });

    test('relative offset takes precedence over later clock time', () {
      final now = DateTime(2026, 6, 11, 10, 5);
      final result = parser.parse('三小时后下午5点前提交', now: now);

      expect(result.dueAt, DateTime(2026, 6, 11, 13, 5));
      expect(result.cleanedText, '下午5点前提交');
      expect(result.matchedSpans.single.type, 'relative_offset');
    });

    test('handles midnight edge cases like edge function', () {
      final now = DateTime(2026, 6, 11, 10, 0);
      final tonight = parser.parse('今晚12点提交', now: now);
      final dawn = parser.parse('明天凌晨12点提交', now: now);

      expect(tonight.dueAt, DateTime(2026, 6, 11, 23, 0));
      expect(dawn.dueAt, DateTime(2026, 6, 12, 0, 0));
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

    test('does not remove useful location preposition from title', () {
      final now = DateTime(2026, 6, 11, 10, 0);
      final result = parser.parse('明天下午3点在群里发截图', now: now);

      expect(result.cleanedText, '在群里发截图');
      expect(result.canDirectCreate, isTrue);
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

    test('routes relative offset to direct create', () {
      final decision = service.evaluate(
        '三小时后提交数学作业',
        now: DateTime(2026, 5, 25, 10, 0),
      );

      expect(decision.route, CaptureSubmissionRoute.directCreate);
      expect(decision.parseResult.dueAt, DateTime(2026, 5, 25, 13, 0));
      expect(decision.resolvedTitle, '提交数学作业');
    });

    test('routes to ai review when time not found', () {
      final decision = service.evaluate(
        '整理课堂笔记',
        now: DateTime(2026, 5, 25, 10, 0),
      );

      expect(decision.route, CaptureSubmissionRoute.aiReview);
    });

    test('routes date-only local parse to ai review', () {
      final decision = service.evaluate(
        '明天交 Java 作业',
        now: DateTime(2026, 6, 11, 10, 0),
      );

      expect(decision.parseResult.dueAt, DateTime(2026, 6, 12, 23, 59));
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
