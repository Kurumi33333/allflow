import 'package:allflow/data/local/app_database.dart';
import 'package:allflow/data/remote/supabase_course_client.dart';
import 'package:allflow/data/remote/supabase_shared_task_client.dart';
import 'package:allflow/data/remote/supabase_space_client.dart';
import 'package:allflow/data/remote/supabase_task_crud_client.dart';
import 'package:allflow/data/sync/sync_cursor_store.dart';
import 'package:allflow/data/sync/sync_engine.dart';
import 'package:allflow/features/spaces/presentation/widgets/spaces_page_actions.dart';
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
              'joined_at': '2026-06-01T08:00:00.000Z',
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
          'joined_at': '2026-06-01T10:00:00.000Z',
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
    expect(await db.spaceDao.getMembersBySpaceId('space-1'), hasLength(2));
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

  test('space join lookup fetches only the targeted space', () async {
    final client = _FakeSpaceClient();

    final row = await resolveJoinSpaceByInviteCode(
      inviteCode: 'INVITE-001',
      client: client,
    );

    expect(client.resolveInviteCodeCount, 1);
    expect(client.fetchByIdCount, 1);
    expect(row?['id'], 'space-1');
  });
}

class _FakeTaskCrudClient extends SupabaseTaskCrudClient {
  _FakeTaskCrudClient(this._rows) : super.forTesting();

  final List<Map<String, dynamic>> _rows;
  DateTime? lastSince;
  int upsertCount = 0;
  int softDeleteCount = 0;

  @override
  Future<List<Map<String, dynamic>>> fetchSince(DateTime since) async {
    lastSince = since;
    return _rows;
  }

  @override
  Future<void> upsert(Map<String, dynamic> data) async {
    upsertCount += 1;
  }

  @override
  Future<void> softDelete(String id) async {
    softDeleteCount += 1;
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
  Future<void> softDelete(String id) async {
    calls?.add('space:delete');
  }
}

class _FakeSpaceClient implements SpaceJoinRemoteClient {
  int resolveInviteCodeCount = 0;
  int fetchByIdCount = 0;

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
  Future<void> joinSpace(String spaceId, String userId, String role) async {}

  @override
  Future<String?> resolveInviteCode(String inviteCode) async {
    resolveInviteCodeCount += 1;
    return 'space-1';
  }
}
