import 'dart:convert';

import 'package:allflow/data/local/app_database.dart';
import 'package:allflow/data/sync/sync_cursor_store.dart';
import 'package:allflow/data/sync/sync_engine.dart';
import 'package:allflow/data/sync/sync_scheduler.dart';
import 'package:allflow/features/profile/data/support_feedback_repository.dart';
import 'package:allflow/features/settings/data/account_data_repository.dart';
import 'package:allflow/features/tasks/data/task_repository.dart';
import 'package:allflow/models/task.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
// ignore: depend_on_referenced_packages
import 'package:http/http.dart' as http;
// ignore: depend_on_referenced_packages
import 'package:http/testing.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

void main() {
  late AppDatabase database;
  late SharedPreferences preferences;
  late SupabaseClient client;
  final feedbackRows = <Map<String, dynamic>>[];
  final functionRequests = <String>[];
  var rejectAccountDeletion = false;

  setUpAll(() async {
    SharedPreferences.setMockInitialValues({});
    await Supabase.initialize(
      url: 'http://localhost:54321',
      anonKey: 'test-anon-key',
      debug: false,
      authOptions: const FlutterAuthClientOptions(
        autoRefreshToken: false,
        detectSessionInUri: false,
      ),
      httpClient: MockClient((request) async {
        if (request.url.path.endsWith('/token')) {
          return http.Response(
            jsonEncode({
              'access_token': 'test-access-token',
              'token_type': 'bearer',
              'expires_in': 3600,
              'refresh_token': 'test-refresh-token',
              'user': _testUser,
            }),
            200,
            headers: {'content-type': 'application/json'},
          );
        }
        if (request.url.path.endsWith('/rest/v1/support_feedback')) {
          feedbackRows.add(
            jsonDecode(request.body) as Map<String, dynamic>,
          );
          return http.Response(
            '[]',
            201,
            headers: {'content-type': 'application/json'},
            request: request,
          );
        }
        if (request.url.path.endsWith('/functions/v1/export-user-data')) {
          functionRequests.add('export-user-data');
          return http.Response(
            jsonEncode({
              'format': 'allflow-account-data',
              'version': 1,
              'data': {'tasks': []},
            }),
            200,
            headers: {'content-type': 'application/json'},
          );
        }
        if (request.url.path.endsWith('/functions/v1/delete-user-account')) {
          functionRequests.add('delete-user-account');
          if (rejectAccountDeletion) {
            return http.Response(
              jsonEncode({'error': 'Account deletion failed'}),
              500,
              headers: {'content-type': 'application/json'},
            );
          }
          return http.Response(
            jsonEncode({'deleted': true}),
            200,
            headers: {'content-type': 'application/json'},
          );
        }
        return http.Response('{}', 404);
      }),
    );
    client = Supabase.instance.client;
  });

  setUp(() async {
    feedbackRows.clear();
    functionRequests.clear();
    rejectAccountDeletion = false;
    SharedPreferences.setMockInitialValues({
      'sync.cursor.user-1.task': '2026-10-15T00:00:00.000Z',
      'sync.cursor.other-user.task': '2026-10-15T00:00:00.000Z',
    });
    preferences = await SharedPreferences.getInstance();
    database = AppDatabase.forTesting(NativeDatabase.memory());
    await client.auth.signInWithPassword(
      email: 'user-1@example.com',
      password: 'test-password',
    );
  });

  tearDown(() async {
    await database.close();
  });

  tearDownAll(() async {
    await Supabase.instance.dispose();
  });

  AccountDataRepository accountRepository() {
    final engine = SyncEngine(
      db: database,
      supabase: client,
      cursorStore: SyncCursorStore(preferences),
      currentUserIdProvider: () => client.auth.currentUser?.id,
    );
    final scheduler = SyncScheduler(
      engine,
      hasInternetAccess: () async => false,
    );
    return AccountDataRepository(
      client: client,
      database: database,
      preferences: preferences,
      syncScheduler: scheduler,
    );
  }

  test('feedback repository inserts the signed-in user and trimmed message',
      () async {
    await SupportFeedbackRepository(client).submit(
      category: 'bug',
      message: '  提醒没有按设定时间触发  ',
      appVersion: '1.2.3+45',
      platform: 'android',
    );

    expect(feedbackRows, [
      {
        'user_id': 'user-1',
        'category': 'bug',
        'message': '提醒没有按设定时间触发',
        'app_version': '1.2.3+45',
        'platform': 'android',
      },
    ]);
  });

  test('account export calls the authenticated endpoint after sync', () async {
    final repository = accountRepository();

    final exported = await repository.exportJson();

    expect(jsonDecode(exported), {
      'format': 'allflow-account-data',
      'version': 1,
      'data': {'tasks': []},
    });
    expect(functionRequests, ['export-user-data']);
  });

  test('account export refuses to omit outstanding local changes', () async {
    await TaskRepository(database).create(_testTask);

    await expectLater(
      accountRepository().exportJson(),
      throwsA(isA<UnsyncedAccountDataException>()),
    );
    expect(functionRequests, isEmpty);
  });

  test('account deletion clears this account local data and sync cursors',
      () async {
    await TaskRepository(database).create(_testTask);

    await accountRepository().deleteAccount();

    expect(functionRequests, ['delete-user-account']);
    expect(client.auth.currentUser, isNull);
    expect(await database.taskDao.getAll(), isEmpty);
    expect(await database.syncOperationDao.getOutstanding(), isEmpty);
    expect(preferences.getString('sync.cursor.user-1.task'), isNull);
    expect(preferences.getString('sync.cursor.other-user.task'), isNotNull);
  });

  test('account deletion failure keeps the signed-in account local data',
      () async {
    await TaskRepository(database).create(_testTask);
    rejectAccountDeletion = true;

    await expectLater(
      accountRepository().deleteAccount(),
      throwsA(anything),
    );

    expect(functionRequests, ['delete-user-account']);
    expect(client.auth.currentUser?.id, 'user-1');
    expect(await database.taskDao.getAll(), hasLength(1));
    expect(preferences.getString('sync.cursor.user-1.task'), isNotNull);
  });
}

const _testUser = {
  'id': 'user-1',
  'aud': 'authenticated',
  'email': 'user-1@example.com',
  'app_metadata': {
    'provider': 'email',
    'providers': ['email']
  },
  'user_metadata': {'display_name': 'User 1'},
  'created_at': '2026-01-01T00:00:00.000Z',
};

final _testTask = Task(
  id: 'account-data-task',
  userId: 'user-1',
  title: '本机任务',
  dueAt: DateTime(2026, 10, 20, 15),
);
