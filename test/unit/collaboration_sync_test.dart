import 'dart:convert';

import 'package:allflow/core/mappers/shared_task_mapper.dart';
import 'package:allflow/core/mappers/space_mapper.dart';
import 'package:allflow/data/local/app_database.dart';
import 'package:allflow/features/spaces/data/shared_task_repository.dart';
import 'package:allflow/features/spaces/data/space_repository.dart';
import 'package:allflow/features/tasks/data/task_repository.dart';
import 'package:allflow/models/shared_task.dart';
import 'package:allflow/models/space.dart';
import 'package:allflow/models/space_member.dart';
import 'package:allflow/models/task.dart';
import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  late AppDatabase db;

  setUp(() {
    db = AppDatabase.forTesting(NativeDatabase.memory());
  });

  tearDown(() async {
    await db.close();
  });

  test('creating a space queues the space and owner membership', () async {
    final repository = SpaceRepository(db);

    final created = await repository.create(
      Space(
        id: '',
        name: '高数班',
        type: 'class',
        ownerId: 'user-1',
      ),
      ownerDisplayName: 'Theo',
    );

    expect(created.id, isNotEmpty);
    expect(created.inviteCode, isNotEmpty);
    expect(created.memberCount, 1);

    final members = await db.spaceDao.getMembersBySpaceId(created.id);
    expect(members, hasLength(1));
    expect(members.single.userId, 'user-1');
    expect(members.single.role, 'owner');
    expect(members.single.displayName, 'Theo');

    final ops = await db.syncOperationDao.getPending();
    expect(ops.map((op) => op.entityType), ['space', 'space_member']);
    expect(ops.map((op) => op.operation), ['create', 'create']);
    expect(jsonDecode(ops.last.payloadJson)['display_name'], 'Theo');
  });

  test('renaming a space updates local row and queues sync update', () async {
    final repository = SpaceRepository(db);
    final created = await repository.create(
      Space(
        id: 'group-rename',
        name: '旧项目组',
        type: 'group',
        ownerId: 'user-1',
      ),
    );
    await db.syncOperationDao.clearAll();

    final renamed = await repository.rename(created.id, '新项目组');

    expect(renamed.name, '新项目组');
    expect((await repository.getById(created.id))?.name, '新项目组');
    final ops = await db.syncOperationDao.getPending();
    expect(ops, hasLength(1));
    expect(ops.single.entityType, 'space');
    expect(ops.single.operation, 'update');
    expect(jsonDecode(ops.single.payloadJson)['name'], '新项目组');
  });

  test('pinning a space updates member row and queues sync payload', () async {
    final repository = SpaceRepository(db);
    final space = await repository.create(
      Space(
        id: 'pin-space',
        name: '项目组',
        type: 'group',
        ownerId: 'user-1',
      ),
    );
    await db.syncOperationDao.clearAll();

    await repository.setPinned(
      spaceId: space.id,
      userId: 'user-1',
      pinned: true,
    );

    final member = await db.spaceDao.getMemberBySpaceAndUser(
      spaceId: space.id,
      userId: 'user-1',
    );
    expect(member?.pinnedAt, isNot(equals(null)));
    final ops = await db.syncOperationDao.getPending();
    expect(ops, hasLength(1));
    expect(ops.single.entityType, 'space_member_preference');
    expect(
      jsonDecode(ops.single.payloadJson)['pinned_at'],
      isNot(equals(null)),
    );

    await repository.setPinned(
      spaceId: space.id,
      userId: 'user-1',
      pinned: false,
    );

    final unpinned = await db.spaceDao.getMemberBySpaceAndUser(
      spaceId: space.id,
      userId: 'user-1',
    );
    expect(unpinned?.pinnedAt, equals(null));
    expect(
      jsonDecode((await db.syncOperationDao.getPending()).single.payloadJson)[
          'pinned_at'],
      equals(null),
    );
  });

  test('creating a shared task queues it for remote sync', () async {
    final spaceRepository = SpaceRepository(db);
    final repository = SharedTaskRepository(db);
    final space = await spaceRepository.create(
      Space(
        id: 'space-1',
        name: '高数班',
        type: 'class',
        ownerId: 'user-1',
      ),
    );
    await db.syncOperationDao.clearAll();

    final created = await repository.create(
      SharedTask(
        id: '',
        title: '交实验报告',
        spaceId: space.id,
        spaceName: '高数班',
        dueAt: DateTime(2026, 6, 8, 18),
        createdBy: 'user-1',
        postedBy: '张三',
      ),
      userId: 'user-1',
    );

    final ops = await db.syncOperationDao.getPending();
    final taskOp = ops.singleWhere((op) => op.entityType == 'shared_task');
    expect(taskOp.operation, 'create');
    expect(jsonDecode(taskOp.payloadJson)['id'], created.id);
    expect(jsonDecode(taskOp.payloadJson)['created_by_display_name'], '张三');
    final eventOp =
        ops.singleWhere((op) => op.entityType == 'shared_task_update_event');
    expect(
      jsonDecode(eventOp.payloadJson)['changed_fields'],
      ['created'],
    );
    expect(
        (await repository.getVisible(userId: 'user-1')).single.postedBy, '张三');
  });

  test('shared task persistence rejects contradictory assignment states',
      () async {
    final spaceRepository = SpaceRepository(db);
    final repository = SharedTaskRepository(db);
    final space = await spaceRepository.create(
      Space(
        id: 'responsibility-space',
        name: '项目小组',
        type: 'group',
        ownerId: 'user-1',
      ),
    );
    final task = await repository.create(
      SharedTask(
        id: '',
        title: '准备项目评审',
        spaceId: space.id,
        dueAt: DateTime(2026, 6, 8, 18),
        createdBy: 'user-1',
      ),
      userId: 'user-1',
    );
    await db.syncOperationDao.clearAll();

    await expectLater(
      repository.update(
        task.copyWith(status: SharedTaskStatus.inProgress),
        userId: 'user-1',
      ),
      throwsA(isA<ArgumentError>()),
    );
    await expectLater(
      repository.update(
        task.copyWith(assigneeId: 'user-1'),
        userId: 'user-1',
      ),
      throwsA(isA<ArgumentError>()),
    );

    expect(
      localSharedTaskToModel((await db.sharedTaskDao.getById(task.id))!).status,
      SharedTaskStatus.open,
    );
    expect(await db.syncOperationDao.getPending(), isEmpty);

    final completed = await repository.update(
      task.copyWith(status: SharedTaskStatus.completed),
      userId: 'user-1',
    );
    expect(completed.status, SharedTaskStatus.completed);
    expect(completed.assigneeId, equals(null));
  });

  test('assigned task status is stored and queued in one sync payload',
      () async {
    final spaceRepository = SpaceRepository(db);
    final repository = SharedTaskRepository(db);
    final space = await spaceRepository.create(
      Space(
        id: 'assigned-task-space',
        name: '项目小组',
        type: 'group',
        ownerId: 'owner-1',
      ),
    );
    await spaceRepository.saveJoinedMember(
      id: 'member-row-1',
      spaceId: space.id,
      userId: 'member-1',
      role: 'member',
      joinedAt: DateTime(2026, 6, 1),
    );
    final task = await repository.create(
      SharedTask(
        id: '',
        title: '准备项目评审',
        spaceId: space.id,
        dueAt: DateTime(2026, 6, 8, 18),
        createdBy: 'owner-1',
      ),
      userId: 'owner-1',
    );
    await db.syncOperationDao.clearAll();

    final updated = await repository.update(
      task.copyWith(
        assigneeId: 'member-1',
        status: SharedTaskStatus.inProgress,
      ),
      userId: 'owner-1',
    );

    expect(updated.assigneeId, 'member-1');
    expect(updated.status, SharedTaskStatus.inProgress);
    final stored = localSharedTaskToModel(
      (await db.sharedTaskDao.getById(task.id))!,
    );
    expect(stored.assigneeId, 'member-1');
    expect(stored.status, SharedTaskStatus.inProgress);

    final ops = await db.syncOperationDao.getPending();
    final taskOp = ops.singleWhere((op) => op.entityType == 'shared_task');
    final taskPayload = jsonDecode(taskOp.payloadJson) as Map<String, dynamic>;
    expect(taskPayload['assignee_id'], 'member-1');
    expect(taskPayload['status'], 'in_progress');

    final eventOp =
        ops.singleWhere((op) => op.entityType == 'shared_task_update_event');
    final eventPayload =
        jsonDecode(eventOp.payloadJson) as Map<String, dynamic>;
    expect(
      eventPayload['changed_fields'],
      containsAll(['assignee_id', 'status']),
    );
  });

  test('member can claim, pull, and complete a shared task end to end',
      () async {
    final spaceRepository = SpaceRepository(db);
    final sharedTaskRepository = SharedTaskRepository(db);
    final taskRepository = TaskRepository(db);
    final space = await spaceRepository.create(
      Space(
        id: 'shared-task-lifecycle-space',
        name: '项目小组',
        type: 'group',
        ownerId: 'owner-1',
      ),
    );
    await spaceRepository.saveJoinedMember(
      id: 'member-row-lifecycle',
      spaceId: space.id,
      userId: 'member-1',
      role: 'member',
      joinedAt: DateTime(2026, 6, 1),
    );
    final published = await sharedTaskRepository.create(
      SharedTask(
        id: '',
        title: '准备项目评审',
        spaceId: space.id,
        dueAt: DateTime(2026, 6, 8, 18),
        createdBy: 'owner-1',
      ),
      userId: 'owner-1',
    );
    await db.syncOperationDao.clearAll();

    final claimed = await sharedTaskRepository.claimTask(
      published,
      userId: 'member-1',
    );
    final personalTask = await sharedTaskRepository.pullToTodo(
      claimed,
      userId: 'member-1',
    );
    final completedPersonalTask = await taskRepository.update(
      personalTask.copyWith(
        isCompleted: true,
        status: TaskStatus.completed,
        completedAt: DateTime(2026, 6, 8, 17),
      ),
    );
    await sharedTaskRepository.recordCompletion(
      sharedTaskId: published.id,
      userId: 'member-1',
    );

    final savedSharedTask = localSharedTaskToModel(
      (await db.sharedTaskDao.getById(published.id))!,
    );
    final savedPersonalTask = await taskRepository.getById(personalTask.id);
    final receipt =
        (await db.sharedTaskDao.getReceiptsByUser('member-1')).single;
    expect(savedSharedTask.assigneeId, 'member-1');
    expect(savedSharedTask.status, SharedTaskStatus.completed);
    expect(completedPersonalTask.isCompleted, isTrue);
    expect(savedPersonalTask?.isCompleted, isTrue);
    expect(personalTask.sharedTaskId, published.id);
    expect(receipt.sharedTaskId, published.id);
    expect(receipt.status, 'pulled');

    final ops = await db.syncOperationDao.getPending();
    final sharedTaskOp =
        ops.singleWhere((op) => op.entityType == 'shared_task');
    final sharedTaskPayload =
        jsonDecode(sharedTaskOp.payloadJson) as Map<String, dynamic>;
    expect(sharedTaskPayload['assignee_id'], 'member-1');
    expect(sharedTaskPayload['status'], 'completed');
    final eventPayloads = ops
        .where((op) => op.entityType == 'shared_task_update_event')
        .map((op) => jsonDecode(op.payloadJson) as Map<String, dynamic>)
        .toList();
    expect(
      eventPayloads.any(
        (payload) =>
            (payload['changed_fields'] as List).contains('assignee_id') &&
            (payload['changed_fields'] as List).contains('status'),
      ),
      isTrue,
    );
    expect(
      eventPayloads.any(
        (payload) =>
            (payload['changed_fields'] as List).length == 1 &&
            (payload['changed_fields'] as List).single == 'status',
      ),
      isTrue,
    );
  });

  test('class members cannot publish shared tasks unless owner or admin',
      () async {
    final spaceRepository = SpaceRepository(db);
    final repository = SharedTaskRepository(db);
    final space = await spaceRepository.create(
      Space(
        id: 'class-1',
        name: '高数班',
        type: 'class',
        ownerId: 'owner-1',
      ),
    );
    await spaceRepository.saveJoinedMember(
      id: 'member-1',
      spaceId: space.id,
      userId: 'user-1',
      role: 'member',
      joinedAt: DateTime(2026, 6, 1),
    );
    await db.syncOperationDao.clearAll();

    expect(
      () => repository.create(
        SharedTask(
          id: '',
          title: '交实验报告',
          spaceId: space.id,
          dueAt: DateTime(2026, 6, 8, 18),
          createdBy: 'user-1',
        ),
        userId: 'user-1',
      ),
      throwsA(isA<SharedTaskPermissionException>()),
    );

    final tasks = await db.sharedTaskDao.getAll();
    final ops = await db.syncOperationDao.getPending();
    expect(tasks, isEmpty);
    expect(ops, isEmpty);
  });

  test('group members can publish shared tasks', () async {
    final spaceRepository = SpaceRepository(db);
    final repository = SharedTaskRepository(db);
    final space = await spaceRepository.create(
      Space(
        id: 'group-1',
        name: '项目小组',
        type: 'group',
        ownerId: 'owner-1',
      ),
    );
    await spaceRepository.saveJoinedMember(
      id: 'member-1',
      spaceId: space.id,
      userId: 'user-1',
      role: 'member',
      joinedAt: DateTime(2026, 6, 1),
    );
    await db.syncOperationDao.clearAll();

    await repository.create(
      SharedTask(
        id: '',
        title: '整理资料',
        spaceId: space.id,
        dueAt: DateTime(2026, 6, 8, 18),
        createdBy: 'user-1',
      ),
      userId: 'user-1',
    );

    final ops = await db.syncOperationDao.getPending();
    expect(ops.where((op) => op.entityType == 'shared_task'), hasLength(1));
    expect(
      ops.where((op) => op.entityType == 'shared_task_update_event'),
      hasLength(1),
    );
  });

  test('pending join requests cannot publish or read shared tasks', () async {
    final spaceRepository = SpaceRepository(db);
    final taskRepository = SharedTaskRepository(db);
    final space = await spaceRepository.create(
      Space(
        id: 'pending-space',
        name: '项目小组',
        type: 'group',
        ownerId: 'owner-1',
      ),
    );
    await taskRepository.create(
      SharedTask(
        id: 'shared-pending-hidden',
        title: '内部任务',
        spaceId: space.id,
        dueAt: DateTime(2026, 6, 8, 18),
        createdBy: 'owner-1',
      ),
      userId: 'owner-1',
    );
    await db.syncOperationDao.clearAll();

    final request = await spaceRepository.requestJoin(
      spaceId: space.id,
      userId: 'user-1',
      displayName: 'Theo',
    );

    expect(request.status, SpaceMemberStatus.pending);
    expect(request.displayName, 'Theo');
    expect(
      await taskRepository.canPublish(spaceId: space.id, userId: 'user-1'),
      isFalse,
    );
    expect(await taskRepository.getVisible(userId: 'user-1'), isEmpty);
    final ops = await db.syncOperationDao.getPending();
    expect(ops.single.entityType, 'space_member');
    expect(jsonDecode(ops.single.payloadJson)['status'], 'pending');
  });

  test('owner and admin can approve requests and remove plain members',
      () async {
    final spaceRepository = SpaceRepository(db);
    final space = await spaceRepository.create(
      Space(
        id: 'approval-space',
        name: '项目小组',
        type: 'group',
        ownerId: 'owner-1',
      ),
    );
    await spaceRepository.requestJoin(
      spaceId: space.id,
      userId: 'user-1',
      displayName: '成员',
    );

    final approved = await spaceRepository.approveMember(
      spaceId: space.id,
      userId: 'user-1',
      actorUserId: 'owner-1',
    );

    expect(approved.status, SpaceMemberStatus.active);
    expect(approved.approvedBy, 'owner-1');

    await spaceRepository.setRole(
      spaceId: space.id,
      userId: 'user-1',
      role: SpaceMemberRole.admin,
      actorUserId: 'owner-1',
    );
    await spaceRepository.requestJoin(
      spaceId: space.id,
      userId: 'user-2',
      displayName: '普通成员',
    );
    await spaceRepository.approveMember(
      spaceId: space.id,
      userId: 'user-2',
      actorUserId: 'user-1',
    );

    final removed = await spaceRepository.removeMember(
      spaceId: space.id,
      userId: 'user-2',
      actorUserId: 'user-1',
    );

    expect(removed.status, SpaceMemberStatus.removed);
    expect(removed.removedBy, 'user-1');
  });

  test('admins cannot promote admins or remove admins and owners', () async {
    final spaceRepository = SpaceRepository(db);
    final space = await spaceRepository.create(
      Space(
        id: 'admin-limit-space',
        name: '项目小组',
        type: 'group',
        ownerId: 'owner-1',
      ),
    );
    await spaceRepository.saveJoinedMember(
      id: 'admin-1',
      spaceId: space.id,
      userId: 'admin-1',
      role: 'admin',
      status: 'active',
      joinedAt: DateTime(2026, 6, 1),
    );
    await spaceRepository.saveJoinedMember(
      id: 'admin-2',
      spaceId: space.id,
      userId: 'admin-2',
      role: 'admin',
      status: 'active',
      joinedAt: DateTime(2026, 6, 1),
    );

    expect(
      () => spaceRepository.setRole(
        spaceId: space.id,
        userId: 'admin-2',
        role: SpaceMemberRole.member,
        actorUserId: 'admin-1',
      ),
      throwsA(isA<SpaceMemberPermissionException>()),
    );
    expect(
      () => spaceRepository.removeMember(
        spaceId: space.id,
        userId: 'admin-2',
        actorUserId: 'admin-1',
      ),
      throwsA(isA<SpaceMemberPermissionException>()),
    );
    expect(
      () => spaceRepository.removeMember(
        spaceId: space.id,
        userId: 'owner-1',
        actorUserId: 'admin-1',
      ),
      throwsA(isA<SpaceMemberPermissionException>()),
    );
  });

  test('owner can transfer ownership to an active member', () async {
    final spaceRepository = SpaceRepository(db);
    final space = await spaceRepository.create(
      Space(
        id: 'transfer-space',
        name: '项目小组',
        type: 'group',
        ownerId: 'owner-1',
      ),
    );
    await spaceRepository.saveJoinedMember(
      id: 'member-1',
      spaceId: space.id,
      userId: 'member-1',
      role: 'member',
      status: 'active',
      joinedAt: DateTime(2026, 6, 1),
    );
    await db.syncOperationDao.clearAll();

    final transferred = await spaceRepository.transferOwnership(
      spaceId: space.id,
      newOwnerUserId: 'member-1',
      actorUserId: 'owner-1',
    );

    expect(transferred.ownerId, 'member-1');
    final oldOwner = await db.spaceDao.getMemberBySpaceAndUser(
      spaceId: space.id,
      userId: 'owner-1',
    );
    final newOwner = await db.spaceDao.getMemberBySpaceAndUser(
      spaceId: space.id,
      userId: 'member-1',
    );
    expect(oldOwner?.role, 'admin');
    expect(newOwner?.role, 'owner');
    final ops = await db.syncOperationDao.getPending();
    expect(
      ops.map((op) => op.entityType),
      containsAll(['space_owner_transfer', 'space_member']),
    );
  });

  test('class shared task can be managed by admin or creator only', () async {
    final spaceRepository = SpaceRepository(db);
    final repository = SharedTaskRepository(db);
    final space = await spaceRepository.create(
      Space(
        id: 'class-1',
        name: '高数班',
        type: 'class',
        ownerId: 'owner-1',
      ),
    );
    await spaceRepository.saveJoinedMember(
      id: 'admin-1',
      spaceId: space.id,
      userId: 'admin-1',
      role: 'admin',
      joinedAt: DateTime(2026, 6, 1),
    );
    await spaceRepository.saveJoinedMember(
      id: 'member-1',
      spaceId: space.id,
      userId: 'member-1',
      role: 'member',
      joinedAt: DateTime(2026, 6, 1),
    );
    final task = SharedTask(
      id: 'shared-1',
      title: '阅读论文',
      spaceId: space.id,
      dueAt: DateTime(2026, 6, 8, 18),
      createdBy: 'creator-1',
    );

    expect(
      await repository.canManage(task: task, userId: 'admin-1'),
      isTrue,
    );
    expect(
      await repository.canManage(task: task, userId: 'creator-1'),
      isTrue,
    );
    expect(
      await repository.canManage(task: task, userId: 'member-1'),
      isFalse,
    );
  });

  test('group shared task can be managed by admin or creator only', () async {
    final spaceRepository = SpaceRepository(db);
    final repository = SharedTaskRepository(db);
    final space = await spaceRepository.create(
      Space(
        id: 'group-1',
        name: '项目小组',
        type: 'group',
        ownerId: 'owner-1',
      ),
    );
    await spaceRepository.saveJoinedMember(
      id: 'admin-1',
      spaceId: space.id,
      userId: 'admin-1',
      role: 'admin',
      joinedAt: DateTime(2026, 6, 1),
    );
    await spaceRepository.saveJoinedMember(
      id: 'member-1',
      spaceId: space.id,
      userId: 'member-1',
      role: 'member',
      joinedAt: DateTime(2026, 6, 1),
    );
    final task = SharedTask(
      id: 'shared-group-1',
      title: '整理汇报',
      spaceId: space.id,
      dueAt: DateTime(2026, 6, 8, 18),
      createdBy: 'creator-1',
    );

    expect(await repository.canManage(task: task, userId: 'admin-1'), isTrue);
    expect(await repository.canManage(task: task, userId: 'creator-1'), isTrue);
    expect(await repository.canManage(task: task, userId: 'owner-1'), isTrue);
    expect(await repository.canManage(task: task, userId: 'member-1'), isFalse);
  });

  test('space member count is aggregated from local members', () async {
    final repository = SpaceRepository(db);

    final created = await repository.create(
      Space(
        id: 'space-1',
        name: '高数班',
        type: 'class',
        ownerId: 'owner-1',
      ),
    );
    await repository.saveJoinedMember(
      id: 'member-2',
      spaceId: created.id,
      userId: 'user-2',
      role: 'member',
      joinedAt: DateTime(2026, 6, 1),
    );

    final saved = await repository.getById(created.id);

    expect(saved?.memberCount, 2);
  });

  test('space owner counts as a member even before members are cached',
      () async {
    final repository = SpaceRepository(db);

    await repository.saveJoinedSpace(
      Space(
        id: 'space-1',
        name: 'theo',
        type: 'group',
        ownerId: 'owner-1',
      ),
    );

    final saved = await repository.getById('space-1');

    expect(saved?.memberCount, 1);
  });

  test('spaces stream emits remote-pulled local spaces and member changes',
      () async {
    final repository = SpaceRepository(db);
    final emissions = <List<Space>>[];
    final sub = repository.watchAll().listen(emissions.add);
    addTearDown(sub.cancel);

    await pumpEventQueue();
    expect(emissions.single, isEmpty);

    await db.spaceDao.insert(
      spaceToCompanion(
        Space(
          id: 'remote-space',
          name: '远程小组',
          type: 'group',
          ownerId: 'owner-1',
        ),
      ),
    );
    await repository.saveJoinedMember(
      id: 'member-1',
      spaceId: 'remote-space',
      userId: 'owner-1',
      role: 'owner',
      joinedAt: DateTime(2026, 6, 1),
    );
    await pumpEventQueue();

    expect(emissions.last.single.name, '远程小组');
    expect(emissions.last.single.memberCount, 1);

    await repository.saveJoinedMember(
      id: 'member-2',
      spaceId: 'remote-space',
      userId: 'user-2',
      role: 'member',
      joinedAt: DateTime(2026, 6, 1),
    );
    await pumpEventQueue();

    expect(emissions.last.single.memberCount, 2);
  });

  test('visible shared task stream reacts to tasks and receipts', () async {
    final repository = SharedTaskRepository(db);
    final spaceRepository = SpaceRepository(db);
    final emissions = <List<SharedTask>>[];
    final sub = repository.watchVisible(userId: 'user-1').listen(emissions.add);
    addTearDown(sub.cancel);

    await pumpEventQueue();
    expect(emissions.single, isEmpty);

    await spaceRepository.saveJoinedSpace(
      Space(
        id: 'space-1',
        name: '远程小组',
        type: 'group',
        ownerId: 'owner-1',
      ),
    );
    await spaceRepository.saveJoinedMember(
      id: 'member-user-1',
      spaceId: 'space-1',
      userId: 'user-1',
      role: 'member',
      joinedAt: DateTime(2026, 6, 1),
    );
    await db.sharedTaskDao.insert(
      sharedTaskToCompanion(
        SharedTask(
          id: 'remote-shared',
          title: '远程协同任务',
          spaceId: 'space-1',
          dueAt: DateTime(2026, 6, 8, 18),
          createdBy: 'owner-1',
          postedBy: '张三',
        ),
      ),
    );
    await pumpEventQueue();

    expect(emissions.last.single.title, '远程协同任务');

    await db.sharedTaskDao.insertReceipt(
      LocalSharedTaskReceiptsCompanion.insert(
        id: 'receipt-1',
        sharedTaskId: 'remote-shared',
        userId: 'user-1',
        status: const Value('ignored'),
      ),
    );
    await pumpEventQueue();

    expect(emissions.last, isEmpty);
  });

  test('receipts upsert locally and merge into one pending sync op', () async {
    final spaceRepository = SpaceRepository(db);
    final repository = SharedTaskRepository(db);
    final space = await spaceRepository.create(
      Space(
        id: 'space-1',
        name: '高数班',
        type: 'class',
        ownerId: 'owner-1',
      ),
    );
    final task = await repository.create(
      SharedTask(
        id: 'shared-1',
        title: '复习线代',
        spaceId: space.id,
        dueAt: DateTime(2026, 6, 8, 18),
        createdBy: 'owner-1',
      ),
      userId: 'owner-1',
    );
    await spaceRepository.saveJoinedMember(
      id: 'member-user-1',
      spaceId: space.id,
      userId: 'user-1',
      role: 'member',
      joinedAt: DateTime(2026, 6, 1),
    );
    await db.syncOperationDao.clearAll();

    await repository.ignoreTask(task, userId: 'user-1');
    await repository.ignoreTask(task, userId: 'user-1');

    final receipts = await db.sharedTaskDao.getReceiptsByUser('user-1');
    expect(receipts, hasLength(1));
    expect(receipts.single.status, 'ignored');

    final ops = await db.syncOperationDao.getPending();
    expect(
      ops.where((op) => op.entityType == 'shared_task_receipt'),
      hasLength(1),
    );
    final receiptOp =
        ops.singleWhere((op) => op.entityType == 'shared_task_receipt');
    expect(jsonDecode(receiptOp.payloadJson)['status'], 'ignored');
    final updateEvents =
        ops.where((op) => op.entityType == 'shared_task_update_event');
    expect(updateEvents, hasLength(1));
    expect(
      jsonDecode(updateEvents.single.payloadJson)['changed_fields'],
      ['ignored'],
    );
  });

  test('ignored shared tasks stay stored and can be restored', () async {
    final spaceRepository = SpaceRepository(db);
    final repository = SharedTaskRepository(db);
    final space = await spaceRepository.create(
      Space(
        id: 'space-1',
        name: '高数班',
        type: 'class',
        ownerId: 'owner-1',
      ),
    );
    final task = await repository.create(
      SharedTask(
        id: 'shared-restore',
        title: '找回实验报告',
        spaceId: space.id,
        dueAt: DateTime(2026, 6, 8, 18),
        createdBy: 'owner-1',
      ),
      userId: 'owner-1',
    );
    await spaceRepository.saveJoinedMember(
      id: 'member-user-restore',
      spaceId: space.id,
      userId: 'user-1',
      role: 'member',
      joinedAt: DateTime(2026, 6, 1),
    );
    await db.syncOperationDao.clearAll();

    await repository.ignoreTask(task, userId: 'user-1');

    expect(await repository.getVisible(userId: 'user-1'), isEmpty);
    expect(
      (await repository.getIgnored(userId: 'user-1')).single.id,
      task.id,
    );
    expect((await db.sharedTaskDao.getAll()).single.id, task.id);

    await repository.restoreIgnoredTask(task, userId: 'user-1');

    expect(
      (await repository.getVisible(userId: 'user-1')).single.id,
      task.id,
    );
    expect(await repository.getIgnored(userId: 'user-1'), isEmpty);
    final receipt = (await db.sharedTaskDao.getReceiptsByUser('user-1')).single;
    expect(receipt.status, 'pending');
  });

  test('pulling a shared task creates a synced personal task and receipt',
      () async {
    final spaceRepository = SpaceRepository(db);
    final repository = SharedTaskRepository(db);
    final space = await spaceRepository.create(
      Space(
        id: 'space-1',
        name: '高数班',
        type: 'class',
        ownerId: 'owner-1',
      ),
    );
    final task = await repository.create(
      SharedTask(
        id: 'shared-1',
        title: '阅读论文',
        spaceId: space.id,
        spaceName: '高数班',
        dueAt: DateTime(2026, 6, 8, 18),
        createdBy: 'owner-1',
      ),
      userId: 'owner-1',
    );
    await db.syncOperationDao.clearAll();

    final personalTask = await repository.pullToTodo(task, userId: 'user-1');

    final ops = await db.syncOperationDao.getPending();
    expect(
      ops.map((op) => op.entityType),
      ['task', 'shared_task_receipt', 'shared_task_update_event'],
    );
    expect(personalTask.sharedTaskId, task.id);
    expect(personalTask.courseName, '高数班');
  });
}
