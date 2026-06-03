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
  _FakeSharedTaskClient() : super.forTesting();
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
