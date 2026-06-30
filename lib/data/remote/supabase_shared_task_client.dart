import 'package:supabase_flutter/supabase_flutter.dart';

class SupabaseSharedTaskClient {
  SupabaseSharedTaskClient(this._client);
  SupabaseSharedTaskClient.forTesting() : _client = null;
  final SupabaseClient? _client;

  Future<List<Map<String, dynamic>>> fetchBySpace(String spaceId) async {
    final rows = await _client!
        .from('shared_tasks')
        .select()
        .eq('space_id', spaceId)
        .isFilter('deleted_at', null)
        .order('due_at', ascending: true);
    return List<Map<String, dynamic>>.from(rows);
  }

  Future<List<Map<String, dynamic>>> fetchSince(DateTime since) async {
    final rows = await _client!
        .from('shared_tasks')
        .select()
        .gt('updated_at', since.toIso8601String())
        .order('updated_at', ascending: true);
    return List<Map<String, dynamic>>.from(rows);
  }

  Future<void> upsert(Map<String, dynamic> data) async {
    await _client!.from('shared_tasks').upsert(data);
  }

  Future<void> softDelete(String id) async {
    await _client!.from('shared_tasks').update({
      'deleted_at': DateTime.now().toIso8601String(),
    }).eq('id', id);
  }

  Future<List<Map<String, dynamic>>> fetchPendingReceipts(String userId) async {
    final rows = await _client!
        .from('shared_task_receipts')
        .select('*, shared_tasks(*)')
        .eq('user_id', userId)
        .eq('status', 'pending')
        .order('created_at', ascending: false);
    return List<Map<String, dynamic>>.from(rows);
  }

  Future<List<Map<String, dynamic>>> fetchReceiptsForUser(String userId) async {
    final rows = await _client!
        .from('shared_task_receipts')
        .select()
        .eq('user_id', userId);
    return List<Map<String, dynamic>>.from(rows);
  }

  Future<void> updateReceipt(
      String receiptId, Map<String, dynamic> data) async {
    await _client!
        .from('shared_task_receipts')
        .update(data)
        .eq('id', receiptId);
  }

  Future<void> createReceipt(Map<String, dynamic> data) async {
    await _client!.from('shared_task_receipts').insert(data);
  }

  Future<void> upsertReceipt(Map<String, dynamic> data) async {
    await _client!
        .from('shared_task_receipts')
        .upsert(data, onConflict: 'shared_task_id,user_id');
  }

  Future<void> upsertUpdateEvent(Map<String, dynamic> data) async {
    await _client!.from('shared_task_update_events').upsert(data);
  }

  Future<List<Map<String, dynamic>>> fetchUpdateEvents(
      String sharedTaskId, DateTime since) async {
    final rows = await _client!
        .from('shared_task_update_events')
        .select()
        .eq('shared_task_id', sharedTaskId)
        .gte('created_at', since.toIso8601String())
        .order('created_at', ascending: true);
    return List<Map<String, dynamic>>.from(rows);
  }

  Future<List<Map<String, dynamic>>> fetchUpdateEventsSince(
      DateTime since) async {
    final rows = await _client!
        .from('shared_task_update_events')
        .select()
        .gte('created_at', since.toIso8601String())
        .order('created_at', ascending: true);
    return List<Map<String, dynamic>>.from(rows);
  }
}
