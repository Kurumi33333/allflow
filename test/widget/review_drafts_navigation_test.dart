// ignore_for_file: avoid_public_notifier_properties

import 'package:allflow/features/capture/presentation/providers/capture_drafts_provider.dart';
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
