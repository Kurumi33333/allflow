// ignore_for_file: avoid_public_notifier_properties

import 'package:allflow/core/l10n/context_l10n.dart';
import 'package:allflow/core/providers/database_provider.dart';
import 'package:allflow/core/providers/shared_preferences_provider.dart';
import 'package:allflow/core/theme/app_action_tokens.dart';
import 'package:allflow/core/theme/app_colors.dart';
import 'package:allflow/core/theme/app_slidable_tokens.dart';
import 'package:allflow/data/local/app_database.dart';
import 'package:allflow/features/spaces/presentation/pages/spaces_page.dart';
import 'package:allflow/features/spaces/presentation/pages/space_detail_page.dart';
import 'package:allflow/features/spaces/data/shared_task_repository.dart';
import 'package:allflow/features/capture/presentation/pages/capture_page.dart';
import 'package:allflow/features/capture/presentation/providers/capture_drafts_provider.dart';
import 'package:allflow/features/capture/presentation/widgets/capture_panel.dart';
import 'package:allflow/features/tasks/presentation/pages/review_drafts_page.dart';
import 'package:allflow/features/spaces/presentation/widgets/spaces_space_card.dart';
import 'package:allflow/features/spaces/presentation/providers/shared_tasks_provider.dart';
import 'package:allflow/features/spaces/presentation/providers/spaces_provider.dart';
import 'package:allflow/features/spaces/presentation/widgets/spaces_dialogs.dart';
import 'package:allflow/l10n/app_localizations.dart';
import 'package:allflow/models/shared_task.dart';
import 'package:allflow/models/space.dart';
import 'package:allflow/models/space_member.dart';
import 'package:allflow/models/task.dart';
import 'package:allflow/core/theme/app_icons.dart';
import 'package:allflow/features/tasks/presentation/providers/today_tasks_provider.dart';
import 'package:allflow/shared/navigation/app_page_route.dart';
import 'package:allflow/shared/widgets/app_card.dart';
import 'package:allflow/shared/widgets/app_empty_state.dart';
import 'package:allflow/shared/widgets/app_icon_badge.dart';
import 'package:allflow/shared/widgets/app_meta_badge.dart';
import 'package:allflow/shared/widgets/app_modal_bottom_panel.dart';
import 'package:allflow/shared/widgets/app_notification_dot.dart';
import 'package:allflow/shared/widgets/app_task_card.dart';
import 'package:allflow/shared/widgets/app_large_title_sliver_header.dart';
import 'package:allflow/shared/widgets/actions/app_button.dart';
import 'package:allflow/shared/widgets/actions/app_context_menu.dart';
import 'package:allflow/shared/widgets/actions/app_icon_button.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_slidable/flutter_slidable.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _FakeAppDatabase extends AppDatabase {
  @override
  Future<void> close() async {}
}

class _FakePinnedSpaceIdsNotifier extends PinnedSpaceIdsNotifier {
  @override
  List<String> build() {
    return _normalize(_prefs.getStringList(PinnedSpaceIdsNotifier.key) ?? []);
  }

  @override
  Future<void> toggle(String spaceId) async {
    final next = state.contains(spaceId)
        ? [
            for (final id in state)
              if (id != spaceId) id,
          ]
        : [spaceId, ...state];
    state = _normalize(next);
    await _prefs.setStringList(PinnedSpaceIdsNotifier.key, state);
  }

  List<String> _normalize(List<String> ids) {
    final seen = <String>{};
    return [
      for (final id in ids)
        if (id.trim().isNotEmpty && seen.add(id)) id,
    ];
  }
}

class _FakeSpacesNotifier extends SpacesNotifier {
  _FakeSpacesNotifier(
    this._spaces, {
    this.renamed,
    this.removed,
    this.approvedMembers,
    this.roleChanges,
    this.transfers,
  });

  final List<Space> _spaces;
  final List<({String id, String name})>? renamed;
  final List<String>? removed;
  final List<String>? approvedMembers;
  final List<({String userId, SpaceMemberRole role})>? roleChanges;
  final List<String>? transfers;

  @override
  Future<List<Space>> build() async => _spaces;

  @override
  Future<void> renameSpace({
    required String id,
    required String name,
  }) async {
    renamed?.add((id: id, name: name));
    final next = [
      for (final space in _spaces)
        if (space.id == id)
          Space(
            id: space.id,
            name: name,
            type: space.type,
            ownerId: space.ownerId,
            inviteCode: space.inviteCode,
            memberCount: space.memberCount,
            deletedAt: space.deletedAt,
            createdAt: space.createdAt,
            updatedAt: space.updatedAt,
          )
        else
          space,
    ];
    _spaces
      ..clear()
      ..addAll(next);
    state = AsyncValue.data([..._spaces]);
  }

  @override
  Future<void> removeSpace(String id) async {
    removed?.add(id);
    _spaces.removeWhere((space) => space.id == id);
    state = AsyncValue.data([..._spaces]);
  }

  @override
  Future<void> approveMember({
    required String spaceId,
    required String userId,
  }) async {
    approvedMembers?.add(userId);
  }

  @override
  Future<void> rejectMember({
    required String spaceId,
    required String userId,
  }) async {}

  @override
  Future<void> removeMember({
    required String spaceId,
    required String userId,
  }) async {}

  @override
  Future<void> setMemberRole({
    required String spaceId,
    required String userId,
    required SpaceMemberRole role,
  }) async {
    roleChanges?.add((userId: userId, role: role));
  }

  @override
  Future<void> transferOwnership({
    required String spaceId,
    required String userId,
  }) async {
    transfers?.add(userId);
  }
}

class _FakeSharedTasksNotifier extends SharedTasksNotifier {
  _FakeSharedTasksNotifier(
    this._tasks, {
    List<SharedTask>? added,
    List<SharedTask>? updated,
    List<SharedTask>? deleted,
  })  : _added = added,
        _updated = updated,
        _deleted = deleted;

  final List<SharedTask> _tasks;
  final List<SharedTask>? _added;
  final List<SharedTask>? _updated;
  final List<SharedTask>? _deleted;

  @override
  Future<List<SharedTask>> build() async => _tasks;

