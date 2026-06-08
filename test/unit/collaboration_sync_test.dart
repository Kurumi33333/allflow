import 'dart:convert';

import 'package:allflow/core/mappers/shared_task_mapper.dart';
import 'package:allflow/core/mappers/space_mapper.dart';
import 'package:allflow/data/local/app_database.dart';
import 'package:allflow/features/spaces/data/shared_task_repository.dart';
import 'package:allflow/features/spaces/data/space_repository.dart';
import 'package:allflow/models/shared_task.dart';
import 'package:allflow/models/space.dart';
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
    );

    expect(created.id, isNotEmpty);
    expect(created.inviteCode, isNotEmpty);
    expect(created.memberCount, 1);

    final members = await db.spaceDao.getMembersBySpaceId(created.id);
    expect(members, hasLength(1));
    expect(members.single.userId, 'user-1');
    expect(members.single.role, 'owner');

    final ops = await db.syncOperationDao.getPending();
    expect(ops.map((op) => op.entityType), ['space', 'space_member']);
    expect(ops.map((op) => op.operation), ['create', 'create']);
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
    expect(ops, hasLength(1));
    expect(ops.single.entityType, 'shared_task');
    expect(ops.single.operation, 'create');
    expect(jsonDecode(ops.single.payloadJson)['id'], created.id);
    expect(jsonDecode(ops.single.payloadJson)['created_by_display_name'], '张三');
    expect(
        (await repository.getVisible(userId: 'user-1')).single.postedBy, '张三');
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
    expect(ops.single.entityType, 'shared_task');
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
    final emissions = <List<SharedTask>>[];
    final sub = repository.watchVisible(userId: 'user-1').listen(emissions.add);
    addTearDown(sub.cancel);

    await pumpEventQueue();
    expect(emissions.single, isEmpty);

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
    await db.syncOperationDao.clearAll();

    await repository.ignoreTask(task, userId: 'user-1');
    await repository.ignoreTask(task, userId: 'user-1');

    final receipts = await db.sharedTaskDao.getReceiptsByUser('user-1');
    expect(receipts, hasLength(1));
    expect(receipts.single.status, 'ignored');

    final ops = await db.syncOperationDao.getPending();
    expect(ops, hasLength(1));
    expect(ops.single.entityType, 'shared_task_receipt');
    expect(jsonDecode(ops.single.payloadJson)['status'], 'ignored');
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
        dueAt: DateTime(2026, 6, 8, 18),
        createdBy: 'owner-1',
      ),
      userId: 'owner-1',
    );
    await db.syncOperationDao.clearAll();

    final personalTask = await repository.pullToTodo(task, userId: 'user-1');

    final ops = await db.syncOperationDao.getPending();
    expect(ops.map((op) => op.entityType), ['task', 'shared_task_receipt']);
    expect(personalTask.sharedTaskId, task.id);
  });
}
