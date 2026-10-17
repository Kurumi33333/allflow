import 'dart:convert';

import 'package:allflow/data/local/app_database.dart';
import 'package:allflow/data/remote/supabase_course_client.dart';
import 'package:allflow/data/remote/supabase_shared_task_client.dart';
import 'package:allflow/data/remote/supabase_space_client.dart';
import 'package:allflow/data/remote/supabase_space_task_template_client.dart';
import 'package:allflow/data/remote/supabase_task_crud_client.dart';
import 'package:allflow/data/sync/sync_cursor_store.dart';
import 'package:allflow/data/sync/sync_engine.dart';
import 'package:allflow/data/sync/sync_scheduler.dart';
import 'package:allflow/features/spaces/presentation/widgets/spaces_page_actions.dart';
import 'package:allflow/features/tasks/data/task_repository.dart';
import 'package:allflow/models/task.dart';
import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  late AppDatabase db;
  late SharedPreferences prefs;

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    prefs = await SharedPreferences.getInstance();
    db = AppDatabase.forTesting(NativeDatabase.memory());
  });

  tearDown(() async {
    await db.close();
  });

  test('incremental pull uses persisted cursors and advances them on success',
      () async {
    final taskClient = _FakeTaskCrudClient([
      {
        'id': 'task-1',
        'user_id': 'user-1',
        'title': '线代作业',
        'due_at': '2026-06-02T18:00:00.000Z',
        'course_id': null,
        'is_important': false,
        'status': 'pending',
        'completed_at': null,
        'note': null,
        'source_id': null,
        'shared_task_id': null,
        'space_id': null,
        'deleted_at': null,
        'created_at': '2026-06-01T10:00:00.000Z',
        'updated_at': '2026-06-02T10:30:00.000Z',
      },
    ]);
    final courseClient = _FakeCourseClient(const []);
    final store = SyncCursorStore(prefs);
    await store.writeCursor(
      userId: 'user-1',
      entityType: 'task',
      value: DateTime.parse('2026-06-01T00:00:00.000Z'),
    );
    await store.writeCursor(
      userId: 'user-1',
      entityType: 'course',
      value: DateTime.parse('2026-06-01T00:00:00.000Z'),
    );

    final engine = SyncEngine(
      db: db,
      supabase: null,
      taskClient: taskClient,
      courseClient: courseClient,
      sharedTaskClient: _FakeSharedTaskClient(),
      spaceClient: _FakeSpaceSyncClient(),
      cursorStore: store,
      currentUserIdProvider: () => 'user-1',
    );

    await engine.pullFromRemote();

    expect(
      taskClient.lastSince,
      DateTime.parse('2026-06-01T00:00:00.000Z'),
    );
    expect(
      courseClient.lastSince,
      DateTime.parse('2026-06-01T00:00:00.000Z'),
    );
    expect(
      store.readCursor(userId: 'user-1', entityType: 'task'),
      DateTime.parse('2026-06-02T10:30:00.000Z'),
    );
  });

  test('first pull without cursor falls back to full sync epoch', () async {
    final taskClient = _FakeTaskCrudClient(const []);
    final courseClient = _FakeCourseClient(const []);
    final engine = SyncEngine(
      db: db,
      supabase: null,
      taskClient: taskClient,
      courseClient: courseClient,
      sharedTaskClient: _FakeSharedTaskClient(),
      spaceClient: _FakeSpaceSyncClient(),
      cursorStore: SyncCursorStore(prefs),
      currentUserIdProvider: () => 'user-1',
    );

    await engine.pullFromRemote();

    expect(
      taskClient.lastSince,
      DateTime.fromMillisecondsSinceEpoch(0),
    );
    expect(
      courseClient.lastSince,
      DateTime.fromMillisecondsSinceEpoch(0),
    );
  });

  test('pull stores remote task dueAt as local time', () async {
    final taskClient = _FakeTaskCrudClient([
      {
        'id': 'task-local-time',
        'user_id': 'user-1',
        'title': '答辩',
        'due_at': '2026-06-09T05:30:00.000Z',
        'course_id': null,
        'is_important': false,
        'status': 'pending',
        'completed_at': null,
        'note': null,
        'source_id': null,
        'shared_task_id': null,
        'space_id': null,
        'deleted_at': null,
        'created_at': '2026-06-09T01:00:00.000Z',
        'updated_at': '2026-06-09T01:00:00.000Z',
      },
    ]);
    final engine = SyncEngine(
      db: db,
      supabase: null,
      taskClient: taskClient,
      courseClient: _FakeCourseClient(const []),
      sharedTaskClient: _FakeSharedTaskClient(),
      spaceClient: _FakeSpaceSyncClient(),
      cursorStore: SyncCursorStore(prefs),
      currentUserIdProvider: () => 'user-1',
    );

    await engine.pullFromRemote();

    final pulled = await db.taskDao.getById('task-local-time');
    // 05:30Z is stored as the same instant in the host time zone.
    final expectedLocal = DateTime.utc(2026, 6, 9, 5, 30).toLocal();
    expect(pulled?.dueAt.isUtc, isFalse);
    expect(pulled?.dueAt, expectedLocal);
    expect(pulled?.dueAt.hour, expectedLocal.hour);
    expect(pulled?.dueAt.minute, expectedLocal.minute);
  });

  test('pull stores remote task recurrence rule', () async {
    final taskClient = _FakeTaskCrudClient([
      {
        'id': 'task-recurring-remote',
        'user_id': 'user-1',
        'title': '每周复习',
        'due_at': '2026-06-09T05:30:00.000Z',
        'course_id': null,
        'is_important': false,
        'status': 'pending',
        'completed_at': null,
        'note': null,
        'source_id': null,
        'shared_task_id': null,
        'space_id': null,
        'recurrence_rule': {
          'type': 'weekly',
          'interval': 1,
          'unit': 'week',
        },
        'recurrence_source_task_id': null,
        'deleted_at': null,
        'created_at': '2026-06-09T01:00:00.000Z',
        'updated_at': '2026-06-09T01:00:00.000Z',
      },
    ]);
    final engine = SyncEngine(
      db: db,
      supabase: null,
      taskClient: taskClient,
      courseClient: _FakeCourseClient(const []),
      sharedTaskClient: _FakeSharedTaskClient(),
      spaceClient: _FakeSpaceSyncClient(),
      cursorStore: SyncCursorStore(prefs),
      currentUserIdProvider: () => 'user-1',
    );

    await engine.pullFromRemote();

    final pulled = await db.taskDao.getById('task-recurring-remote');
    expect(pulled?.recurrenceRule, contains('"type":"weekly"'));
  });

  test('pull stores remote task checklist items', () async {
    final taskClient = _FakeTaskCrudClient([
      {
        'id': 'task-checklist-remote',
        'user_id': 'user-1',
        'title': '准备答辩',
        'due_at': '2026-06-09T05:30:00.000Z',
        'course_id': null,
        'is_important': false,
        'status': 'pending',
        'completed_at': null,
        'note': null,
        'source_id': null,
        'shared_task_id': null,
        'space_id': null,
        'checklist_items': [
          {'id': 'step-1', 'title': '整理资料', 'is_completed': true},
          {'id': 'step-2', 'title': '制作演示文稿', 'is_completed': false},
        ],
        'deleted_at': null,
        'created_at': '2026-06-09T01:00:00.000Z',
        'updated_at': '2026-06-09T01:00:00.000Z',
      },
    ]);
    final engine = SyncEngine(
      db: db,
      supabase: null,
      taskClient: taskClient,
      courseClient: _FakeCourseClient(const []),
      sharedTaskClient: _FakeSharedTaskClient(),
      spaceClient: _FakeSpaceSyncClient(),
      cursorStore: SyncCursorStore(prefs),
      currentUserIdProvider: () => 'user-1',
    );

    await engine.pullFromRemote();

    final pulled = await db.taskDao.getById('task-checklist-remote');
    expect(
      jsonDecode(pulled!.checklistItems),
      [
        {'id': 'step-1', 'title': '整理资料', 'is_completed': true},
        {'id': 'step-2', 'title': '制作演示文稿', 'is_completed': false},
      ],
    );
  });

  test('pull hydrates remote task category name from pulled course', () async {
    const courseId = '11111111-1111-5111-8111-111111111111';
    final taskClient = _FakeTaskCrudClient([
      {
        'id': 'task-with-category',
        'user_id': 'user-1',
        'title': '分类同步',
        'due_at': '2026-06-09T05:30:00.000Z',
        'course_id': courseId,
        'is_important': false,
        'status': 'pending',
        'completed_at': null,
        'note': null,
        'source_id': null,
        'shared_task_id': null,
        'space_id': null,
        'deleted_at': null,
        'created_at': '2026-06-09T01:00:00.000Z',
        'updated_at': '2026-06-09T01:00:00.000Z',
      },
    ]);
    final courseClient = _FakeCourseClient([
      {
        'id': courseId,
        'user_id': 'user-1',
        'name': '学习',
        'color': '#3B82F6',
        'deleted_at': null,
        'created_at': '2026-06-09T01:00:00.000Z',
        'updated_at': '2026-06-09T01:00:00.000Z',
      },
    ]);
    final engine = SyncEngine(
      db: db,
      supabase: null,
      taskClient: taskClient,
      courseClient: courseClient,
      sharedTaskClient: _FakeSharedTaskClient(),
      spaceClient: _FakeSpaceSyncClient(),
      cursorStore: SyncCursorStore(prefs),
      currentUserIdProvider: () => 'user-1',
    );

    await engine.pullFromRemote();

    final pulled = await db.taskDao.getById('task-with-category');
    expect(pulled?.courseId, courseId);
    expect(pulled?.courseName, '学习');
  });

  test('pull does not revive task with pending local delete', () async {
    final now = DateTime(2026, 6, 9, 10);
    await db.taskDao.insert(
      LocalTasksCompanion.insert(
        id: 'task-deleted-local',
        userId: 'user-1',
        title: '本地已删',
        dueAt: now,
        deletedAt: Value(now),
        createdAt: now,
        updatedAt: now,
      ),
    );
    await db.syncOperationDao.enqueue(
      SyncOperationsCompanion.insert(
        id: 'delete-op',
        entityType: 'task',
        entityId: 'task-deleted-local',
        operation: 'delete',
        payloadJson: '{"id":"task-deleted-local"}',
        createdAt: now,
        updatedAt: now,
      ),
    );
    final taskClient = _FakeTaskCrudClient([
      {
        'id': 'task-deleted-local',
        'user_id': 'user-1',
        'title': '远端旧任务',
        'due_at': '2026-06-09T05:30:00.000Z',
        'course_id': null,
        'is_important': false,
        'status': 'pending',
        'completed_at': null,
        'note': null,
        'source_id': null,
        'shared_task_id': null,
        'space_id': null,
        'deleted_at': null,
        'created_at': '2026-06-09T01:00:00.000Z',
        'updated_at': '2026-06-09T01:00:00.000Z',
      },
    ]);
    final engine = SyncEngine(
      db: db,
      supabase: null,
      taskClient: taskClient,
      courseClient: _FakeCourseClient(const []),
      sharedTaskClient: _FakeSharedTaskClient(),
      spaceClient: _FakeSpaceSyncClient(),
      cursorStore: SyncCursorStore(prefs),
      currentUserIdProvider: () => 'user-1',
    );

    await engine.pullFromRemote();

    final pulled = await db.taskDao.getById('task-deleted-local');
    expect(pulled?.deletedAt, isNotNull);
    expect(pulled?.title, '本地已删');
  });

  test('task cursor advances even when course pull fails later', () async {
    final taskClient = _FakeTaskCrudClient([
      {
        'id': 'task-1',
        'user_id': 'user-1',
        'title': '数据库实验',
        'due_at': '2026-06-02T18:00:00.000Z',
        'course_id': null,
        'is_important': false,
        'status': 'pending',
        'completed_at': null,
        'note': null,
        'source_id': null,
        'shared_task_id': null,
        'space_id': null,
        'deleted_at': null,
        'created_at': '2026-06-01T10:00:00.000Z',
        'updated_at': '2026-06-02T12:00:00.000Z',
      },
    ]);
    final courseClient = _FakeCourseClient(
      const [],
      shouldThrow: true,
    );
    final store = SyncCursorStore(prefs);
    final engine = SyncEngine(
      db: db,
      supabase: null,
      taskClient: taskClient,
      courseClient: courseClient,
      sharedTaskClient: _FakeSharedTaskClient(),
      spaceClient: _FakeSpaceSyncClient(),
      cursorStore: store,
      currentUserIdProvider: () => 'user-1',
    );

    await expectLater(engine.pullFromRemote(), throwsA(isA<Exception>()));
    expect(
      store.readCursor(userId: 'user-1', entityType: 'task'),
      DateTime.parse('2026-06-02T12:00:00.000Z'),
    );
    expect(
      store.readCursor(userId: 'user-1', entityType: 'course'),
      isNull,
    );
  });

  test('pushIfNeeded skips remote push when queue is empty', () async {
    final taskClient = _FakeTaskCrudClient(const []);
    final engine = SyncEngine(
      db: db,
      supabase: null,
      taskClient: taskClient,
      courseClient: _FakeCourseClient(const []),
      sharedTaskClient: _FakeSharedTaskClient(),
      spaceClient: _FakeSpaceSyncClient(),
      cursorStore: SyncCursorStore(prefs),
      currentUserIdProvider: () => 'user-1',
    );

    await engine.pushIfNeeded();

    expect(taskClient.upsertCount, 0);
    expect(taskClient.softDeleteCount, 0);
  });

  test('sync scheduler skips manual push when internet is unreachable',
      () async {
    final taskClient = _FakeTaskCrudClient(const []);
    await db.syncOperationDao.enqueue(
      SyncOperationsCompanion.insert(
        id: 'op-offline-task',
        entityType: 'task',
        entityId: 'task-offline',
        operation: 'create',
        payloadJson:
            '{"id":"task-offline","user_id":"user-1","title":"离线任务","due_at":"2026-06-09T02:00:00.000Z","course_id":null,"is_important":false,"status":"pending","completed_at":null,"note":null,"source_id":null,"shared_task_id":null,"space_id":null,"deleted_at":null,"created_at":"2026-06-09T01:00:00.000Z","updated_at":"2026-06-09T02:00:00.000Z"}',
        createdAt: DateTime(2026, 6, 9, 10),
        updatedAt: DateTime(2026, 6, 9, 10),
      ),
    );
    final engine = SyncEngine(
      db: db,
      supabase: null,
      taskClient: taskClient,
      courseClient: _FakeCourseClient(const []),
      sharedTaskClient: _FakeSharedTaskClient(),
      spaceClient: _FakeSpaceSyncClient(),
      cursorStore: SyncCursorStore(prefs),
      currentUserIdProvider: () => 'user-1',
    );
    final scheduler = SyncScheduler(
      engine,
      hasInternetAccess: () async => false,
    );

    await scheduler.syncNow();

    expect(taskClient.upsertCount, 0);
    expect(await db.syncOperationDao.getOutstanding(), hasLength(1));
  });

  test('sync scheduler pushes manual sync when internet is reachable',
      () async {
    final taskClient = _FakeTaskCrudClient(const []);
    await db.syncOperationDao.enqueue(
      SyncOperationsCompanion.insert(
        id: 'op-online-task',
        entityType: 'task',
        entityId: 'task-online',
        operation: 'create',
        payloadJson:
            '{"id":"task-online","user_id":"user-1","title":"在线任务","due_at":"2026-06-09T02:00:00.000Z","course_id":null,"is_important":false,"status":"pending","completed_at":null,"note":null,"source_id":null,"shared_task_id":null,"space_id":null,"deleted_at":null,"created_at":"2026-06-09T01:00:00.000Z","updated_at":"2026-06-09T02:00:00.000Z"}',
        createdAt: DateTime(2026, 6, 9, 10),
        updatedAt: DateTime(2026, 6, 9, 10),
      ),
    );
    final engine = SyncEngine(
      db: db,
      supabase: null,
      taskClient: taskClient,
      courseClient: _FakeCourseClient(const []),
      sharedTaskClient: _FakeSharedTaskClient(),
      spaceClient: _FakeSpaceSyncClient(),
      cursorStore: SyncCursorStore(prefs),
      currentUserIdProvider: () => 'user-1',
    );
    final scheduler = SyncScheduler(
      engine,
      hasInternetAccess: () async => true,
    );

    await scheduler.syncNow();

    expect(taskClient.upsertCount, 1);
    expect(await db.syncOperationDao.getOutstanding(), isEmpty);
  });

  test('created task stays queued offline and uploads after connection returns',
      () async {
    final created = await TaskRepository(db).create(
      Task(
        id: 'offline-retry-task',
        userId: 'user-1',
        title: '断网后自动同步',
        dueAt: DateTime(2026, 6, 9, 11),
      ),
    );
    final taskClient = _FakeTaskCrudClient(const []);
    final engine = SyncEngine(
      db: db,
      supabase: null,
      taskClient: taskClient,
      courseClient: _FakeCourseClient(const []),
      sharedTaskClient: _FakeSharedTaskClient(),
      spaceClient: _FakeSpaceSyncClient(),
      cursorStore: SyncCursorStore(prefs),
      currentUserIdProvider: () => 'user-1',
    );
    var isOnline = false;
    final scheduler = SyncScheduler(
      engine,
      hasInternetAccess: () async => isOnline,
    );

    await scheduler.syncNow();

    expect(taskClient.upsertCount, 0);
    expect(await db.syncOperationDao.getOutstanding(), hasLength(1));

    isOnline = true;
    await scheduler.syncNow();

    expect(taskClient.upsertCount, 1);
    expect(taskClient.lastUpsert?['id'], created.id);
    expect(taskClient.lastUpsert?['title'], created.title);
    expect(await db.syncOperationDao.getOutstanding(), isEmpty);
  });

  test('bootstrap cursor detection distinguishes full sync and incremental',
      () async {
    final store = SyncCursorStore(prefs);

    expect(store.hasAnyCursorForUser('user-1'), isFalse);

    await store.writeCursor(
      userId: 'user-1',
      entityType: 'task',
      value: DateTime.parse('2026-06-01T00:00:00.000Z'),
    );

    expect(store.hasAnyCursorForUser('user-1'), isTrue);
  });

  test('repair does not re-enqueue space with completed sync history',
      () async {
    final now = DateTime(2026, 6, 18, 10);
    await db.spaceDao.insert(
      LocalSpacesCompanion.insert(
        id: 'space-synced',
        name: '已同步空间',
        type: 'group',
        createdAt: now,
        updatedAt: now,
      ),
    );
    await db.syncOperationDao.enqueue(
      SyncOperationsCompanion.insert(
        id: 'space-success-op',
        entityType: 'space',
        entityId: 'space-synced',
        operation: 'create',
        payloadJson: '{"id":"space-synced"}',
        createdAt: now,
        updatedAt: now,
      ),
    );
    await db.syncOperationDao.markSuccess('space-success-op');
    final engine = SyncEngine(
      db: db,
      supabase: null,
      taskClient: _FakeTaskCrudClient(const []),
      courseClient: _FakeCourseClient(const []),
      sharedTaskClient: _FakeSharedTaskClient(),
      spaceClient: _FakeSpaceSyncClient(),
      cursorStore: SyncCursorStore(prefs),
      currentUserIdProvider: () => 'user-1',
    );

    await engine.repairUnsyncedSpaces();

    final tracked = await db.syncOperationDao.getByEntityTypes(
      const ['space', 'space_member'],
    );
    expect(tracked, hasLength(1));
    expect(tracked.single.id, 'space-success-op');
    expect(await db.syncOperationDao.getOutstanding(), isEmpty);
  });

  test('repair restores a missing membership for the current space owner',
      () async {
    final now = DateTime(2026, 6, 18, 10);
    await db.spaceDao.insert(
      LocalSpacesCompanion.insert(
        id: 'space-owned',
        name: '我的空间',
        type: 'group',
        ownerId: const Value('user-1'),
        createdAt: now,
        updatedAt: now,
      ),
    );
    final engine = SyncEngine(
      db: db,
      supabase: null,
      taskClient: _FakeTaskCrudClient(const []),
      courseClient: _FakeCourseClient(const []),
      sharedTaskClient: _FakeSharedTaskClient(),
      spaceClient: _FakeSpaceSyncClient(),
      cursorStore: SyncCursorStore(prefs),
      currentUserIdProvider: () => 'user-1',
    );

    await engine.repairUnsyncedSpaces();

    final member = await db.spaceDao.getMemberBySpaceAndUser(
      spaceId: 'space-owned',
      userId: 'user-1',
    );
    expect(member, isNotNull);
    expect(member!.role, 'owner');
    expect(member.status, 'active');
    final memberOps = (await db.syncOperationDao.getOutstanding())
        .where((op) => op.entityType == 'space_member')
        .toList();
    expect(memberOps, hasLength(1));
    expect(memberOps.single.entityId, member.id);
    expect(memberOps.single.payloadJson, contains('"user_id":"user-1"'));
  });

  test('push sends task delete through remote soft delete', () async {
    final now = DateTime(2026, 6, 9, 10);
    final taskClient = _FakeTaskCrudClient(const []);
    await db.syncOperationDao.enqueue(
      SyncOperationsCompanion.insert(
        id: 'op-task-delete',
        entityType: 'task',
        entityId: 'task-1',
        operation: 'delete',
        payloadJson:
            '{"id":"task-1","user_id":"user-1","title":"待删除","due_at":"2026-06-09T02:00:00.000Z","course_id":null,"is_important":false,"status":"pending","completed_at":null,"note":null,"source_id":null,"shared_task_id":null,"space_id":null,"deleted_at":"2026-06-09T02:00:00.000Z","created_at":"2026-06-09T01:00:00.000Z","updated_at":"2026-06-09T02:00:00.000Z"}',
        createdAt: now,
        updatedAt: now,
      ),
    );
    final engine = SyncEngine(
      db: db,
      supabase: null,
      taskClient: taskClient,
      courseClient: _FakeCourseClient(const []),
      sharedTaskClient: _FakeSharedTaskClient(),
      spaceClient: _FakeSpaceSyncClient(),
      cursorStore: SyncCursorStore(prefs),
      currentUserIdProvider: () => 'user-1',
    );

    await engine.push();

    expect(taskClient.softDeleteCount, 1);
    expect(taskClient.lastSoftDeleteId, 'task-1');
    expect(taskClient.lastSoftDeleteAt, isNotNull);
    expect(taskClient.upsertCount, 0);
  });

  test('push rebuilds legacy task delete timestamp from local row', () async {
    final now = DateTime(2026, 6, 9, 10);
    final taskClient = _FakeTaskCrudClient(const []);
    await db.taskDao.insert(
      LocalTasksCompanion.insert(
        id: 'legacy-delete-task',
        userId: 'user-1',
        title: '旧队列删除',
        dueAt: now,
        deletedAt: Value(now),
        createdAt: now,
        updatedAt: now,
      ),
    );
    await db.syncOperationDao.enqueue(
      SyncOperationsCompanion.insert(
        id: 'op-legacy-task-delete',
        entityType: 'task',
        entityId: 'legacy-delete-task',
        operation: 'delete',
        payloadJson: '{"id":"legacy-delete-task"}',
        createdAt: now,
        updatedAt: now,
      ),
    );
    final engine = SyncEngine(
      db: db,
      supabase: null,
      taskClient: taskClient,
      courseClient: _FakeCourseClient(const []),
      sharedTaskClient: _FakeSharedTaskClient(),
      spaceClient: _FakeSpaceSyncClient(),
      cursorStore: SyncCursorStore(prefs),
      currentUserIdProvider: () => 'user-1',
    );

    await engine.push();

    expect(taskClient.softDeleteCount, 1);
    expect(taskClient.lastSoftDeleteId, 'legacy-delete-task');
    expect(taskClient.lastSoftDeleteAt, isNotNull);
    expect(taskClient.upsertCount, 0);
  });

  test('push sends collaboration entities in dependency order', () async {
    final calls = <String>[];
    final now = DateTime(2026, 6, 1, 10);
    await db.syncOperationDao.enqueue(
      SyncOperationsCompanion.insert(
        id: 'op-space',
        entityType: 'space',
        entityId: 'space-1',
        operation: 'create',
        payloadJson: '{"id":"space-1"}',
        createdAt: now,
        updatedAt: now,
      ),
    );
    await db.syncOperationDao.enqueue(
      SyncOperationsCompanion.insert(
        id: 'op-member',
        entityType: 'space_member',
        entityId: 'member-1',
        operation: 'create',
        payloadJson: '{"id":"member-1"}',
        createdAt: now.add(const Duration(seconds: 1)),
        updatedAt: now,
      ),
    );
    await db.syncOperationDao.enqueue(
      SyncOperationsCompanion.insert(
        id: 'op-shared',
        entityType: 'shared_task',
        entityId: 'shared-1',
        operation: 'create',
        payloadJson: '{"id":"shared-1"}',
        createdAt: now.add(const Duration(seconds: 2)),
        updatedAt: now,
      ),
    );
    await db.syncOperationDao.enqueue(
      SyncOperationsCompanion.insert(
        id: 'op-receipt',
        entityType: 'shared_task_receipt',
        entityId: 'receipt-1',
        operation: 'update',
        payloadJson: '{"id":"receipt-1"}',
        createdAt: now.add(const Duration(seconds: 3)),
        updatedAt: now,
      ),
    );
    final engine = SyncEngine(
      db: db,
      supabase: null,
      taskClient: _FakeTaskCrudClient(const []),
      courseClient: _FakeCourseClient(const []),
      sharedTaskClient: _FakeSharedTaskClient(calls: calls),
      spaceClient: _FakeSpaceSyncClient(calls: calls),
      cursorStore: SyncCursorStore(prefs),
      currentUserIdProvider: () => 'user-1',
    );

    await engine.push();

    expect(calls, [
      'space:upsert',
      'space_member:upsert',
      'shared_task:upsert',
      'shared_task_receipt:upsert',
    ]);
  });

  test('push transfers space owner through rpc operation', () async {
    final calls = <String>[];
    final now = DateTime(2026, 6, 1, 10);
    await db.syncOperationDao.enqueue(
      SyncOperationsCompanion.insert(
        id: 'op-transfer-owner',
        entityType: 'space_owner_transfer',
        entityId: 'space-1',
        operation: 'update',
        payloadJson: '{"space_id":"space-1","new_owner_user_id":"member-1"}',
        createdAt: now,
        updatedAt: now,
      ),
    );
    final engine = SyncEngine(
      db: db,
      supabase: null,
      taskClient: _FakeTaskCrudClient(const []),
      courseClient: _FakeCourseClient(const []),
      sharedTaskClient: _FakeSharedTaskClient(calls: calls),
      spaceClient: _FakeSpaceSyncClient(calls: calls),
      cursorStore: SyncCursorStore(prefs),
      currentUserIdProvider: () => 'user-1',
    );

    await engine.push();

    expect(calls, ['space_owner_transfer:space-1:member-1']);
  });

  test('push updates space member preference without member row upsert',
      () async {
    final calls = <String>[];
    final now = DateTime(2026, 6, 1, 10);
    await db.syncOperationDao.enqueue(
      SyncOperationsCompanion.insert(
        id: 'op-member-preference',
        entityType: 'space_member_preference',
        entityId: 'member-1',
        operation: 'update',
        payloadJson:
            '{"space_id":"space-1","user_id":"user-1","pinned_at":"2026-06-01T02:00:00.000Z","updated_at":"2026-06-01T02:00:00.000Z"}',
        createdAt: now,
        updatedAt: now,
      ),
    );
    final engine = SyncEngine(
      db: db,
      supabase: null,
      taskClient: _FakeTaskCrudClient(const []),
      courseClient: _FakeCourseClient(const []),
      sharedTaskClient: _FakeSharedTaskClient(calls: calls),
      spaceClient: _FakeSpaceSyncClient(calls: calls),
      cursorStore: SyncCursorStore(prefs),
      currentUserIdProvider: () => 'user-1',
    );

    await engine.push();

    expect(calls, ['space_member_preference:update']);
  });

  test('pull writes spaces members shared tasks receipts and update events',
      () async {
    final spaceClient = _FakeSpaceSyncClient(
      spaces: [
        {
          'id': 'space-1',
          'name': '高数班',
          'type': 'class',
          'owner_id': 'owner-1',
          'invite_code': 'INVITE001',
          'deleted_at': null,
          'created_at': '2026-06-01T08:00:00.000Z',
          'updated_at': '2026-06-01T09:00:00.000Z',
          'space_members': const [
            {
              'id': 'member-1',
              'space_id': 'space-1',
              'user_id': 'owner-1',
              'role': 'owner',
              'status': 'active',
              'display_name': '群主',
              'avatar_url': 'https://example.com/owner.png',
              'joined_at': '2026-06-01T08:00:00.000Z',
              'updated_at': '2026-06-01T08:30:00.000Z',
              'pinned_at': '2026-06-01T08:40:00.000Z',
            },
          ],
        },
      ],
      members: const [
        {
          'id': 'member-2',
          'space_id': 'space-1',
          'user_id': 'user-1',
          'role': 'member',
          'status': 'pending',
          'display_name': '申请人',
          'avatar_url': null,
          'joined_at': '2026-06-01T10:00:00.000Z',
          'updated_at': '2026-06-01T10:30:00.000Z',
          'pinned_at': null,
        },
      ],
    );
    final sharedTaskClient = _FakeSharedTaskClient(
      sharedTasks: const [
        {
          'id': 'shared-1',
          'space_id': 'space-1',
          'title': '阅读论文',
          'due_at': '2026-06-08T18:00:00.000Z',
          'is_important': false,
          'note': null,
          'source_text': null,
          'source_visible': true,
          'created_by': 'owner-1',
          'created_by_display_name': '张三',
          'updated_by': null,
          'deleted_at': null,
          'created_at': '2026-06-01T11:00:00.000Z',
          'updated_at': '2026-06-01T11:30:00.000Z',
        },
      ],
      receipts: const [
        {
          'id': 'receipt-1',
          'shared_task_id': 'shared-1',
          'user_id': 'user-1',
          'status': 'ignored',
          'personal_task_id': null,
          'pulled_at': null,
          'ignored_at': '2026-06-01T12:00:00.000Z',
        },
      ],
      updateEvents: const [
        {
          'id': 'event-1',
          'shared_task_id': 'shared-1',
          'updated_by': 'owner-1',
          'changed_fields': {'title': true},
          'old_snapshot': null,
          'new_snapshot': {'title': '阅读论文'},
          'created_at': '2026-06-01T12:30:00.000Z',
        },
      ],
    );
    final engine = SyncEngine(
      db: db,
      supabase: null,
      taskClient: _FakeTaskCrudClient(const []),
      courseClient: _FakeCourseClient(const []),
      sharedTaskClient: sharedTaskClient,
      spaceClient: spaceClient,
      cursorStore: SyncCursorStore(prefs),
      currentUserIdProvider: () => 'user-1',
    );

    await engine.pullFromRemote();

    expect((await db.spaceDao.getById('space-1'))?.inviteCode, 'INVITE001');
    final members = await db.spaceDao.getMembersBySpaceId('space-1');
    expect(members, hasLength(2));
    expect(members.firstWhere((m) => m.userId == 'owner-1').displayName, '群主');
    expect(
        members.firstWhere((m) => m.userId == 'owner-1').pinnedAt, isNotNull);
    expect(members.firstWhere((m) => m.userId == 'user-1').status, 'pending');
    expect(
      SyncCursorStore(prefs).readCursor(
        userId: 'user-1',
        entityType: 'space_member',
      ),
      DateTime.parse('2026-06-01T10:30:00.000Z'),
    );
    final pulledSharedTask = (await db.sharedTaskDao.getAll()).single;
    expect(pulledSharedTask.id, 'shared-1');
    expect(pulledSharedTask.postedBy, '张三');
    expect(
      (await db.sharedTaskDao.getReceiptsByUser('user-1')).single.status,
      'ignored',
    );
    final events = await db.customSelect(
      'SELECT id FROM local_shared_task_update_events',
      readsFrom: {db.localSharedTaskUpdateEvents},
    ).get();
    expect(events.single.data['id'], 'event-1');
  });

  test('space join lookup uses invite-code RPC result directly', () async {
    final client = _FakeSpaceClient();

    final row = await resolveJoinSpaceByInviteCode(
      inviteCode: ' invite-001 ',
      client: client,
    );

    expect(client.resolveInviteCodeCount, 1);
    expect(client.lastInviteCode, 'INVITE-001');
    expect(client.fetchByIdCount, 0);
    expect(row?['id'], 'space-1');
    expect(row?['member_count'], 1);
  });

  test('pull applies shared templates and remote deletion tombstones',
      () async {
    final remoteTemplates = _FakeSpaceTaskTemplateClient([
      _spaceTaskTemplateRow(
        updatedAt: '2026-06-01T10:00:00.000Z',
      ),
    ]);
    final engine = _spaceTaskTemplateEngine(db, prefs, remoteTemplates);

    await engine.pullFromRemote(
      since: DateTime.fromMillisecondsSinceEpoch(0),
    );
    expect(
      (await db.spaceTaskTemplateDao.getById('template-1'))?.title,
      '准备周会',
    );

    remoteTemplates.rows = [
      _spaceTaskTemplateRow(
        updatedAt: '2026-06-02T10:00:00.000Z',
        deletedAt: '2026-06-02T10:00:00.000Z',
      ),
    ];
    await engine.pullFromRemote(
      since: DateTime.fromMillisecondsSinceEpoch(0),
    );

    expect(await db.spaceTaskTemplateDao.getById('template-1'), isNull);
  });

  test('push uploads a queued space template operation', () async {
    final remoteTemplates = _FakeSpaceTaskTemplateClient(const []);
    final engine = _spaceTaskTemplateEngine(db, prefs, remoteTemplates);
    final payload = _spaceTaskTemplateRow(
      updatedAt: '2026-06-02T10:00:00.000Z',
    );
    await db.syncOperationDao.enqueue(
      SyncOperationsCompanion.insert(
        id: 'template-op',
        entityType: 'space_task_template',
        entityId: 'template-1',
        operation: 'create',
        payloadJson: jsonEncode(payload),
        createdAt: DateTime.utc(2026, 6, 2, 10),
        updatedAt: DateTime.utc(2026, 6, 2, 10),
      ),
    );

    await engine.push();

    expect(remoteTemplates.upserts.single['id'], 'template-1');
    expect(
      (await db.syncOperationDao.getRecent()).single.status,
      'success',
    );
  });
}

