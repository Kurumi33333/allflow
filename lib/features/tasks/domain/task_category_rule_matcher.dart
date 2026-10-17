import 'package:allflow/features/tasks/domain/task_category.dart';
import 'package:allflow/features/tasks/domain/task_category_presets.dart';
import 'package:allflow/models/task.dart';

class TaskCategoryRuleMatcher {
  const TaskCategoryRuleMatcher();

  static const _minimumScore = 3;
  static const _minimumLead = 2;

  TaskCategory? matchTask(Task task) {
    return matchText(
      title: task.title,
      note: task.note,
      sourceText: task.sourceText,
    );
  }

  TaskCategory? matchText({
    required String title,
    String? note,
    String? sourceText,
  }) {
    final text = normalize('$title ${note ?? ''} ${sourceText ?? ''}');
    if (text.isEmpty) return null;

    final direct = _directCategory(text);
    if (direct != null) return direct;

    final scores = <String, int>{};
    for (final rule in _rules) {
      if (rule.pattern.hasMatch(text)) {
        scores.update(
          rule.categoryKey,
          (score) => score + rule.weight,
          ifAbsent: () => rule.weight,
        );
      }
    }
    if (scores.isEmpty) return null;

    final ranked = scores.entries.toList(growable: false)
      ..sort((a, b) => b.value.compareTo(a.value));
    final best = ranked.first;
    final secondScore = ranked.length > 1 ? ranked[1].value : 0;
    if (best.value < _minimumScore) return null;
    if (best.value - secondScore < _minimumLead) return null;
    return TaskCategoryPresets.byKey(best.key);
  }

  TaskCategory? _directCategory(String text) {
    final direct = RegExp(r'(分类|类别|category)[:：]?(学习|工作|生活|健康|购物|出行|财务|其他)')
        .firstMatch(text);
    return TaskCategoryPresets.byName(direct?.group(2));
  }

  static String normalize(String input) {
    return input.replaceAll(RegExp(r'\s+'), '').trim().toLowerCase();
  }
}

class _CategoryRule {
  const _CategoryRule(this.categoryKey, this.pattern, {this.weight = 2});

  final String categoryKey;
  final RegExp pattern;
  final int weight;
}

final _rules = <_CategoryRule>[
  _CategoryRule('study', RegExp(r'作业|复习|预习|考试|测验|上课|课程|课堂'), weight: 4),
  _CategoryRule('study', RegExp(r'论文|实验报告|读书|背单词|刷题|题库|高数|英语|学习'), weight: 3),
  _CategoryRule('study', RegExp(r'听课|网课|讲座|课件|笔记|错题|四六级|考研|托福|雅思'), weight: 3),
  _CategoryRule('study', RegExp(r'homework|exam|quiz|class|study'), weight: 3),
  _CategoryRule('work', RegExp(r'客户|周会|例会|会议|开会|项目|需求|评审|汇报'), weight: 4),
  _CategoryRule('work', RegExp(r'日报|周报|面试|简历|绩效|排期|上线|交付|工单|交稿'), weight: 3),
  _CategoryRule('work', RegExp(r'合同|方案|迭代|发布|代码|bug|接口|prd|okr|kpi'),
      weight: 3),
  _CategoryRule('work', RegExp(r'meeting|project|client|report|interview|work'),
      weight: 3),
  _CategoryRule('life', RegExp(r'做饭|洗衣|打扫|收拾|家务|物业|水电|房租'), weight: 4),
  _CategoryRule('life', RegExp(r'打游戏|玩游戏|游戏|娱乐|休闲|追剧|看电影|看番'), weight: 4),
  _CategoryRule('life', RegExp(r'生日|聚餐|约饭|朋友|家人|搬家|维修|取件'), weight: 3),
  _CategoryRule('life', RegExp(r'遛弯|散步|宠物|做家务|洗碗|倒垃圾|理发|洗澡'), weight: 3),
  _CategoryRule('life', RegExp(r'clean|cook|family|birthday|rent'), weight: 3),
  _CategoryRule('health', RegExp(r'跑步|健身|运动|训练|体检|医院|看病'), weight: 4),
  _CategoryRule('health', RegExp(r'吃药|复诊|牙医|挂号|睡觉|喝水|休息|冥想'), weight: 3),
  _CategoryRule('health', RegExp(r'疫苗|康复|拉伸|瑜伽|散步|体重|血压|血糖|早睡'), weight: 3),
  _CategoryRule('health', RegExp(r'run|gym|workout|medicine|doctor|hospital'),
      weight: 3),
  _CategoryRule('shopping', RegExp(r'购物|下单|快递|取快递|收货|退货|买|采购'), weight: 4),
  _CategoryRule('shopping', RegExp(r'超市|外卖|优惠券|补货|购物车'), weight: 3),
  _CategoryRule('shopping', RegExp(r'买菜|买药|买票|团购|拼单|加购|比价'), weight: 3),
  _CategoryRule('shopping', RegExp(r'buy|order|delivery|shopping'), weight: 3),
  _CategoryRule('travel', RegExp(r'出行|旅行|行程|航班|机票|火车票|高铁票'), weight: 4),
  _CategoryRule('travel', RegExp(r'打车|地铁|公交|酒店|签证|护照|出差|机场|车站'), weight: 3),
  _CategoryRule('travel', RegExp(r'登机|值机|检票|订票|民宿|景点|路线|导航|租车'), weight: 3),
  _CategoryRule('travel', RegExp(r'flight|train|hotel|travel|trip|taxi'),
      weight: 3),
  _CategoryRule('finance', RegExp(r'还款|账单|发票|报销|转账|缴费|续费'), weight: 4),
  _CategoryRule('finance', RegExp(r'银行|信用卡|预算|工资|理财|保险|付款|收款|税'), weight: 3),
  _CategoryRule('finance', RegExp(r'房贷|车贷|借款|记账|对账|退款|医保|公积金|手续费'), weight: 3),
  _CategoryRule('finance', RegExp(r'bill|invoice|budget|bank|pay|salary|tax'),
      weight: 3),
];
