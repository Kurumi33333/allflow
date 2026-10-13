import 'package:allflow/features/capture/presentation/services/capture_time_rule_parser.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('local time rules match 200 curated Chinese capture examples', () {
    const parser = CaptureTimeRuleParser();
    final now = DateTime(2026, 10, 9, 10, 30);
    final cases = _cases
        .trim()
        .split('\n')
        .where((line) => line.trim().isNotEmpty)
        .map((line) => line.split('|'))
        .toList();
    expect(cases, hasLength(200));

    final errors = <String>[];
    final totals = <String, int>{};
    final correct = <String, int>{};
    for (final fields in cases) {
      final [category, input, dueText, title, directText] = fields;
      final expectedDue = dueText == '-' ? null : DateTime.parse(dueText);
      final expectedDirect = directText == '1';
      final result = parser.parse(input, now: now);
      totals.update(category, (value) => value + 1, ifAbsent: () => 1);
      final matches = result.dueAt == expectedDue &&
          result.cleanedText == title &&
          result.canDirectCreate == expectedDirect;
      if (matches) {
        correct.update(category, (value) => value + 1, ifAbsent: () => 1);
      } else {
        errors.add(
          '$category | $input | due=${result.dueAt} expected=$expectedDue'
          ' | title="${result.cleanedText}" expected="$title"'
          ' | direct=${result.canDirectCreate} expected=$expectedDirect',
        );
      }
    }

    for (final category in totals.keys) {
      // ignore: avoid_print
      print('$category: ${correct[category] ?? 0}/${totals[category]}');
    }
    // ignore: avoid_print
    print('TOTAL: ${200 - errors.length}/200');
    expect(errors, isEmpty, reason: errors.join('\n'));
  });
}