SyncEngine _spaceTaskTemplateEngine(
  AppDatabase db,
  SharedPreferences prefs,
  _FakeSpaceTaskTemplateClient templateClient,
) {
  return SyncEngine(
    db: db,
    supabase: null,
    taskClient: _FakeTaskCrudClient(const []),
    courseClient: _FakeCourseClient(const []),
    sharedTaskClient: _FakeSharedTaskClient(),
    spaceClient: _FakeSpaceSyncClient(),
    spaceTaskTemplateClient: templateClient,
    cursorStore: SyncCursorStore(prefs),
    currentUserIdProvider: () => 'user-1',
  );
}

Map<String, dynamic> _spaceTaskTemplateRow({
  required String updatedAt,
  String? deletedAt,
}) =>
    {
      'id': 'template-1',
      'space_id': 'space-1',
      'created_by': 'user-1',
      'name': '每周例会',
      'title': '准备周会',
      'note': '整理本周进度',
      'is_important': false,
      'days_from_now': 2,
      'hour': 10,
      'minute': 30,
      'deleted_at': deletedAt,
      'created_at': '2026-06-01T09:00:00.000Z',
      'updated_at': updatedAt,
    };

class _FakeTaskCrudClient extends SupabaseTaskCrudClient {
  _FakeTaskCrudClient(this._rows) : super.forTesting();

