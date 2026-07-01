import 'package:allflow/features/tasks/data/task_category_classifier.dart';
import 'package:allflow/features/tasks/domain/task_category_rule_matcher.dart';
import 'package:allflow/models/task.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('TaskCategoryRuleMatcher', () {
    const matcher = TaskCategoryRuleMatcher();

    test('matches deterministic category rules from task text', () {
      final cases = <({String title, String category})>[
        (title: '三小时后提交数学作业', category: '学习'),
        (title: '明天复习高数考试', category: '学习'),
        (title: '整理错题笔记', category: '学习'),
        (title: '晚上听考研网课', category: '学习'),
        (title: '准备客户周会汇报', category: '工作'),
        (title: '整理项目评审材料', category: '工作'),
        (title: '修复接口 bug', category: '工作'),
        (title: '整理合同方案', category: '工作'),
        (title: '晚上打扫房间', category: '生活'),
        (title: '周末朋友生日聚餐', category: '生活'),
        (title: '一小时后打游戏', category: '生活'),
        (title: '今晚追剧放松', category: '生活'),
        (title: '下班后理发洗澡', category: '生活'),
        (title: '半小时后跑步训练', category: '健康'),
        (title: '明早体检挂号', category: '健康'),
        (title: '早睡并记录血压', category: '健康'),
        (title: '下单买牙膏', category: '购物'),
        (title: '取快递和退货', category: '购物'),
        (title: '超市买菜补货', category: '购物'),
        (title: '订明天高铁票', category: '出行'),
        (title: '出差前确认酒店航班', category: '出行'),
        (title: '机场值机检票', category: '出行'),
        (title: '还信用卡账单', category: '财务'),
        (title: '整理报销发票', category: '财务'),
        (title: '房贷还款和公积金', category: '财务'),
      ];

      for (final item in cases) {
        final category = matcher.matchTask(_task(item.title));

        expect(category?.name, item.category, reason: item.title);
      }
    });

    test('uses note and source text as rule input', () {
      final category = matcher.matchTask(
        _task(
          '明天处理',
          note: '客户会议材料',
          sourceText: '周会前整理项目进度',
        ),
      );

      expect(category?.name, '工作');
    });

    test('honors explicit category labels before keyword scores', () {
      final category = matcher.matchTask(
        _task('分类：健康 买跑步装备'),
      );

      expect(category?.name, '健康');
    });

    test('returns null for weak or ambiguous text so remote AI can handle it',
        () {
      final cases = [
        '整理东西',
        '明天处理一下',
        '准备资料',
        '买健身课',
      ];

      for (final input in cases) {
        expect(matcher.matchTask(_task(input)), isNull, reason: input);
      }
    });

    test('keeps work category when game text has stronger work signals', () {
      final category = matcher.matchTask(_task('游戏项目日报'));

      expect(category?.name, '工作');
    });
  });

  group('AiTaskCategoryClassifier', () {
    test('returns local rule category without calling remote AI', () async {
      var remoteCalls = 0;
      final classifier = AiTaskCategoryClassifier.withRemoteLoader(
        ({
          required title,
          note,
          sourceText,
          dueAtIso,
        }) async {
          remoteCalls++;
          return {
            'category_key': 'other',
            'category_name': '其他',
            'category_confidence': 0.9,
          };
        },
      );

      final category = await classifier.classify(_task('三小时后准备客户周会'));

      expect(category.name, '工作');
      expect(remoteCalls, 0);
    });

    test('falls back to remote AI when local rules are uncertain', () async {
      var remoteCalls = 0;
      final classifier = AiTaskCategoryClassifier.withRemoteLoader(
        ({
          required title,
          note,
          sourceText,
          dueAtIso,
        }) async {
          remoteCalls++;
          expect(title, '明天处理一下');
          expect(dueAtIso, DateTime(2026, 6, 11, 10).toIso8601String());
          return {
            'category_key': 'finance',
            'category_name': '财务',
            'category_confidence': 0.9,
          };
        },
      );

      final category = await classifier.classify(
        _task('明天处理一下', dueAt: DateTime(2026, 6, 11, 10)),
      );

      expect(category.name, '财务');
      expect(remoteCalls, 1);
    });
  });
}

Task _task(
  String title, {
  String? note,
  String? sourceText,
  DateTime? dueAt,
}) {
  return Task(
    id: 'task-id',
    userId: 'user-1',
    title: title,
    dueAt: dueAt ?? DateTime(2026, 6, 11, 10),
    note: note,
    sourceText: sourceText,
  );
}
