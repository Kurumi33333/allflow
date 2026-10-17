import 'dart:convert';

import 'package:allflow/core/providers/database_provider.dart';
import 'package:allflow/core/providers/shared_preferences_provider.dart';
import 'package:allflow/core/providers/sync_provider.dart';
import 'package:allflow/data/local/app_database.dart';
import 'package:allflow/data/sync/sync_scheduler.dart';
import 'package:allflow/features/tasks/data/personal_category_rule_store.dart';
import 'package:allflow/services/notifications/notification_service.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

final accountDataRepositoryProvider = Provider<AccountDataRepository>((ref) {
  return AccountDataRepository(
    client: Supabase.instance.client,
    database: ref.watch(appDatabaseProvider),
    preferences: ref.watch(sharedPreferencesProvider),
    syncScheduler: ref.watch(syncSchedulerProvider),
  );
});

class AccountDataRepository {
  const AccountDataRepository({
    required SupabaseClient client,
    required AppDatabase database,
    required SharedPreferences preferences,
    required SyncScheduler syncScheduler,
  })  : _client = client,
        _database = database,
        _preferences = preferences,
        _syncScheduler = syncScheduler;

  final SupabaseClient _client;
  final AppDatabase _database;
  final SharedPreferences _preferences;
  final SyncScheduler _syncScheduler;

  Future<String> exportJson() async {
    final user = _client.auth.currentUser;
    if (user == null) {
      throw StateError('An account is required to export data.');
    }

    await _syncScheduler.syncNow();
    if (_client.auth.currentUser?.id != user.id) {
      throw StateError('The signed-in account changed during export.');
    }

    final outstanding = await _database.syncOperationDao.getOutstanding();
    if (outstanding.isNotEmpty) throw const UnsyncedAccountDataException();

    final response = await _client.functions.invoke('export-user-data');
    if (response.status < 200 || response.status >= 300) {
      throw StateError('Account data export failed (${response.status}).');
    }
    return const JsonEncoder.withIndent('  ').convert(response.data);
  }

  Future<void> deleteAccount() async {
    final userId = _client.auth.currentUser?.id;
    if (userId == null) {
      throw StateError('An account is required to delete it.');
    }

    final response = await _client.functions.invoke('delete-user-account');
    if (response.status < 200 ||
        response.status >= 300 ||
        response.data is! Map ||
        response.data['deleted'] != true) {
      throw StateError('Account deletion was not confirmed by the server.');
    }

    var cleanupFailed = false;
    try {
      await _client.auth.signOut(scope: SignOutScope.local);
    } catch (_) {
      cleanupFailed = true;
    }
    try {
      await NotificationService.instance.cancelAll();
    } catch (_) {
      cleanupFailed = true;
    }
    try {
      await _clearLocalData();
    } catch (_) {
      cleanupFailed = true;
    }
    try {
      await PersonalCategoryRuleStore(_preferences).clear();
    } catch (_) {
      cleanupFailed = true;
    }
    for (final key in _preferences.getKeys()) {
      if (key.startsWith('sync.cursor.$userId.')) {
        try {
          await _preferences.remove(key);
        } catch (_) {
          cleanupFailed = true;
        }
      }
    }
    if (cleanupFailed) throw const LocalAccountCleanupException();
  }

  Future<void> _clearLocalData() async {
    const tables = [
      'local_shared_task_update_events',
      'local_shared_task_receipts',
      'local_space_task_templates',
      'local_shared_tasks',
      'local_space_members',
      'local_spaces',
      'local_reminders',
      'local_tasks',
      'local_courses',
      'local_sources',
      'sync_operations',
      'ai_parse_cache_entries',
      'ocr_text_cache_entries',
    ];

    await _database.transaction(() async {
      for (final table in tables) {
        await _database.customStatement('DELETE FROM $table');
      }
    });
  }
}

class UnsyncedAccountDataException implements Exception {
  const UnsyncedAccountDataException();
}

class LocalAccountCleanupException implements Exception {
  const LocalAccountCleanupException();
}