  final List<Map<String, dynamic>> _rows;
  DateTime? lastSince;
  int upsertCount = 0;
  int softDeleteCount = 0;
  Map<String, dynamic>? lastUpsert;
  String? lastSoftDeleteId;
  DateTime? lastSoftDeleteAt;

  @override
  Future<List<Map<String, dynamic>>> fetchSince(DateTime since) async {
    lastSince = since;
    return _rows;
  }

  @override
  Future<void> upsert(Map<String, dynamic> data) async {
    upsertCount += 1;
    lastUpsert = data;
  }

  @override
  Future<void> softDelete(String id, {DateTime? deletedAt}) async {
    softDeleteCount += 1;
    lastSoftDeleteId = id;
    lastSoftDeleteAt = deletedAt;
  }
}

class _FakeCourseClient extends SupabaseCourseClient {
  _FakeCourseClient(this._rows, {this.shouldThrow = false})
      : super.forTesting();

  final List<Map<String, dynamic>> _rows;
  final bool shouldThrow;
  DateTime? lastSince;

  @override
  Future<List<Map<String, dynamic>>> fetchSince(DateTime since) async {
    lastSince = since;
    if (shouldThrow) {
      throw Exception('course pull failed');
    }
    return _rows;
  }
}

class _FakeSharedTaskClient extends SupabaseSharedTaskClient {
  _FakeSharedTaskClient({
    this.calls,
    this.sharedTasks = const [],
    this.receipts = const [],
    this.updateEvents = const [],
  }) : super.forTesting();

