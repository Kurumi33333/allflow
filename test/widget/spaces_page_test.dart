import 'package:allflow/core/l10n/context_l10n.dart';
import 'package:allflow/core/providers/database_provider.dart';
import 'package:allflow/core/providers/shared_preferences_provider.dart';
import 'package:allflow/data/local/app_database.dart';
import 'package:allflow/features/spaces/presentation/pages/spaces_page.dart';
import 'package:allflow/features/spaces/presentation/providers/shared_tasks_provider.dart';
import 'package:allflow/features/spaces/presentation/providers/spaces_provider.dart';
import 'package:allflow/features/spaces/presentation/widgets/spaces_dialogs.dart';
import 'package:allflow/l10n/app_localizations.dart';
import 'package:allflow/models/shared_task.dart';
import 'package:allflow/models/space.dart';
import 'package:allflow/core/theme/app_icons.dart';
import 'package:allflow/shared/widgets/app_card.dart';
import 'package:allflow/shared/widgets/actions/app_button.dart';
import 'package:allflow/shared/widgets/actions/app_icon_button.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _FakeAppDatabase extends AppDatabase {
  @override
  Future<void> close() async {}
}

class _FakeSpacesNotifier extends SpacesNotifier {
  _FakeSpacesNotifier(this._spaces);

  final List<Space> _spaces;

  @override
  Future<List<Space>> build() async => _spaces;
}

class _FakeSharedTasksNotifier extends SharedTasksNotifier {
  _FakeSharedTasksNotifier(this._tasks);

  final List<SharedTask> _tasks;

  @override
  Future<List<SharedTask>> build() async => _tasks;
}

late SharedPreferences _prefs;