  @override
  Future<SharedTask> addSharedTask(SharedTask task) async {
    _added?.add(task);
    state = AsyncValue.data([task, ..._tasks]);
    return task;
  }

  @override
  Future<SharedTask> updateSharedTask(SharedTask task) async {
    _updated?.add(task);
    state = AsyncValue.data([
      for (final item in _tasks)
        if (item.id == task.id) task else item,
    ]);
    return task;
  }

  @override
  Future<void> deleteSharedTask(SharedTask task) async {
    _deleted?.add(task);
    _tasks.removeWhere((item) => item.id == task.id);
    state = AsyncValue.data([..._tasks]);
  }
}

class _FakeTodayTasksNotifier extends TodayTasksNotifier {
  _FakeTodayTasksNotifier(this._tasks);

  final List<Task> _tasks;

  @override
  Future<List<Task>> build() async => _tasks;
}

class _FakeRestorableSharedTasksNotifier extends SharedTasksNotifier {
  _FakeRestorableSharedTasksNotifier(this._pending, this._ignored);

  final List<SharedTask> _pending;
  final List<SharedTask> _ignored;

  @override
  Future<List<SharedTask>> build() async => _pending;

  @override
  Future<void> restoreIgnoredTask(SharedTask task) async {
    _ignored.removeWhere((item) => item.id == task.id);
    _pending.add(task);
    state = AsyncValue.data([..._pending]);
  }
}

class _FakeSharedTaskRepository extends SharedTaskRepository {
  _FakeSharedTaskRepository({
    required AppDatabase db,
    required this.canPublishResult,
    this.manageableTaskIds = const <String>{},
  }) : super(db);

  final bool canPublishResult;
  final Set<String> manageableTaskIds;

  @override
  Future<bool> canPublish({
    required String spaceId,
    required String userId,
  }) async {
    return canPublishResult;
  }

  @override
  Future<bool> canManage({
    required SharedTask task,
    required String userId,
  }) async {
    return manageableTaskIds.contains(task.id);
  }
}

class _FakeCaptureDraftsNotifier extends CaptureDraftsNotifier {
  _FakeCaptureDraftsNotifier(this._drafts);

  final List<Task> _drafts;

  @override
  CaptureDraftState build() => CaptureDraftState(drafts: _drafts);

  @override
  void removeDraft(int index) {
    final updated = List<Task>.from(state.drafts)..removeAt(index);
    state = state.copyWith(drafts: updated);
  }
}

late SharedPreferences _prefs;
late AppDatabase _database;