  final List<String>? calls;
  final List<Map<String, dynamic>> sharedTasks;
  final List<Map<String, dynamic>> receipts;
  final List<Map<String, dynamic>> updateEvents;
  DateTime? lastSince;
  DateTime? lastUpdateEventSince;

  @override
  Future<List<Map<String, dynamic>>> fetchSince(DateTime since) async {
    lastSince = since;
    return sharedTasks;
  }

  @override
  Future<List<Map<String, dynamic>>> fetchReceiptsForUser(String userId) async {
    return receipts;
  }

  @override
  Future<List<Map<String, dynamic>>> fetchUpdateEventsSince(
    DateTime since,
  ) async {
    lastUpdateEventSince = since;
    return updateEvents;
  }

  @override
  Future<void> upsert(Map<String, dynamic> data) async {
    calls?.add('shared_task:upsert');
  }

  @override
  Future<void> upsertReceipt(Map<String, dynamic> data) async {
    calls?.add('shared_task_receipt:upsert');
  }

  @override
  Future<void> softDelete(String id) async {
    calls?.add('shared_task:delete');
  }
}

class _FakeSpaceSyncClient extends SupabaseSpaceClient {
  _FakeSpaceSyncClient({
    this.calls,
    this.spaces = const [],
    this.members = const [],
  }) : super.forTesting();

