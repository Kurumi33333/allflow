import 'package:supabase_flutter/supabase_flutter.dart';

class SupabaseSpaceTaskTemplateClient {
  SupabaseSpaceTaskTemplateClient(this._client);

  final SupabaseClient? _client;

  Future<List<Map<String, dynamic>>> fetchSince(DateTime since) async {
    final client = _client;
    if (client == null) return const [];
    final rows = await client
        .from('space_task_templates')
        .select()
        .gt('updated_at', since.toUtc().toIso8601String())
        .order('updated_at', ascending: true);
    return List<Map<String, dynamic>>.from(rows);
  }

  Future<void> upsert(Map<String, dynamic> data) async {
    final client = _client;
    if (client == null) return;
    await client.from('space_task_templates').upsert(data);
  }

  Future<void> softDelete(
    String id, {
    required DateTime deletedAt,
  }) async {
    final client = _client;
    if (client == null) return;
    final timestamp = deletedAt.toUtc().toIso8601String();
    await client.from('space_task_templates').update({
      'deleted_at': timestamp,
      'updated_at': timestamp,
    }).eq('id', id);
  }
}
