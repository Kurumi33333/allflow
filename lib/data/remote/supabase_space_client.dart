import 'package:supabase_flutter/supabase_flutter.dart';

abstract class SpaceJoinRemoteClient {
  Future<String?> resolveInviteCode(String inviteCode);
  Future<Map<String, dynamic>?> fetchById(String id);
  Future<void> joinSpace(String spaceId, String userId, String role);
}

class SupabaseSpaceClient implements SpaceJoinRemoteClient {
  SupabaseSpaceClient(this._client);
  final SupabaseClient _client;

  Future<List<Map<String, dynamic>>> fetchAll() async {
    final rows = await _client
        .from('spaces')
        .select('*, space_members(*)')
        .isFilter('deleted_at', null)
        .order('created_at', ascending: false);
    return List<Map<String, dynamic>>.from(rows);
  }

  Future<void> upsert(Map<String, dynamic> data) async {
    await _client.from('spaces').upsert(data);
  }

  @override
  Future<Map<String, dynamic>?> fetchById(String id) async {
    final rows = await _client
        .from('spaces')
        .select('*, space_members(*)')
        .eq('id', id)
        .isFilter('deleted_at', null)
        .limit(1);
    if (rows.isEmpty) return null;
    return Map<String, dynamic>.from(rows.first);
  }

  @override
  Future<void> joinSpace(String spaceId, String userId, String role) async {
    await _client.from('space_members').upsert({
      'space_id': spaceId,
      'user_id': userId,
      'role': role,
    });
  }

  Future<List<Map<String, dynamic>>> fetchMembers(String spaceId) async {
    final rows =
        await _client.from('space_members').select().eq('space_id', spaceId);
    return List<Map<String, dynamic>>.from(rows);
  }

  @override
  Future<String?> resolveInviteCode(String inviteCode) async {
    final rows = await _client
        .from('spaces')
        .select('id')
        .eq('invite_code', inviteCode)
        .isFilter('deleted_at', null)
        .limit(1);
    if (rows.isEmpty) return null;
    return rows[0]['id'] as String;
  }
}