  final List<String>? calls;
  final List<Map<String, dynamic>> spaces;
  final List<Map<String, dynamic>> members;
  DateTime? lastSince;
  DateTime? lastMembersSince;

  @override
  Future<List<Map<String, dynamic>>> fetchSince(DateTime since) async {
    lastSince = since;
    return spaces;
  }

  @override
  Future<List<Map<String, dynamic>>> fetchMembersSince(DateTime since) async {
    lastMembersSince = since;
    return members;
  }

  @override
  Future<void> upsert(Map<String, dynamic> data) async {
    calls?.add('space:upsert');
  }

  @override
  Future<void> upsertMember(Map<String, dynamic> data) async {
    calls?.add('space_member:upsert');
  }

  @override
  Future<void> updateMemberPreferences(Map<String, dynamic> data) async {
    calls?.add('space_member_preference:update');
  }

  @override
  Future<void> transferOwnership({
    required String spaceId,
    required String newOwnerUserId,
  }) async {
    calls?.add('space_owner_transfer:$spaceId:$newOwnerUserId');
  }

  @override
  Future<void> softDelete(String id) async {
    calls?.add('space:delete');
  }
}

class _FakeSpaceTaskTemplateClient extends SupabaseSpaceTaskTemplateClient {
  _FakeSpaceTaskTemplateClient(this.rows) : super(null);

