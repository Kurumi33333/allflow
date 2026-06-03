import 'package:supabase_flutter/supabase_flutter.dart';

class SupabaseCourseClient {
  SupabaseCourseClient(this._client);
  SupabaseCourseClient.forTesting() : _client = null;
  final SupabaseClient? _client;

  Future<List<Map<String, dynamic>>> fetchAll() async {
    final rows = await _client!
        .from('courses')
        .select()
        .isFilter('deleted_at', null)
        .order('created_at', ascending: false);
    return List<Map<String, dynamic>>.from(rows);
  }

  Future<void> upsert(Map<String, dynamic> data) async {
    await _client!.from('courses').upsert(data);
  }

  Future<void> softDelete(String id) async {
    await _client!.from('courses').update({
      'deleted_at': DateTime.now().toIso8601String(),
    }).eq('id', id);
  }

  Future<List<Map<String, dynamic>>> fetchSince(DateTime since) async {
    final rows = await _client!
        .from('courses')
        .select()
        .gt('updated_at', since.toIso8601String())
        .order('updated_at', ascending: true);
    return List<Map<String, dynamic>>.from(rows);
  }
}
