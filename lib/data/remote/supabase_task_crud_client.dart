import 'package:supabase_flutter/supabase_flutter.dart';

class SupabaseTaskCrudClient {
  SupabaseTaskCrudClient(this._client);
  SupabaseTaskCrudClient.forTesting() : _client = null;
  final SupabaseClient? _client;

  Future<List<Map<String, dynamic>>> fetchAll() async {
    final rows = await _client!
        .from('tasks')
        .select()
        .isFilter('deleted_at', null)
        .order('due_at', ascending: true);
    return List<Map<String, dynamic>>.from(rows);
  }

  Future<void> upsert(Map<String, dynamic> data) async {
    await _client!.from('tasks').upsert(data);
  }

  Future<void> softDelete(String id) async {
    await _client!.from('tasks').update({
      'deleted_at': DateTime.now().toIso8601String(),
    }).eq('id', id);
  }

  Future<List<Map<String, dynamic>>> fetchSince(DateTime since) async {
    final rows = await _client!
        .from('tasks')
        .select()
        .gt('updated_at', since.toIso8601String())
        .order('updated_at', ascending: true);
    return List<Map<String, dynamic>>.from(rows);
  }

  Future<Map<String, dynamic>?> fetchById(String id) async {
    final rows = await _client!.from('tasks').select().eq('id', id).limit(1);
    if (rows.isEmpty) return null;
    return Map<String, dynamic>.from(rows[0]);
  }
}