  List<Map<String, dynamic>> rows;
  final upserts = <Map<String, dynamic>>[];
  DateTime? lastSince;

  @override
  Future<List<Map<String, dynamic>>> fetchSince(DateTime since) async {
    lastSince = since;
    return rows;
  }

  @override
  Future<void> upsert(Map<String, dynamic> data) async {
    upserts.add(data);
  }

  @override
  Future<void> softDelete(
    String id, {
    required DateTime deletedAt,
  }) async {}
}

class _FakeSpaceClient implements SpaceJoinRemoteClient {
  int resolveInviteCodeCount = 0;
  int fetchByIdCount = 0;
  String? lastInviteCode;

  @override
  Future<Map<String, dynamic>?> fetchById(String id) async {
    fetchByIdCount += 1;
    return <String, dynamic>{
      'id': id,
      'name': '高数班',
      'type': 'class',
      'owner_id': 'owner-1',
      'invite_code': 'INVITE-001',
      'space_members': const [
        <String, dynamic>{'user_id': 'owner-1'},
      ],
    };
  }

  @override
  Future<void> joinSpace(
    String spaceId,
    String userId,
    String role, {
    String status = 'active',
    String? displayName,
    String? avatarUrl,
  }) async {}

  @override
  Future<Map<String, dynamic>?> resolveInviteCode(String inviteCode) async {
    resolveInviteCodeCount += 1;
    lastInviteCode = inviteCode;
    return <String, dynamic>{
      'id': 'space-1',
      'name': '高数班',
      'type': 'class',
      'owner_id': 'owner-1',
      'invite_code': 'INVITE-001',
      'member_count': 1,
    };
  }
}