// Fixed reference time: Friday, 2026-10-09 10:30. Hand-curated, local-only
// examples; no LLM, network, or Supabase is involved in this benchmark.
const _cases = r'''
relative|明天交作业|2026-10-10T23:59:00|交作业|0
relative|明日补材料|2026-10-10T23:59:00|补材料|0
relative|明儿取快递|2026-10-10T23:59:00|取快递|0
relative|今天交周报|2026-10-09T23:59:00|交周报|0
relative|今日联系客户|2026-10-09T23:59:00|联系客户|0
relative|今儿收衣服|2026-10-09T23:59:00|收衣服|0
relative|后天复查|2026-10-11T23:59:00|复查|0
relative|大后天复盘|2026-10-12T23:59:00|复盘|0
relative|昨天补记工时|2026-10-08T23:59:00|补记工时|0
relative|前天交材料|2026-10-07T23:59:00|交材料|0
relative|昨晚回复邮件|2026-10-08T23:59:00|回复邮件|0
relative|明早8点出门|2026-10-10T08:00:00|出门|1
relative|明晨6点跑步|2026-10-10T06:00:00|跑步|1
relative|明晚9点聚餐|2026-10-10T21:00:00|聚餐|1
relative|今晚8点回消息|2026-10-09T20:00:00|回消息|1
relative|今天下午交账单|2026-10-09T18:00:00|交账单|0
relative|明天下午交合同|2026-10-10T18:00:00|交合同|0
relative|明天上午开会|2026-10-10T12:00:00|开会|0
relative|明天凌晨出发|2026-10-10T00:00:00|出发|0
relative|今夜10点值班|2026-10-09T22:00:00|值班|1

weekday|周一上午9点开会|2026-10-12T09:00:00|开会|1
weekday|周二下午2点复诊|2026-10-13T14:00:00|复诊|1
weekday|周三晚上8点上课|2026-10-14T20:00:00|上课|1
weekday|周四早上7点跑步|2026-10-15T07:00:00|跑步|1
weekday|上周五下午5点下班聚餐|2026-10-02T17:00:00|下班聚餐|1
weekday|周六上午10点买菜|2026-10-10T10:00:00|买菜|1
weekday|周日晚上7点家庭聚会|2026-10-11T19:00:00|家庭聚会|1
weekday|星期天上午8点爬山|2026-10-11T08:00:00|爬山|1
weekday|礼拜五中午12点吃饭|2026-10-09T12:00:00|吃饭|1
weekday|下周一上午9点汇报|2026-10-12T09:00:00|汇报|1
weekday|下周三晚上8点评审|2026-10-14T20:00:00|评审|1
weekday|下星期五下午3点培训|2026-10-16T15:00:00|培训|1
weekday|下礼拜天晚上6点聚会|2026-10-18T18:00:00|聚会|1
weekday|本周一交材料|2026-10-05T23:59:00|交材料|0
weekday|下下周一上午9点递交周报|2026-10-19T09:00:00|递交周报|1
weekday|本周日交申请|2026-10-11T23:59:00|交申请|0
weekday|这周三交报告|2026-10-07T23:59:00|交报告|0
weekday|这个星期六上午10点考试|2026-10-10T10:00:00|考试|1
weekday|周四之前交表格|2026-10-15T23:59:00|交表格|0
weekday|下周二中午见客户|2026-10-13T12:00:00|见客户|0

absolute|10月9日交日报|2026-10-09T23:59:00|交日报|0
absolute|10月10号交作业|2026-10-10T23:59:00|交作业|0
absolute|十月十一号复查|2026-10-11T23:59:00|复查|0
absolute|2026年10月12日交合同|2026-10-12T23:59:00|交合同|0
absolute|2026-10-13提交材料|2026-10-13T23:59:00|提交材料|0
absolute|2026/10/14开会|2026-10-14T23:59:00|开会|0
absolute|2026.10.15做体检|2026-10-15T23:59:00|做体检|0
absolute|2026-10-10 09:00买菜|2026-10-10T09:00:00|买菜|1
absolute|10/10 09:00买菜|2026-10-10T09:00:00|买菜|1
absolute|10-11 14:30看电影|2026-10-11T14:30:00|看电影|1
absolute|10.12 08:15送孩子|2026-10-12T08:15:00|送孩子|1
absolute|11月1号续费|2026-11-01T23:59:00|续费|0
absolute|下个月5号交房租|2026-11-05T23:59:00|交房租|0
absolute|下月15日复查|2026-11-15T23:59:00|复查|0
absolute|2月29日提醒体检|2028-02-29T23:59:00|体检|0
absolute|12月31号跨年总结|2026-12-31T23:59:00|跨年总结|0
absolute|明年1月1日元旦活动|2027-01-01T23:59:00|元旦活动|0
absolute|后年2月28日交材料|2028-02-28T23:59:00|交材料|0
absolute|10月31日前提交报销|2026-10-31T23:59:00|提交报销|0
absolute|2026-10-09T12:30参加会议|2026-10-09T12:30:00|参加会议|1

daypart|上午9点开会|2026-10-10T09:00:00|开会|0
daypart|早上8点出发|2026-10-10T08:00:00|出发|0
daypart|清晨6点跑步|2026-10-10T06:00:00|跑步|0
daypart|凌晨1点喂药|2026-10-10T01:00:00|喂药|0
daypart|中午12点吃饭|2026-10-09T12:00:00|吃饭|0
daypart|下午3点交材料|2026-10-09T15:00:00|交材料|0
daypart|晚上8点看电影|2026-10-09T20:00:00|看电影|0
daypart|傍晚6点散步|2026-10-09T18:00:00|散步|0
daypart|晚间9点看新闻|2026-10-09T21:00:00|看新闻|0
daypart|午夜12点值班|2026-10-10T00:00:00|值班|0
daypart|今晚12点睡觉|2026-10-10T00:00:00|睡觉|1
daypart|今夜12点回家|2026-10-10T00:00:00|回家|1
daypart|后天上午9点考试|2026-10-11T09:00:00|考试|1
daypart|明天下午一点半复诊|2026-10-10T13:30:00|复诊|1
daypart|今晚交日报|2026-10-09T23:59:00|交日报|0

offset|1分钟后喝水|2026-10-09T10:31:00|喝水|1
offset|五分钟之后站起来|2026-10-09T10:35:00|站起来|1
offset|十五分钟以后回电话|2026-10-09T10:45:00|回电话|1
offset|30分钟后提交日报|2026-10-09T11:00:00|提交日报|1
offset|半小时后休息|2026-10-09T11:00:00|休息|1
offset|半个小时之后休息|2026-10-09T11:00:00|休息|1
offset|45分钟后同步进度|2026-10-09T11:15:00|同步进度|1
offset|90分钟后复盘|2026-10-09T12:00:00|复盘|1
offset|一小时后开会|2026-10-09T11:30:00|开会|1
offset|2小时后取快递|2026-10-09T12:30:00|取快递|1
offset|两个小时以后验收|2026-10-09T12:30:00|验收|1
offset|三小时之后交稿|2026-10-09T13:30:00|交稿|1
offset|12小时后检查|2026-10-09T22:30:00|检查|1
offset|24小时后提交代码|2026-10-10T10:30:00|提交代码|1
offset|一天后交报告|2026-10-10T10:30:00|交报告|1
offset|三天后复查|2026-10-12T10:30:00|复查|1
offset|一周后续费|2026-10-16T10:30:00|续费|1
offset|两周后交材料|2026-10-23T10:30:00|交材料|1
offset|1.5小时后发消息|2026-10-09T12:00:00|发消息|1
offset|2.25小时后更新状态|2026-10-09T12:45:00|更新状态|1
offset|1小时30分钟后训练|2026-10-09T12:00:00|训练|1
offset|一小时三十分钟后复习|2026-10-09T12:00:00|复习|1
offset|一小时零五分钟后提醒吃药|2026-10-09T11:35:00|吃药|1
offset|一小时又十五分钟后备份|2026-10-09T11:45:00|备份|1
offset|一个半小时后出门|2026-10-09T12:00:00|出门|1
offset|1个半小时后取件|2026-10-09T12:00:00|取件|1
offset|两小时半后睡觉|2026-10-09T13:00:00|睡觉|1
offset|2小时半以后发邮件|2026-10-09T13:00:00|发邮件|1
offset|过五分钟叫我|2026-10-09T10:35:00|叫我|1
offset|再过两小时复查|2026-10-09T12:30:00|复查|1

standalone|三点交报告|2026-10-09T15:00:00|交报告|0
standalone|一点去取药|2026-10-09T13:00:00|去取药|0
standalone|九点开始晨会|2026-10-09T21:00:00|开始晨会|0
standalone|十点交接班|2026-10-09T22:00:00|交接班|0
standalone|十一点到办公室|2026-10-09T11:00:00|到办公室|0
standalone|十二点吃午饭|2026-10-09T12:00:00|吃午饭|0
standalone|20点下班|2026-10-09T20:00:00|下班|0
standalone|23点睡觉|2026-10-09T23:00:00|睡觉|0
standalone|09:15开会|2026-10-10T09:15:00|开会|0
standalone|14:30交材料|2026-10-09T14:30:00|交材料|0
standalone|0:05发消息|2026-10-10T00:05:00|发消息|0
standalone|12:00吃饭|2026-10-09T12:00:00|吃饭|0
standalone|三点半复诊|2026-10-09T15:30:00|复诊|0
standalone|三点四十五交材料|2026-10-09T15:45:00|交材料|0
standalone|3点15分开会|2026-10-09T15:15:00|开会|0
standalone|下午3点之前交稿|2026-10-09T15:00:00|交稿|0
standalone|明天下午5点前提交|2026-10-10T17:00:00|提交|1
standalone|晚上11点交班|2026-10-09T23:00:00|交班|0
standalone|凌晨3点巡房|2026-10-10T03:00:00|巡房|0
standalone|晚上8点半看电影|2026-10-09T20:30:00|看电影|0

nontime|买一点面包|-|买一点面包|0
nontime|我有两点建议|-|我有两点建议|0
nontime|第3点需要补充|-|第3点需要补充|0
nontime|三点水这个偏旁|-|三点水这个偏旁|0
nontime|账户增加20点积分|-|账户增加20点积分|0
nontime|第二点需要补充|-|第二点需要补充|0
nontime|几点钟了|-|几点钟了|0
nontime|今天买一点水果|2026-10-09T23:59:00|买一点水果|0
nontime|有三点意见需要统一|-|有三点意见需要统一|0
nontime|这件事有两点需要确认|-|这件事有两点需要确认|0
nontime|我提了三点要求|-|我提了三点要求|0
nontime|请列出五点内容|-|请列出五点内容|0
nontime|今天加一点盐|2026-10-09T23:59:00|加一点盐|0
nontime|给我来两点建议|-|给我来两点建议|0
nontime|买三点水笔|-|买三点水笔|0
nontime|版本号3.14已发布|-|版本号3.14已发布|0
nontime|涨了三点五个百分点|-|涨了三点五个百分点|0
nontime|气温下降两点|-|气温下降两点|0
nontime|第一点先说明背景|-|第一点先说明背景|0
nontime|编号3号文件归档|-|编号3号文件归档|0

invalid|26点开会|-|26点开会|0
invalid|明天26点交报告|-|明天26点交报告|0
invalid|3:90交材料|-|3:90交材料|0
invalid|24:00提交文件|-|24:00提交文件|0
invalid|25:00开会|-|25:00开会|0
invalid|23:60复查|-|23:60复查|0
invalid|3点90分提交|-|3点90分提交|0
invalid|下午0点交接|-|下午0点交接|0
invalid|上午13点出发|-|上午13点出发|0
invalid|下午25点开会|-|下午25点开会|0
invalid|晚上0点睡觉|-|晚上0点睡觉|0
invalid|凌晨13点巡逻|-|凌晨13点巡逻|0
invalid|明天晚上24点回家|-|明天晚上24点回家|0
invalid|2026-02-30 10:00无效日期|-|2026-02-30 10:00无效日期|0
invalid|2026-13-01交材料|-|2026-13-01交材料|0
invalid|2026年2月30日提交|-|2026年2月30日提交|0
invalid|13月1号交表|-|13月1号交表|0
invalid|10月32号交材料|-|10月32号交材料|0
invalid|10/32买票|-|10/32买票|0
invalid|下午12点70分开会|-|下午12点70分开会|0

colloquial|明天三点开会|2026-10-10T15:00:00|开会|1
colloquial|明天3点开会|2026-10-10T15:00:00|开会|1
colloquial|今天三点开会|2026-10-09T15:00:00|开会|1
colloquial|明天下午三点开会|2026-10-10T15:00:00|开会|1
colloquial|明天晚上八点开会|2026-10-10T20:00:00|开会|1
colloquial|后天早上八点出发|2026-10-11T08:00:00|出发|1
colloquial|明天3点半复诊|2026-10-10T15:30:00|复诊|1
colloquial|三点四十五去接人|2026-10-09T15:45:00|去接人|0
colloquial|今晚八点半看电影|2026-10-09T20:30:00|看电影|1
colloquial|明晚九点半到家|2026-10-10T21:30:00|到家|1
colloquial|今天中午12点吃饭|2026-10-09T12:00:00|吃饭|1
colloquial|明天凌晨一点喂药|2026-10-10T01:00:00|喂药|1
colloquial|明早七点半跑步|2026-10-10T07:30:00|跑步|1
colloquial|明天下午一点半复诊|2026-10-10T13:30:00|复诊|1
colloquial|10号下午3点交报告|2026-10-10T15:00:00|交报告|1
colloquial|十月十号下午三点交合同|2026-10-10T15:00:00|交合同|1
colloquial|周日早上8点爬山|2026-10-11T08:00:00|爬山|1
colloquial|本周日晚上7点聚餐|2026-10-11T19:00:00|聚餐|1
colloquial|下周一3点汇报|2026-10-12T15:00:00|汇报|1
colloquial|两个小时后提醒我开会|2026-10-09T12:30:00|我开会|1
colloquial|十分钟以后回电话|2026-10-09T10:40:00|回电话|1
colloquial|一个月后复查|2026-11-09T10:30:00|复查|1
colloquial|三天内交初稿|-|三天内交初稿|0
colloquial|今晚早点睡觉|2026-10-09T23:59:00|早点睡觉|0
colloquial|明天一早出发|2026-10-10T12:00:00|出发|0

boundary|月底前交报销|2026-10-31T23:59:00|交报销|0
boundary|下月底前交报告|2026-11-30T23:59:00|交报告|0
boundary|今年年底完成总结|2026-12-31T23:59:00|完成总结|0
boundary|明年年底续约|2027-12-31T23:59:00|续约|0
boundary|一天后交日报|2026-10-10T10:30:00|交日报|1
boundary|一小时后跨天|2026-10-09T11:30:00|跨天|1
boundary|本周末交日报|2026-10-11T23:59:00|交日报|0
boundary|下周一之前交材料|2026-10-12T23:59:00|交材料|0
boundary|2026年12月31日23:59跨年|2026-12-31T23:59:00|跨年|1
boundary|10月31日23:59之前备份|2026-10-31T23:59:00|备份|1
''';
