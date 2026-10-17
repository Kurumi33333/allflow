// ignore_for_file: avoid_public_notifier_properties

import 'package:allflow/core/providers/shared_preferences_provider.dart';
import 'package:allflow/features/capture/presentation/providers/capture_drafts_provider.dart';
import 'package:allflow/features/tasks/data/personal_category_rule_store.dart';
import 'package:allflow/features/tasks/presentation/pages/review_drafts_page.dart';
import 'package:allflow/features/tasks/presentation/providers/task_actions_provider.dart';
import 'package:allflow/l10n/app_localizations.dart';
import 'package:allflow/models/task.dart';
import 'package:allflow/shared/navigation/app_page_route.dart';
import 'package:allflow/shared/widgets/actions/app_button.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUpAll(() async {
    await initializeDateFormatting('zh_CN');
  });

  testWidgets('saving last normal draft returns to parent page',
      (tester) async {
    final draft = Task(
      id: 'draft-1',
      userId: 'local_user',
      title: '交单片机报告',
      dueAt: DateTime(2026, 6, 22, 12),
      courseName: '单片机',
    );
    final created = <Task>[];

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          captureDraftsProvider.overrideWith(
            () => _FakeCaptureDraftsNotifier([draft]),
          ),
          taskActionsProvider.overrideWith(
            () => _FakeTaskActionsNotifier(created),
          ),
        ],
        child: MaterialApp(
          locale: const Locale('zh', 'CN'),
          supportedLocales: AppLocalizations.supportedLocales,
          localizationsDelegates: const [
            AppLocalizations.delegate,
            GlobalMaterialLocalizations.delegate,
            GlobalWidgetsLocalizations.delegate,
            GlobalCupertinoLocalizations.delegate,
          ],
          home: Scaffold(
            body: Builder(
              builder: (context) => AppButton(
                label: 'open-review',
                onPressed: () => Navigator.of(context).push(
                  appSecondaryPageRoute(
                    builder: (_) => const ReviewDraftsPage(),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );

    await tester.tap(find.text('open-review'));
    await _pumpRoute(tester);

    await tester.tap(find.text('加入我的待办'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 350));

    expect(created.single.title, '交单片机报告');
    expect(find.text('open-review'), findsOneWidget);
    expect(find.byType(ReviewDraftsPage), findsNothing);
  });

  testWidgets('shows a warning when the saved draft reminder was not scheduled',
      (tester) async {
    final draft = Task(
      id: 'draft-reminder-failure',
      userId: 'local_user',
      title: '交单片机报告',
      dueAt: DateTime(2026, 6, 22, 12),
    );

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          captureDraftsProvider.overrideWith(
            () => _FakeCaptureDraftsNotifier([draft]),
          ),
          taskActionsProvider.overrideWith(
            () => _FakeTaskActionsNotifier(
              [],
              failReminderScheduling: true,
            ),
          ),
        ],
        child: MaterialApp(
          locale: const Locale('zh', 'CN'),
          supportedLocales: AppLocalizations.supportedLocales,
          localizationsDelegates: const [
            AppLocalizations.delegate,
            GlobalMaterialLocalizations.delegate,
            GlobalWidgetsLocalizations.delegate,
            GlobalCupertinoLocalizations.delegate,
          ],
          home: Scaffold(
            body: Builder(
              builder: (context) => AppButton(
                label: 'open-review',
                onPressed: () => Navigator.of(context).push(
                  appSecondaryPageRoute(
                    builder: (_) => const ReviewDraftsPage(),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );

    await tester.tap(find.text('open-review'));
    await _pumpRoute(tester);
    await tester.tap(find.text('加入我的待办'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 1000));

    expect(
      find.text('任务已保存，但系统提醒未能安排，请检查通知和精确闹钟权限。'),
      findsOneWidget,
    );
    expect(find.text('open-review'), findsOneWidget);
  });

  testWidgets('menu saves every remaining draft and returns to the parent',
      (tester) async {
    final drafts = [
      for (final n in [1, 2, 3])
        Task(
          id: 'draft-$n',
          userId: 'local_user',
          title: '任务$n',
          dueAt: DateTime(2026, 6, 22, 12),
        ),
    ];
    final created = <Task>[];

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          captureDraftsProvider.overrideWith(
            () => _FakeCaptureDraftsNotifier(drafts),
          ),
          taskActionsProvider.overrideWith(
            () => _FakeTaskActionsNotifier(created),
          ),
        ],
        child: MaterialApp(
          locale: const Locale('zh', 'CN'),
          supportedLocales: AppLocalizations.supportedLocales,
          localizationsDelegates: const [
            AppLocalizations.delegate,
            GlobalMaterialLocalizations.delegate,
            GlobalWidgetsLocalizations.delegate,
            GlobalCupertinoLocalizations.delegate,
          ],
          home: Scaffold(
            body: Builder(
              builder: (context) => AppButton(
                label: 'open-review',
                onPressed: () => Navigator.of(context).push(
                  appSecondaryPageRoute(
                    builder: (_) => const ReviewDraftsPage(),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );

    await tester.tap(find.text('open-review'));
    await _pumpRoute(tester);
    await tester.tap(find.byTooltip('更多'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('全部加入待办'));
    await tester.pumpAndSettle();

    expect(created.map((t) => t.title), ['任务1', '任务2', '任务3']);
    expect(find.byType(ReviewDraftsPage), findsNothing);
    expect(find.text('open-review'), findsOneWidget);
  });

  testWidgets('picking a different draft category records a personal rule',
      (tester) async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    final draft = Task(
      id: 'draft-1',
      userId: 'local_user',
      title: '整理房间',
      dueAt: DateTime(2026, 6, 22, 12),
      courseName: '生活',
    );

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          sharedPreferencesProvider.overrideWithValue(prefs),
          captureDraftsProvider.overrideWith(
            () => _FakeCaptureDraftsNotifier([draft]),
          ),
        ],
        child: MaterialApp(
          locale: const Locale('zh', 'CN'),
          supportedLocales: AppLocalizations.supportedLocales,
          localizationsDelegates: const [
            AppLocalizations.delegate,
            GlobalMaterialLocalizations.delegate,
            GlobalWidgetsLocalizations.delegate,
            GlobalCupertinoLocalizations.delegate,
          ],
          home: const ReviewDraftsPage(),
        ),
      ),
    );
    await _pumpRoute(tester);

    await tester.ensureVisible(find.text('分类'));
    await tester.tap(find.text('分类'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('工作').last);
    await tester.pumpAndSettle();

    expect(PersonalCategoryRuleStore(prefs).match('整理房间'), 'work');
  });
}

Future<void> _pumpRoute(WidgetTester tester) async {
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 350));
  await tester.pump(const Duration(milliseconds: 350));
}

class _FakeCaptureDraftsNotifier extends CaptureDraftsNotifier {
  _FakeCaptureDraftsNotifier(this._drafts);

  final List<Task> _drafts;

  @override
  CaptureDraftState build() => CaptureDraftState(drafts: _drafts);

  @override
  void updateDraft(int index, Task task) {
    final updated = List<Task>.from(state.drafts)..[index] = task;
    state = state.copyWith(drafts: updated);
  }

  @override
  void removeDraftById(String id) {
    state = state.copyWith(
      drafts: state.drafts.where((task) => task.id != id).toList(),
    );
  }
}

class _FakeTaskActionsNotifier extends TaskActionsNotifier {
  _FakeTaskActionsNotifier(
    this.created, {
    this.failReminderScheduling = false,
  });

  final List<Task> created;
  final bool failReminderScheduling;

  @override
  void build() {}

  @override
  Future<Task> createTask(
    Task task, {
    Iterable<int> reminderLeadMinutes = const [],
    void Function()? onReminderSchedulingFailed,
  }) async {
    created.add(task);
    if (failReminderScheduling) {
      Future<void>.delayed(
        const Duration(milliseconds: 900),
        onReminderSchedulingFailed,
      );
    }
    return task;
  }
}
