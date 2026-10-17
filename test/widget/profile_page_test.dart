import 'package:allflow/core/l10n/context_l10n.dart';
import 'package:allflow/core/theme/app_colors.dart';
import 'package:allflow/core/theme/app_icons.dart';
import 'package:allflow/features/profile/presentation/widgets/profile_menu_section.dart';
import 'package:allflow/features/profile/presentation/widgets/profile_user_card.dart';
import 'package:allflow/l10n/app_localizations.dart';
import 'package:allflow/shared/widgets/app_card.dart';
import 'package:allflow/features/profile/presentation/widgets/profile_stat_tiles.dart';
import 'package:allflow/features/spaces/presentation/providers/spaces_provider.dart';
import 'package:allflow/features/tasks/presentation/providers/today_tasks_provider.dart';
import 'package:allflow/models/space.dart';
import 'package:allflow/models/task.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('profile avatar uses theme primary colors', (tester) async {
    const primary = Color(0xFF8E3E9D);
    const primaryLight = Color(0xFFF7EBFA);

    await tester.pumpWidget(
      _buildTestApp(
        ProfileUserCard(
          displayName: 'Theo',
          email: 'theo@example.com',
        ),
        colors: AppColorsExtension.light.copyWith(
          primary: primary,
          primaryLight: primaryLight,
        ),
      ),
    );

    final avatar = tester.widget<Container>(
      find.byWidgetPredicate(
        (w) =>
            w is Container &&
            w.decoration is BoxDecoration &&
            (w.decoration as BoxDecoration).shape == BoxShape.circle,
      ),
    );

    expect((avatar.decoration as BoxDecoration).color, primary);
  });

  testWidgets('profile menu uses one flat grouped surface', (tester) async {
    await tester.pumpWidget(
      _buildTestApp(
        Column(
          children: [
            ProfileUserCard(
              displayName: 'Theo',
              email: 'theo@example.com',
            ),
            ProfileMenuSection(
              title: '其他',
              items: [
                ProfileMenuItemData(
                  AppIcons.help_outline,
                  '帮助',
                  '查看常见问题',
                  ProfileMenuAction.help,
                ),
              ],
              onAction: (_, __) {},
            ),
          ],
        ),
      ),
    );

    expect(find.byType(AppCard), findsNothing);
    expect(find.text('帮助'), findsOneWidget);
  });

  testWidgets('profile stat tiles render counts from providers',
      (tester) async {
    final now = DateTime.now();
    final tasks = [
      Task(id: 'p1', userId: 'u', title: '待办一', dueAt: now),
      Task(id: 'p2', userId: 'u', title: '待办二', dueAt: now),
      Task(
        id: 'c1',
        userId: 'u',
        title: '今日完成',
        dueAt: now,
        isCompleted: true,
        completedAt: now,
      ),
      Task(
        id: 'c2',
        userId: 'u',
        title: '早前完成',
        dueAt: now,
        isCompleted: true,
        completedAt: now.subtract(const Duration(days: 2)),
      ),
    ];

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          todayTasksProvider.overrideWith(() => _FakeTasks(tasks)),
          activityTasksProvider.overrideWith(
            (ref, range) => Stream.value(tasks),
          ),
          spacesProvider.overrideWith(() => _FakeSpaces([
                Space(id: 's1', name: '家', type: 'family'),
                Space(id: 's2', name: '组', type: 'team'),
                Space(id: 's3', name: '班', type: 'team'),
              ])),
        ],
        child: _buildTestApp(const ProfileStatTiles()),
      ),
    );
    await tester.pumpAndSettle();

    String valueOf(Key key) => tester
        .widget<Text>(
          find
              .descendant(of: find.byKey(key), matching: find.byType(Text))
              .first,
        )
        .data!;
    expect(valueOf(ProfileStatTiles.pendingKey), '2');
    expect(valueOf(ProfileStatTiles.completedTodayKey), '1');
    expect(valueOf(ProfileStatTiles.spacesKey), '3');
  });
}

class _FakeTasks extends TodayTasksNotifier {
  _FakeTasks(this._tasks);
  final List<Task> _tasks;

  @override
  Future<List<Task>> build() async => _tasks;
}

class _FakeSpaces extends SpacesNotifier {
  _FakeSpaces(this._spaces);
  final List<Space> _spaces;

  @override
  Future<List<Space>> build() async => _spaces;
}

Widget _buildTestApp(
  Widget child, {
  AppColorsExtension? colors,
}) {
  return MaterialApp(
    theme: ThemeData(extensions: [if (colors != null) colors]),
    locale: const Locale('zh', 'CN'),
    supportedLocales: AppLocalizations.supportedLocales,
    localizationsDelegates: const [
      AppLocalizations.delegate,
      GlobalMaterialLocalizations.delegate,
      GlobalWidgetsLocalizations.delegate,
      GlobalCupertinoLocalizations.delegate,
    ],
    home: Scaffold(body: child),
    builder: (context, child) {
      context.l10n;
      return child!;
    },
  );
}
