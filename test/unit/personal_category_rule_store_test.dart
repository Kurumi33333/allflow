import 'package:allflow/features/tasks/data/personal_category_rule_store.dart';
import 'package:allflow/features/tasks/data/task_category_classifier.dart';
import 'package:allflow/models/task.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  late SharedPreferences prefs;
  late PersonalCategoryRuleStore store;
  var tick = 0;

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    prefs = await SharedPreferences.getInstance();
    tick = 0;
    store = PersonalCategoryRuleStore(
      prefs,
      now: () => DateTime(2026, 1, 1).add(Duration(minutes: tick++)),
    );
  });

  group('PersonalCategoryRuleStore', () {
    test('normalizes case, whitespace and trailing punctuation', () async {
      await store.record('  Pay  Rent！！ ', 'finance');
      expect(store.match('pay rent'), 'finance');
      expect(store.match('PAYRENT.'), 'finance');
    });

    test('skips patterns shorter than two characters', () async {
      await store.record('a', 'work');
      await store.record('买!', 'shopping');
      expect(prefs.getString(PersonalCategoryRuleStore.storageKey), isNull);
      expect(store.match('a'), isNull);
    });

    test('same pattern overwrites the category', () async {
      await store.record('整理房间', 'life');
      await store.record('整理 房间', 'work');
      expect(store.match('整理房间'), 'work');
    });

    test('exact match wins, otherwise the longest contained pattern', () async {
      await store.record('开会', 'work');
      await store.record('家长会', 'life');
      await store.record('家长会开会', 'study');
      expect(store.match('家长会开会'), 'study');
      expect(store.match('明天去开会'), 'work');
      expect(store.match('参加家长会吧'), 'life');
      expect(store.match('随便'), isNull);
    });

    test('evicts the oldest entry beyond the cap', () async {
      for (var i = 0; i < PersonalCategoryRuleStore.maxEntries + 1; i++) {
        await store.record('任务$i', 'work');
      }
      expect(store.match('任务0'), isNull);
      expect(store.match('任务1'), 'work');
      expect(store.match('任务200'), 'work');
    });

    test('remove deletes only the matching rule and clear drops all',
        () async {
      await store.record('跑步计划', 'health');
      await store.record('买菜清单', 'shopping');
      await store.remove('跑步计划');
      expect(store.match('跑步计划'), isNull);
      expect(store.match('买菜清单'), 'shopping');
      await store.clear();
      expect(store.match('买菜清单'), isNull);
    });
  });

  group('AiTaskCategoryClassifier precedence', () {
    Task task(String title) => Task(
          id: 't',
          userId: 'u',
          title: title,
          dueAt: DateTime(2026, 6, 11, 10),
        );

    test('personal rule beats built-in rules and skips the AI call', () async {
      await store.record('写周报', 'life');
      var remoteCalls = 0;
      final classifier = AiTaskCategoryClassifier.withRemoteLoader(
        ({required title, note, sourceText, dueAtIso}) async {
          remoteCalls++;
          return {'category_key': 'finance', 'category_confidence': 0.9};
        },
        personalRules: store,
      );

      expect((await classifier.classify(task('写周报'))).key, 'life');
      expect(remoteCalls, 0);
    });

    test('built-in rules beat AI and AI is the last resort', () async {
      await store.record('别的事情', 'life');
      var remoteCalls = 0;
      final classifier = AiTaskCategoryClassifier.withRemoteLoader(
        ({required title, note, sourceText, dueAtIso}) async {
          remoteCalls++;
          return {'category_key': 'finance', 'category_confidence': 0.9};
        },
        personalRules: store,
      );

      expect((await classifier.classify(task('写周报'))).key, 'work');
      expect(remoteCalls, 0);
      expect((await classifier.classify(task('明天处理一下'))).key, 'finance');
      expect(remoteCalls, 1);
    });
  });
}