void main() {
  setUpAll(() async {
    SharedPreferences.setMockInitialValues({});
    _prefs = await SharedPreferences.getInstance();
    _database = _FakeAppDatabase();
  });

  tearDownAll(() async {
    await _database.close();
  });

  group('SpacesPage', () {
    setUp(() async {
      await _prefs.remove(PinnedSpaceIdsNotifier.key);
      await _prefs.remove('settings.profile_display_name');
    });

    testWidgets('shows empty guidance, join action, and add menu when empty',
        (tester) async {
      await tester.pumpWidget(
        _buildTestApp(
          overrides: [
            spacesProvider.overrideWith(
              () => _FakeSpacesNotifier(const <Space>[]),
            ),
          ],
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('加入空间'), findsOneWidget);
      expect(find.text('创建空间'), findsNothing);
      expect(find.text('我的空间'), findsNothing);
      expect(find.text('共享池'), findsNothing);
      expect(find.text('还没有加入任何空间'), findsOneWidget);
      expect(find.text('加入团队或小组后，就能看到共享任务'), findsOneWidget);
      expect(find.byType(AppEmptyState), findsOneWidget);
      expect(find.byKey(AppEmptyState.quietShellKey), findsOneWidget);
      expect(find.byKey(AppEmptyState.standardShellKey), findsNothing);
      expect(find.text('暂时没有共享任务'), findsNothing);
      expect(find.text('加入邀请码'), findsNothing);
      expect(find.text('加入新空间'), findsNothing);
      expect(find.byTooltip('加入空间 / 创建空间'), findsOneWidget);
      expect(find.byIcon(AppIcons.plus), findsOneWidget);
      expect(find.byType(AppButton), findsOneWidget);

      await tester.tap(find.byType(AppButton));
      await tester.pumpAndSettle();
      expect(find.text('邀请码'), findsOneWidget);
    });

    testWidgets('shows add menu without your spaces title when spaces exist',
        (tester) async {
      await tester.pumpWidget(
        _buildTestApp(
          overrides: [
            spacesProvider.overrideWith(
              () => _FakeSpacesNotifier([
                Space(id: 'space-1', name: '高数班', type: 'class'),
              ]),
            ),
          ],
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('高数班'), findsOneWidget);
      expect(find.text('我的空间'), findsNothing);
      expect(find.text('与同学协作同步任务与截止日期'), findsNothing);
      expect(find.text('共享池'), findsNothing);
      expect(find.text('查看全部'), findsNothing);
      expect(find.text('当前没有共享任务'), findsNothing);
      expect(find.text('加入空间'), findsNothing);
      expect(find.byTooltip('加入空间 / 创建空间'), findsOneWidget);
      expect(find.byIcon(AppIcons.plus), findsOneWidget);

      expect(find.byType(AppLargeTitleSliverHeader), findsOneWidget);
      expect(find.byType(ListView), findsNothing);
    });

    testWidgets('add menu shows join and create actions', (tester) async {
      await tester.pumpWidget(
        _buildTestApp(
          overrides: [
            spacesProvider.overrideWith(
              () => _FakeSpacesNotifier([
                Space(id: 'space-1', name: '高数班', type: 'class'),
              ]),
            ),
          ],
        ),
      );
      await tester.pumpAndSettle();

      expect(find.byType(PopupMenuButton), findsNothing);

      await tester.tap(find.byTooltip('加入空间 / 创建空间'));
      await tester.pumpAndSettle();

      expect(find.text('加入空间'), findsOneWidget);
      expect(find.text('创建空间'), findsOneWidget);
    });

    testWidgets('empty page add menu shows join and create actions',
        (tester) async {
      await tester.pumpWidget(
        _buildTestApp(
          overrides: [
            spacesProvider.overrideWith(
              () => _FakeSpacesNotifier(const <Space>[]),
            ),
          ],
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.byTooltip('加入空间 / 创建空间'));
      await tester.pumpAndSettle();

      expect(find.text('加入空间'), findsNWidgets(2));
      expect(find.text('创建空间'), findsOneWidget);
    });

    testWidgets('create action opens create space dialog', (tester) async {
      await tester.pumpWidget(
        _buildTestApp(
          overrides: [
            spacesProvider.overrideWith(
              () => _FakeSpacesNotifier(const <Space>[]),
            ),
          ],
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.byTooltip('加入空间 / 创建空间'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('创建空间'));
      await tester.pumpAndSettle();

      expect(find.byType(AlertDialog), findsOneWidget);
      expect(find.text('空间名称'), findsOneWidget);
      expect(find.text('团队'), findsOneWidget);
      expect(find.text('小组'), findsOneWidget);
      expect(find.text('保存'), findsOneWidget);
    });

    testWidgets('spaces list uses reference-style cards with real task stats',
        (tester) async {
      await tester.pumpWidget(
        _buildTestApp(
          overrides: [
            spacesProvider.overrideWith(
              () => _FakeSpacesNotifier([
                Space(
                  id: 'space-1',
                  name: '高数班',
                  type: 'class',
                  memberCount: 3,
                ),
              ]),
            ),
            todayTasksProvider.overrideWith(
              () => _FakeTodayTasksNotifier([
                Task(
                  id: 'task-active-1',
                  userId: 'user-1',
                  title: '任务 1',
                  dueAt: DateTime(2026, 6, 8),
                  spaceId: 'space-1',
                ),
                Task(
                  id: 'task-active-2',
                  userId: 'user-1',
                  title: '任务 2',
                  dueAt: DateTime(2026, 6, 9),
                  spaceId: 'space-1',
                ),
                Task(
                  id: 'task-done',
                  userId: 'user-1',
                  title: '完成任务',
                  dueAt: DateTime(2026, 6, 7),
                  isCompleted: true,
                  status: TaskStatus.completed,
                  completedAt: DateTime(2026, 6, 7),
                  spaceId: 'space-1',
                ),
              ]),
            ),
          ],
        ),
      );
      await tester.pumpAndSettle();

      expect(find.byType(SpacesSpaceCard), findsOneWidget);
      expect(
        find.descendant(
          of: find.byType(SpacesSpaceCard),
          matching: find.byType(AppContextMenuRegion<void>),
        ),
        findsOneWidget,
      );
      expect(find.byType(AppCard), findsOneWidget);
      expect(find.byType(AppEmptyState), findsNothing);
      expect(find.byType(AppTaskCard), findsNothing);
      expect(find.byIcon(AppIcons.chevron_right), findsOneWidget);
      expect(find.text('进行中'), findsOneWidget);
      expect(find.text('2'), findsOneWidget);
      expect(find.text('已完成'), findsOneWidget);
      expect(find.text('1'), findsOneWidget);
    });

    testWidgets('space rows expose pin action and keep pinned spaces first',
        (tester) async {
      await tester.pumpWidget(
        _buildTestApp(
          overrides: [
            spacesProvider.overrideWith(
              () => _FakeSpacesNotifier([
                Space(id: 'space-1', name: '高数班', type: 'class'),
                Space(id: 'space-2', name: '项目组', type: 'group'),
              ]),
            ),
          ],
        ),
      );
      await tester.pumpAndSettle();

      expect(
        tester.getTopLeft(find.text('高数班')).dy,
        lessThan(tester.getTopLeft(find.text('项目组')).dy),
      );

      await tester.drag(
        find.byType(Slidable).last,
        Offset(-AppSlidableTokens.actionPaneWidth(1), 0),
      );
      await tester.pumpAndSettle();

      expect(find.bySemanticsLabel('置顶'), findsOneWidget);

      await tester.tap(find.bySemanticsLabel('置顶'), warnIfMissed: false);
      await tester.pumpAndSettle();

      expect(
        tester.getTopLeft(find.text('项目组')).dy,
        lessThan(tester.getTopLeft(find.text('高数班')).dy),
      );
      expect(find.byKey(SpacesSpaceCard.pinnedIndicatorKey), findsOneWidget);
      final indicator = tester.widget<Icon>(
        find.byKey(SpacesSpaceCard.pinnedIndicatorKey),
      );
      expect(indicator.icon, AppIcons.pin);
      expect(indicator.color, AppColors.primary);
      expect(
        tester.getTopLeft(find.byKey(SpacesSpaceCard.pinnedIndicatorKey)).dx,
        greaterThan(tester.getTopRight(find.text('项目组')).dx),
      );
      expect(
        _prefs.getStringList(PinnedSpaceIdsNotifier.key),
        ['space-2'],
      );
    });

    testWidgets('pinned space rows expose unpin action', (tester) async {
      await _prefs.setStringList(PinnedSpaceIdsNotifier.key, ['space-1']);

      await tester.pumpWidget(
        _buildTestApp(
          overrides: [
            spacesProvider.overrideWith(
              () => _FakeSpacesNotifier([
                Space(id: 'space-1', name: '高数班', type: 'class'),
              ]),
            ),
          ],
        ),
      );
      await tester.pumpAndSettle();

      expect(find.byKey(SpacesSpaceCard.pinnedIndicatorKey), findsOneWidget);

      await tester.drag(
        find.byType(Slidable).first,
        Offset(-AppSlidableTokens.actionPaneWidth(1), 0),
      );
      await tester.pumpAndSettle();

      expect(find.bySemanticsLabel('取消置顶'), findsOneWidget);

      await tester.tap(find.bySemanticsLabel('取消置顶'), warnIfMissed: false);
      await tester.pumpAndSettle();

      expect(_prefs.getStringList(PinnedSpaceIdsNotifier.key), isEmpty);
      expect(find.byKey(SpacesSpaceCard.pinnedIndicatorKey), findsNothing);
    });

    testWidgets('spaces list counts owner as a member', (tester) async {
      await _prefs.setString('settings.profile_display_name', 'Theo');

      await tester.pumpWidget(
        _buildTestApp(
          overrides: [
            spacesProvider.overrideWith(
              () => _FakeSpacesNotifier([
                Space(
                  id: 'space-1',
                  name: 'theo',
                  type: 'group',
                  ownerId: 'owner-1',
                  memberCount: 1,
                ),
              ]),
            ),
          ],
        ),
      );
      await tester.pump();

      expect(find.text('1 位成员 · 小组'), findsOneWidget);
      expect(find.text('0 位成员 · 小组'), findsNothing);
      expect(find.text('T'), findsOneWidget);
    });

    testWidgets(
        'pending invite applications show status without opening detail',
        (tester) async {
      await _prefs.setStringList(PinnedSpaceIdsNotifier.key, ['pending-space']);

      await tester.pumpWidget(
        _buildTestApp(
          overrides: [
            spacesProvider.overrideWith(
              () => _FakeSpacesNotifier(const <Space>[]),
            ),
            pendingSpaceApplicationsProvider.overrideWith(
              (ref) => Stream.value([
                Space(
                  id: 'pending-space',
                  name: '待审核小组',
                  type: 'group',
                ),
              ]),
            ),
          ],
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('待审核小组'), findsOneWidget);
      expect(find.text('申请中 · 小组'), findsOneWidget);
      expect(find.byKey(SpacesSpaceCard.pinnedIndicatorKey), findsNothing);

      await tester.tap(find.text('待审核小组'));
      await tester.pumpAndSettle();

      expect(find.text('共享任务'), findsNothing);
    });

    testWidgets('group space icon uses high contrast badge colors',
        (tester) async {
      await tester.pumpWidget(
        _buildTestApp(
          overrides: [
            spacesProvider.overrideWith(
              () => _FakeSpacesNotifier([
                Space(id: 'space-1', name: 'theo', type: 'group'),
              ]),
            ),
          ],
        ),
      );
      await tester.pump();

      final badge = tester.widget<AppIconBadge>(find.byType(AppIconBadge));
      expect(badge.backgroundColor, AppColors.success);
      expect(badge.iconColor, Colors.white);
    });

    testWidgets('tapping a space row opens the detail page', (tester) async {
      await tester.pumpWidget(
        _buildTestApp(
          overrides: [
            spacesProvider.overrideWith(
              () => _FakeSpacesNotifier([
                Space(id: 'space-1', name: '高数班', type: 'class'),
              ]),
            ),
          ],
        ),
      );
      await tester.pump();

      await tester.tap(find.text('高数班').first);
      await tester.pumpAndSettle();

      expect(find.text('共享任务'), findsOneWidget);
      expect(find.text('当前没有共享任务'), findsOneWidget);
    });

    testWidgets('space detail opens without top summary card', (tester) async {
      await tester.pumpWidget(
        _buildTestApp(
          overrides: [
            spacesProvider.overrideWith(
              () => _FakeSpacesNotifier([
                Space(id: 'space-1', name: 'theo', type: 'group'),
              ]),
            ),
          ],
        ),
      );
      await tester.pump();

      await tester.tap(find.text('theo').first);
      await tester.pumpAndSettle();

      expect(
        find.descendant(
          of: find.byType(SpaceDetailPage),
          matching: find.byType(SpacesSpaceCard),
        ),
        findsNothing,
      );
      expect(find.text('共享任务'), findsOneWidget);
    });

    testWidgets('space detail keeps manage action on the right', (
      tester,
    ) async {
      await tester.pumpWidget(
        _buildSpaceDetailTestApp(
          Space(id: 'space-header-actions', name: 'theo', type: 'group'),
        ),
      );
      await tester.pumpAndSettle();

      final pageRect = tester.getRect(find.byType(SpaceDetailPage));
      final backRect = tester.getRect(find.byTooltip('返回'));
      final manageRect = tester.getRect(find.byTooltip('管理空间'));

      expect(backRect.center.dx, lessThan(pageRect.center.dx));
      expect(manageRect.center.dx, greaterThan(pageRect.center.dx));
      expect(backRect.right, lessThan(manageRect.left));
    });

    testWidgets('space detail shows invite code inline', (tester) async {
      await tester.pumpWidget(
        _buildSpaceDetailTestApp(
          Space(
            id: 'space-invite-inline',
            name: '项目小组',
            type: 'group',
            inviteCode: 'ABC12345',
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('邀请码'), findsOneWidget);
      expect(find.text('ABC12345'), findsOneWidget);
      expect(find.text('复制邀请码'), findsNothing);
    });

    testWidgets('space detail derives invite code for legacy spaces',
        (tester) async {
      await tester.pumpWidget(
        _buildSpaceDetailTestApp(
          Space(
            id: 'legacy-space-id',
            name: '旧项目组',
            type: 'group',
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('邀请码'), findsOneWidget);
      expect(find.text('LEGACYSP'), findsOneWidget);
      expect(find.text('复制邀请码'), findsNothing);
    });

    testWidgets('space detail lets users rename the current space',
        (tester) async {
      final renamed = <({String id, String name})>[];
      await tester.pumpWidget(
        _buildSpaceDetailTestApp(
          Space(id: 'space-rename', name: '旧项目组', type: 'group'),
          overrides: [
            spacesProvider.overrideWith(
              () => _FakeSpacesNotifier(
                [
                  Space(id: 'space-rename', name: '旧项目组', type: 'group'),
                ],
                renamed: renamed,
              ),
            ),
          ],
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.byTooltip('管理空间'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('编辑名称'));
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(TextField).first, '新项目组');
      await tester.tap(find.text('保存'));
      await tester.pumpAndSettle();

      expect(renamed.single, (id: 'space-rename', name: '新项目组'));
      expect(find.text('新项目组'), findsOneWidget);
    });

    testWidgets('space detail confirms deleting the current space',
        (tester) async {
      final removed = <String>[];
      await tester.pumpWidget(
        _buildSpaceDetailTestApp(
          Space(id: 'space-delete', name: '待删除小组', type: 'group'),
          overrides: [
            spacesProvider.overrideWith(
              () => _FakeSpacesNotifier(
                [
                  Space(id: 'space-delete', name: '待删除小组', type: 'group'),
                ],
                removed: removed,
              ),
            ),
          ],
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.byTooltip('管理空间'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('删除空间'));
      await tester.pumpAndSettle();

      expect(find.text('删除空间'), findsOneWidget);
      expect(removed, isEmpty);

      await tester.tap(find.text('删除').last);
      await tester.pumpAndSettle();

      expect(removed.single, 'space-delete');
    });

    testWidgets('space detail copies invite code from manage menu',
        (tester) async {
      final clipboardWrites = <String>[];
      tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        SystemChannels.platform,
        (call) async {
          if (call.method == 'Clipboard.setData') {
            final data = Map<String, dynamic>.from(call.arguments as Map);
            clipboardWrites.add(data['text'] as String);
            return null;
          }
          return null;
        },
      );
      addTearDown(() {
        tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
          SystemChannels.platform,
          null,
        );
      });
      await tester.pumpWidget(
        _buildSpaceDetailTestApp(
          Space(
            id: 'space-invite',
            name: '项目小组',
            type: 'group',
            inviteCode: 'ABC12345',
          ),
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.byTooltip('管理空间'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('复制邀请码').last);
      await tester.pump();

      expect(clipboardWrites.single, 'ABC12345');
      expect(find.text('邀请码已复制'), findsOneWidget);
    });

    testWidgets('space detail opens member management for owners',
        (tester) async {
      final approved = <String>[];
      await tester.pumpWidget(
        _buildSpaceDetailTestApp(
          Space(
            id: 'space-members',
            name: '项目小组',
            type: 'group',
            ownerId: 'local_user',
          ),
          overrides: [
            spacesProvider.overrideWith(
              () => _FakeSpacesNotifier(
                [
                  Space(
                    id: 'space-members',
                    name: '项目小组',
                    type: 'group',
                    ownerId: 'local_user',
                  ),
                ],
                approvedMembers: approved,
              ),
            ),
            spaceMembersProvider.overrideWith(
              (ref, spaceId) => Stream.value([
                SpaceMember(
                  id: 'owner-member',
                  spaceId: spaceId,
                  userId: 'local_user',
                  role: SpaceMemberRole.owner,
                  status: SpaceMemberStatus.active,
                  displayName: '群主',
                ),
              ]),
            ),
            spaceJoinRequestsProvider.overrideWith(
              (ref, spaceId) => Stream.value([
                SpaceMember(
                  id: 'pending-member',
                  spaceId: spaceId,
                  userId: 'user-1',
                  role: SpaceMemberRole.member,
                  status: SpaceMemberStatus.pending,
                  displayName: 'Theo',
                ),
              ]),
            ),
            spacePermissionProvider.overrideWith(
              (ref, spaceId) async => const SpacePermission.owner(),
            ),
          ],
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.byTooltip('管理空间'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('成员管理'));
      await tester.pumpAndSettle();

      expect(find.text('申请审核'), findsOneWidget);
      expect(find.text('Theo'), findsOneWidget);
      expect(find.text('通过'), findsOneWidget);
      expect(find.text('拒绝'), findsOneWidget);

      await tester.tap(find.text('通过'));
      await tester.pumpAndSettle();

      expect(approved.single, 'user-1');
    });

    testWidgets('member management lets owner promote and transfer',
        (tester) async {
      final roleChanges = <({String userId, SpaceMemberRole role})>[];
      final transfers = <String>[];
      await tester.pumpWidget(
        _buildSpaceDetailTestApp(
          Space(
            id: 'space-role',
            name: '项目小组',
            type: 'group',
            ownerId: 'local_user',
          ),
          overrides: [
            spacesProvider.overrideWith(
              () => _FakeSpacesNotifier(
                [
                  Space(
                    id: 'space-role',
                    name: '项目小组',
                    type: 'group',
                    ownerId: 'local_user',
                  ),
                ],
                roleChanges: roleChanges,
                transfers: transfers,
              ),
            ),
            spaceMembersProvider.overrideWith(
              (ref, spaceId) => Stream.value([
                SpaceMember(
                  id: 'owner-member',
                  spaceId: spaceId,
                  userId: 'local_user',
                  role: SpaceMemberRole.owner,
                  status: SpaceMemberStatus.active,
                  displayName: '群主',
                ),
                SpaceMember(
                  id: 'member-1',
                  spaceId: spaceId,
                  userId: 'user-1',
                  role: SpaceMemberRole.member,
                  status: SpaceMemberStatus.active,
                  displayName: '成员',
                ),
              ]),
            ),
            spacePermissionProvider.overrideWith(
              (ref, spaceId) async => const SpacePermission.owner(),
            ),
          ],
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.byTooltip('管理空间'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('成员管理'));
      await tester.pumpAndSettle();
      await tester.tap(find.byTooltip('管理成员').last);
      await tester.pumpAndSettle();
      await tester.tap(find.text('设为管理员'));
      await tester.pumpAndSettle();

      expect(roleChanges.single, (
        userId: 'user-1',
        role: SpaceMemberRole.admin,
      ));

      await tester.tap(find.byTooltip('管理成员').last);
      await tester.pumpAndSettle();
      await tester.tap(find.text('移交群主'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('确认').last);
      await tester.pumpAndSettle();

      expect(transfers.single, 'user-1');
    });

    testWidgets('member management hides admin actions from plain members',
        (tester) async {
      await tester.pumpWidget(
        _buildSpaceDetailTestApp(
          Space(id: 'space-readonly', name: '项目小组', type: 'group'),
          overrides: [
            spaceMembersProvider.overrideWith(
              (ref, spaceId) => Stream.value([
                SpaceMember(
                  id: 'member-1',
                  spaceId: spaceId,
                  userId: 'local_user',
                  role: SpaceMemberRole.member,
                  status: SpaceMemberStatus.active,
                  displayName: '我',
                ),
              ]),
            ),
            spacePermissionProvider.overrideWith(
              (ref, spaceId) async => const SpacePermission.member(),
            ),
          ],
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.byTooltip('管理空间'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('成员管理'));
      await tester.pumpAndSettle();

      expect(find.byTooltip('管理成员'), findsNothing);
      expect(find.text('申请审核'), findsNothing);
    });

    testWidgets(
        'space detail shows add shared task action when publish allowed',
        (tester) async {
      await tester.pumpWidget(
        _buildSpaceDetailTestApp(
          Space(id: 'space-1', name: 'theo', type: 'group'),
          overrides: [
            sharedTaskRepositoryProvider.overrideWithValue(
              _FakeSharedTaskRepository(
                db: _database,
                canPublishResult: true,
              ),
            ),
          ],
        ),
      );
      await tester.pump();

      expect(find.byTooltip('新建协同任务'), findsOneWidget);
      expect(find.byIcon(AppIcons.plus), findsOneWidget);
    });

    testWidgets('space detail hides add shared task action when publish denied',
        (tester) async {
      await tester.pumpWidget(
        _buildSpaceDetailTestApp(
          Space(id: 'space-1', name: '高数班', type: 'class'),
          overrides: [
            sharedTaskRepositoryProvider.overrideWithValue(
              _FakeSharedTaskRepository(
                db: _database,
                canPublishResult: false,
              ),
            ),
          ],
        ),
      );
      await tester.pump();

      expect(find.byTooltip('新建协同任务'), findsNothing);

      await tester.tap(find.byTooltip('管理空间'));
      await tester.pumpAndSettle();

      expect(find.text('新建协同任务'), findsNothing);
    });

    testWidgets('space detail add action opens capture panel without route',
        (tester) async {
      await tester.pumpWidget(
        _buildSpaceDetailTestApp(
          Space(id: 'space-1', name: 'theo', type: 'group'),
          overrides: [
            sharedTaskRepositoryProvider.overrideWithValue(
              _FakeSharedTaskRepository(
                db: _database,
                canPublishResult: true,
              ),
            ),
          ],
        ),
      );
      await tester.pump();

      await tester.tap(find.byTooltip('新建协同任务'));
      await tester.pumpAndSettle();

      expect(find.byType(CapturePage), findsNothing);
      expect(find.byType(AppModalBottomPanel), findsOneWidget);
      expect(find.byType(CapturePanel), findsOneWidget);
      expect(
          find.byKey(const Key('space-detail-capture-panel')), findsOneWidget);
      expect(
          find.byKey(const Key('captureQuickAddSubmitButton')), findsOneWidget);
    });

    testWidgets('targeted capture save returns to previous space route',
        (tester) async {
      final added = <SharedTask>[];
      await tester.pumpWidget(
        _buildCaptureRouteTestApp(
          Space(id: 'space-1', name: 'theo', type: 'group'),
          added: added,
        ),
      );
      await tester.pump();

      await tester.tap(find.text('open-capture'));
      await tester.pumpAndSettle();
      await tester.enterText(
        find.byKey(const Key('captureQuickAddTextField')),
        '2026-06-20 14:30 项目汇报',
      );
      await tester.pump();
      await tester.tap(find.byKey(const Key('captureQuickAddSubmitButton')));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 350));
      await tester.pumpAndSettle();
      await tester.tap(find.byTooltip('保存'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 350));

      expect(added.single.title, '项目汇报');
      expect(find.text('space-detail-parent'), findsOneWidget);
      expect(find.byType(CapturePage), findsNothing);
    });

    testWidgets('targeted draft review posts to shared task only',
        (tester) async {
      final added = <SharedTask>[];
      await tester.pumpWidget(
        _buildReviewDraftsTargetTestApp(
          Space(id: 'space-1', name: 'theo', type: 'group'),
          added: added,
        ),
      );
      await tester.pump();

      expect(find.text('加入我的待办'), findsNothing);
      await tester.tap(find.text('发布到 theo'));
      await tester.pumpAndSettle();

      expect(added, hasLength(1));
      expect(added.single.title, '整理汇报材料');
      expect(added.single.spaceId, 'space-1');
      expect(added.single.spaceName, 'theo');
    });

    testWidgets('targeted draft post returns to previous space route',
        (tester) async {
      final added = <SharedTask>[];
      await tester.pumpWidget(
        _buildReviewDraftsRouteTestApp(
          Space(id: 'space-1', name: 'theo', type: 'group'),
          added: added,
        ),
      );
      await tester.pump();

      await tester.tap(find.text('open-review'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('发布到 theo'));
      await tester.pumpAndSettle();

      expect(added.single.title, '整理汇报材料');
      expect(find.text('space-detail-parent'), findsOneWidget);
      expect(find.byType(ReviewDraftsPage), findsNothing);
    });

    testWidgets('targeted draft edit save returns to previous space route',
        (tester) async {
      final added = <SharedTask>[];
      await tester.pumpWidget(
        _buildReviewDraftsRouteTestApp(
          Space(id: 'space-1', name: 'theo', type: 'group'),
          added: added,
        ),
      );
      await tester.pump();

      await tester.tap(find.text('open-review'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('整理汇报材料').first);
      await tester.pumpAndSettle();
      await tester.tap(find.byTooltip('保存'));
      await tester.pumpAndSettle();

      expect(added.single.title, '整理汇报材料');
      expect(find.text('space-detail-parent'), findsOneWidget);
      expect(find.byType(ReviewDraftsPage), findsNothing);
    });

    testWidgets('space detail task card does not overflow with long publisher',
        (tester) async {
      await tester.binding.setSurfaceSize(const Size(503, 281));
      addTearDown(() {
        tester.binding.setSurfaceSize(null);
      });

      await tester.pumpWidget(
        _buildSpaceDetailTestApp(
          Space(id: 'space-1', name: 'theo', type: 'group'),
          overrides: [
            sharedTasksProvider.overrideWith(
              () => _FakeSharedTasksNotifier([
                SharedTask(
                  id: 'shared-1',
                  title: '交ppt',
                  spaceId: 'space-1',
                  dueAt: DateTime(2026, 6, 8, 22),
                  createdBy: '3a74600d-c414-4a38-bfd8-f7bcdd48e0f9',
                  postedBy: '3a74600d-c414-4a38-bfd8-f7bcdd48e0f9',
                ),
              ]),
            ),
          ],
        ),
      );
      await tester.pump();
      expect(find.text('交ppt'), findsOneWidget);
    });

    testWidgets('space detail marks important shared tasks with meta badge',
        (tester) async {
      await tester.pumpWidget(
        _buildSpaceDetailTestApp(
          Space(id: 'space-1', name: 'theo', type: 'group'),
          overrides: [
            sharedTasksProvider.overrideWith(
              () => _FakeSharedTasksNotifier([
                SharedTask(
                  id: 'shared-important',
                  title: '重要协同任务',
                  spaceId: 'space-1',
                  dueAt: DateTime(2026, 6, 8, 22),
                  createdBy: 'creator-1',
                  postedBy: '张三',
                  isImportant: true,
                ),
              ]),
            ),
          ],
        ),
      );
      await tester.pump();

      final importantBadge = tester.widget<AppMetaBadge>(
        find.widgetWithText(AppMetaBadge, '重要'),
      );
      expect(importantBadge.variant, AppMetaBadgeVariant.important);
    });

    testWidgets('space detail lets managers edit shared tasks', (tester) async {
      final updated = <SharedTask>[];
      await tester.pumpWidget(
        _buildSpaceDetailTestApp(
          Space(id: 'space-1', name: 'theo', type: 'group'),
          overrides: [
            sharedTasksProvider.overrideWith(
              () => _FakeSharedTasksNotifier([
                SharedTask(
                  id: 'shared-manage',
                  title: '整理汇报材料',
                  spaceId: 'space-1',
                  spaceName: 'theo',
                  dueAt: DateTime(2026, 6, 8, 18),
                  createdBy: 'creator-1',
                  postedBy: '张三',
                ),
              ], updated: updated),
            ),
            sharedTaskRepositoryProvider.overrideWithValue(
              _FakeSharedTaskRepository(
                db: _database,
                canPublishResult: false,
                manageableTaskIds: {'shared-manage'},
              ),
            ),
          ],
        ),
      );
      await tester.pumpAndSettle();

      expect(find.byTooltip('编辑协同任务'), findsOneWidget);
      expect(find.byTooltip('删除协同任务'), findsOneWidget);

      await tester.tap(find.byTooltip('编辑协同任务'));
      await tester.pumpAndSettle();

      expect(find.text('编辑协同任务'), findsOneWidget);
      expect(find.text('整理汇报材料'), findsWidgets);

      await tester.enterText(find.byType(TextField).first, '整理最终汇报');
      await tester.tap(find.byTooltip('保存'));
      await tester.pumpAndSettle();

      expect(updated.single.title, '整理最终汇报');
    });

    testWidgets('space detail hides management actions from non-managers',
        (tester) async {
      await tester.pumpWidget(
        _buildSpaceDetailTestApp(
          Space(id: 'space-1', name: 'theo', type: 'group'),
          overrides: [
            sharedTasksProvider.overrideWith(
              () => _FakeSharedTasksNotifier([
                SharedTask(
                  id: 'shared-readonly',
                  title: '只读协同任务',
                  spaceId: 'space-1',
                  spaceName: 'theo',
                  dueAt: DateTime(2026, 6, 8, 18),
                  createdBy: 'creator-1',
                  postedBy: '张三',
                ),
              ]),
            ),
            sharedTaskRepositoryProvider.overrideWithValue(
              _FakeSharedTaskRepository(
                db: _database,
                canPublishResult: false,
              ),
            ),
          ],
        ),
      );
      await tester.pumpAndSettle();

      expect(find.byTooltip('编辑协同任务'), findsNothing);
      expect(find.byTooltip('删除协同任务'), findsNothing);
    });

    testWidgets('space detail confirms shared task delete for managers',
        (tester) async {
      final tasks = [
        SharedTask(
          id: 'shared-delete',
          title: '待删除协同任务',
          spaceId: 'space-1',
          spaceName: 'theo',
          dueAt: DateTime(2026, 6, 8, 18),
          createdBy: 'creator-1',
          postedBy: '张三',
        ),
      ];
      final deleted = <SharedTask>[];
      await tester.pumpWidget(
        _buildSpaceDetailTestApp(
          Space(id: 'space-1', name: 'theo', type: 'group'),
          overrides: [
            sharedTasksProvider.overrideWith(
              () => _FakeSharedTasksNotifier(tasks, deleted: deleted),
            ),
            sharedTaskRepositoryProvider.overrideWithValue(
              _FakeSharedTaskRepository(
                db: _database,
                canPublishResult: false,
                manageableTaskIds: {'shared-delete'},
              ),
            ),
          ],
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.byTooltip('删除协同任务'));
      await tester.pumpAndSettle();

      expect(find.text('删除协同任务'), findsOneWidget);
      expect(deleted, isEmpty);

      await tester.tap(find.text('删除').last);
      await tester.pumpAndSettle();

      expect(deleted.single.id, 'shared-delete');
      expect(find.text('待删除协同任务'), findsNothing);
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

      final saveButton = tester
          .widgetList<AppButton>(find.byType(AppButton))
          .singleWhere((button) => button.label == '保存');
      expect(saveButton.variant, AppActionVariant.primary);
    });

    testWidgets('does not show shared pool preview when tasks exist',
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

      expect(find.text('共享池'), findsNothing);
      expect(find.text('查看全部'), findsNothing);
      expect(find.text('交实验报告'), findsNothing);
      expect(find.text('当前没有共享任务'), findsNothing);
    });

    testWidgets('does not render shared task actions on spaces page',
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

      expect(find.text('加入我的待办'), findsNothing);
      expect(find.byTooltip('忽略'), findsNothing);
      expect(find.text('忽略'), findsNothing);
      expect(find.byType(AppIconButton), findsOneWidget);
      expect(find.byType(AppButton), findsNothing);
    });

    testWidgets('spaces with pending shared tasks show icon notification dot',
        (tester) async {
      await tester.pumpWidget(
        _buildTestApp(
          overrides: [
            spacesProvider.overrideWith(
              () => _FakeSpacesNotifier([
                Space(id: 'space-1', name: '高数班', type: 'class'),
                Space(id: 'space-2', name: '项目组', type: 'group'),
              ]),
            ),
            sharedTasksProvider.overrideWith(
              () => _FakeSharedTasksNotifier([
                SharedTask(
                  id: 'shared-1',
                  title: '交实验报告',
                  spaceId: 'space-2',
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

      expect(find.byType(AppNotificationDot), findsOneWidget);
    });

    testWidgets('space detail exposes ignored tasks for that space',
        (tester) async {
      final pending = <SharedTask>[
        SharedTask(
          id: 'shared-pending',
          title: '待处理实验报告',
          spaceId: 'space-1',
          dueAt: DateTime(2026, 5, 30, 18),
          createdBy: 'u1',
          postedBy: '张三',
        ),
      ];
      final ignored = <SharedTask>[
        SharedTask(
          id: 'shared-ignored',
          title: '已忽略作业',
          spaceId: 'space-1',
          dueAt: DateTime(2026, 5, 31, 18),
          createdBy: 'u2',
          postedBy: '李四',
        ),
      ];

      await tester.pumpWidget(
        _buildSpaceDetailTestApp(
          Space(id: 'space-1', name: '高数班', type: 'class'),
          overrides: [
            sharedTasksProvider.overrideWith(
              () => _FakeRestorableSharedTasksNotifier(pending, ignored),
            ),
            ignoredSharedTasksProvider.overrideWith(
              (ref) => Stream.value(ignored),
            ),
          ],
        ),
      );
      await tester.pump();

      expect(find.text('已忽略'), findsOneWidget);
      expect(find.text('待处理实验报告'), findsOneWidget);
      expect(find.text('已忽略作业'), findsNothing);

      await tester.tap(find.text('已忽略'));
      await tester.pumpAndSettle();

      expect(find.text('待处理实验报告'), findsNothing);
      expect(find.text('已忽略作业'), findsOneWidget);
      expect(find.text('找回任务'), findsOneWidget);

      await tester.tap(find.text('找回任务'));
      await tester.pumpAndSettle();

      expect(find.text('待处理实验报告'), findsOneWidget);
      expect(find.text('已忽略作业'), findsOneWidget);
      expect(ignored, isEmpty);
    });
  });
}

Widget _buildTestApp({List<Override> overrides = const []}) {
  return ProviderScope(
    overrides: [
      sharedPreferencesProvider.overrideWithValue(_prefs),
      appDatabaseProvider.overrideWithValue(_database),
      todayTasksProvider.overrideWith(
        () => _FakeTodayTasksNotifier(const <Task>[]),
      ),
      sharedTasksProvider.overrideWith(
        () => _FakeSharedTasksNotifier(const <SharedTask>[]),
      ),
      pendingSpaceApplicationsProvider.overrideWith(
        (ref) => Stream.value(const <Space>[]),
      ),
      pinnedSpaceIdsProvider.overrideWith(_FakePinnedSpaceIdsNotifier.new),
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

Widget _buildSpaceDetailTestApp(
  Space space, {
  List<Override> overrides = const [],
}) {
  return ProviderScope(
    overrides: [
      sharedPreferencesProvider.overrideWithValue(_prefs),
      appDatabaseProvider.overrideWithValue(_database),
      sharedTasksProvider.overrideWith(
        () => _FakeSharedTasksNotifier(const <SharedTask>[]),
      ),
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
      home: SpaceDetailPage(space: space),
      builder: (context, child) {
        context.l10n;
        return child!;
      },
    ),
  );
}

Widget _buildReviewDraftsTargetTestApp(
  Space space, {
  required List<SharedTask> added,
}) {
  return ProviderScope(
    overrides: [
      sharedPreferencesProvider.overrideWithValue(_prefs),
      appDatabaseProvider.overrideWithValue(_database),
      captureDraftsProvider.overrideWith(
        () => _FakeCaptureDraftsNotifier([
          Task(
            id: 'draft-1',
            userId: 'user-1',
            title: '整理汇报材料',
            dueAt: DateTime(2026, 6, 8, 18),
          ),
        ]),
      ),
      sharedTasksProvider.overrideWith(
        () => _FakeSharedTasksNotifier(const [], added: added),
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
      home: ReviewDraftsPage(targetSpace: space),
      builder: (context, child) {
        context.l10n;
        return child!;
      },
    ),
  );
}

Widget _buildReviewDraftsRouteTestApp(
  Space space, {
  required List<SharedTask> added,
}) {
  return ProviderScope(
    overrides: [
      sharedPreferencesProvider.overrideWithValue(_prefs),
      appDatabaseProvider.overrideWithValue(_database),
      captureDraftsProvider.overrideWith(
        () => _FakeCaptureDraftsNotifier([
          Task(
            id: 'draft-1',
            userId: 'user-1',
            title: '整理汇报材料',
            dueAt: DateTime(2026, 6, 8, 18),
          ),
        ]),
      ),
      sharedTasksProvider.overrideWith(
        () => _FakeSharedTasksNotifier(const [], added: added),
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
        body: Column(
          children: [
            const Text('space-detail-parent'),
            Builder(
              builder: (context) => AppButton(
                label: 'open-review',
                onPressed: () => Navigator.of(context).push(
                  appSecondaryPageRoute(
                    builder: (_) => ReviewDraftsPage(targetSpace: space),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
      builder: (context, child) {
        context.l10n;
        return child!;
      },
    ),
  );
}

Widget _buildCaptureRouteTestApp(
  Space space, {
  required List<SharedTask> added,
}) {
  return ProviderScope(
    overrides: [
      sharedPreferencesProvider.overrideWithValue(_prefs),
      appDatabaseProvider.overrideWithValue(_database),
      sharedTasksProvider.overrideWith(
        () => _FakeSharedTasksNotifier(const [], added: added),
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
        body: Column(
          children: [
            const Text('space-detail-parent'),
            Builder(
              builder: (context) => AppButton(
                label: 'open-capture',
                onPressed: () => Navigator.of(context).push(
                  appSecondaryPageRoute(
                    builder: (_) => CapturePage(targetSpace: space),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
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