void main() {
  setUpAll(() async {
    SharedPreferences.setMockInitialValues({});
    _prefs = await SharedPreferences.getInstance();
  });

  group('SpacesPage', () {
    testWidgets(
        'shows one join primary action and hides shared pool when empty',
        (tester) async {
      await tester.pumpWidget(
        _buildTestApp(
          overrides: [
            spacesProvider.overrideWith(
              () => _FakeSpacesNotifier(const <Space>[]),
            ),
            sharedTasksProvider.overrideWith(
              () => _FakeSharedTasksNotifier(const <SharedTask>[]),
            ),
          ],
        ),
      );
      await tester.pump();

      expect(find.text('加入空间'), findsOneWidget);
      expect(find.text('创建空间'), findsOneWidget);
      expect(find.text('我的空间'), findsOneWidget);
      expect(find.text('共享池'), findsNothing);
      expect(find.text('还没有加入任何空间'), findsOneWidget);
      expect(find.text('暂时没有共享任务'), findsNothing);
      expect(find.text('加入邀请码'), findsNothing);
      expect(find.text('加入新空间'), findsNothing);
    });

    testWidgets(
        'shows spaces list and shared pool empty state without view all',
        (tester) async {
      await tester.pumpWidget(
        _buildTestApp(
          overrides: [
            spacesProvider.overrideWith(
              () => _FakeSpacesNotifier([
                Space(id: 'space-1', name: '高数班', type: 'class'),
              ]),
            ),
            sharedTasksProvider.overrideWith(
              () => _FakeSharedTasksNotifier(const <SharedTask>[]),
            ),
          ],
        ),
      );
      await tester.pump();

      expect(find.text('高数班'), findsOneWidget);
      expect(find.text('1 个空间 · 当前没有共享任务'), findsOneWidget);
      expect(find.text('与同学协作同步任务与截止日期'), findsNothing);
      expect(find.text('共享池'), findsOneWidget);
      expect(find.text('查看全部'), findsNothing);
      expect(find.text('当前没有共享任务'), findsOneWidget);
      expect(find.text('加入空间'), findsOneWidget);
      expect(find.byTooltip('创建空间'), findsOneWidget);
      expect(find.byIcon(AppIcons.plus), findsOneWidget);
    });

    testWidgets('shared pool empty state stays compact', (tester) async {
      await tester.pumpWidget(
        _buildTestApp(
          overrides: [
            spacesProvider.overrideWith(
              () => _FakeSpacesNotifier([
                Space(id: 'space-1', name: '高数班', type: 'class'),
              ]),
            ),
            sharedTasksProvider.overrideWith(
              () => _FakeSharedTasksNotifier(const <SharedTask>[]),
            ),
          ],
        ),
      );
      await tester.pump();

      final emptyCardSize = tester.getSize(
        find.ancestor(
          of: find.text('当前没有共享任务'),
          matching: find.byType(AppCard),
        ),
      );
      expect(emptyCardSize.height, lessThan(128));
    });

    testWidgets('join space dialog lays out actions horizontally', (
      tester,
    ) async {
      await tester.pumpWidget(
        _buildDialogTestApp(
          Builder(
            builder: (context) => TextButton(
              onPressed: () => showJoinSpaceDialog(context),
              child: const Text('open'),
            ),
          ),
        ),
      );

      await tester.tap(find.text('open'));
      await tester.pumpAndSettle();

      final cancelRect = tester.getRect(find.text('取消'));
      final saveRect = tester.getRect(find.text('保存'));
      expect((cancelRect.center.dy - saveRect.center.dy).abs(), lessThan(1));
      expect(cancelRect.right, lessThan(saveRect.left));
    });

    testWidgets('shows shared pool preview and view all when tasks exist',
        (tester) async {
      await tester.pumpWidget(
        _buildTestApp(
          overrides: [
            spacesProvider.overrideWith(
              () => _FakeSpacesNotifier([
                Space(id: 'space-1', name: '高数班', type: 'class'),
              ]),
            ),
            sharedTasksProvider.overrideWith(
              () => _FakeSharedTasksNotifier([
                SharedTask(
                  id: 'shared-1',
                  title: '交实验报告',
                  spaceId: 'space-1',
                  dueAt: DateTime(2026, 5, 30, 18),
                  createdBy: 'u1',
                  postedBy: '张三',
                ),
              ]),
            ),
          ],
        ),
      );
      await tester.pump();

      expect(find.text('共享池'), findsOneWidget);
      expect(find.text('查看全部'), findsOneWidget);
      expect(find.text('交实验报告'), findsOneWidget);
      expect(find.text('当前没有共享任务'), findsNothing);
    });

    testWidgets('uses shared action components for shared task actions',
        (tester) async {
      await tester.pumpWidget(
        _buildTestApp(
          overrides: [
            spacesProvider.overrideWith(
              () => _FakeSpacesNotifier([
                Space(id: 'space-1', name: '高数班', type: 'class'),
              ]),
            ),
            sharedTasksProvider.overrideWith(
              () => _FakeSharedTasksNotifier([
                SharedTask(
                  id: 'shared-1',
                  title: '交实验报告',
                  spaceId: 'space-1',
                  dueAt: DateTime(2026, 5, 30, 18),
                  createdBy: 'u1',
                  postedBy: '张三',
                ),
              ]),
            ),
          ],
        ),
      );
      await tester.pump();

      expect(find.text('加入我的待办'), findsOneWidget);
      expect(find.byTooltip('忽略'), findsOneWidget);
      expect(find.text('忽略'), findsNothing);
      expect(find.byType(AppIconButton), findsNWidgets(2));
      expect(find.byType(AppButton), findsNWidgets(3));
    });
  });
}

Widget _buildTestApp({List<Override> overrides = const []}) {
  return ProviderScope(
    overrides: [
      sharedPreferencesProvider.overrideWithValue(_prefs),
      appDatabaseProvider.overrideWithValue(_FakeAppDatabase()),
      ...overrides,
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
      home: const SpacesPage(),
      builder: (context, child) {
        context.l10n;
        return child!;
      },
    ),
  );
}

Widget _buildDialogTestApp(Widget home) {
  return MaterialApp(
    locale: const Locale('zh', 'CN'),
    supportedLocales: AppLocalizations.supportedLocales,
    localizationsDelegates: const [
      AppLocalizations.delegate,
      GlobalMaterialLocalizations.delegate,
      GlobalWidgetsLocalizations.delegate,
      GlobalCupertinoLocalizations.delegate,
    ],
    home: Scaffold(body: home),
    builder: (context, child) {
      context.l10n;
      return child!;
    },
  );
}
