import 'package:supabase_flutter/supabase_flutter.dart';

abstract class SpaceJoinRemoteClient {
  Future<String?> resolveInviteCode(String inviteCode);
  Future<Map<String, dynamic>?> fetchById(String id);
  Future<void> joinSpace(
    String spaceId,
    String userId,
    String role, {
    String status,
    String? displayName,
    String? avatarUrl,
  });
}

class SupabaseSpaceClient implements SpaceJoinRemoteClient {
  SupabaseSpaceClient(this._client);
  SupabaseSpaceClient.forTesting() : _client = null;
  final SupabaseClient? _client;

  Future<List<Map<String, dynamic>>> fetchAll() async {
    final rows = await _client!
        .from('spaces')
        .select('*, space_members(*)')
        .isFilter('deleted_at', null)
        .order('created_at', ascending: false);
    return List<Map<String, dynamic>>.from(rows);
  }

  Future<List<Map<String, dynamic>>> fetchSince(DateTime since) async {
    final rows = await _client!
        .from('spaces')
        .select('*, space_members(*)')
        .gt('updated_at', since.toIso8601String())
        .order('updated_at', ascending: true);
    return List<Map<String, dynamic>>.from(rows);
  }

  Future<void> upsert(Map<String, dynamic> data) async {
    await _client!.from('spaces').upsert(data);
  }

  Future<void> softDelete(String id) async {
    await _client!.from('spaces').update({
      'deleted_at': DateTime.now().toIso8601String(),
    }).eq('id', id);
  }

  @override
  Future<Map<String, dynamic>?> fetchById(String id) async {
    final rows = await _client!
        .from('spaces')
        .select('*, space_members(*)')
        .eq('id', id)
        .isFilter('deleted_at', null)
        .limit(1);
    if (rows.isEmpty) return null;
    return Map<String, dynamic>.from(rows.first);
  }

  @override
  Future<void> joinSpace(
    String spaceId,
    String userId,
    String role, {
    String status = 'active',
    String? displayName,
    String? avatarUrl,
  }) async {
    await _client!.from('space_members').upsert({
      'space_id': spaceId,
      'user_id': userId,
      'role': role,
      'status': status,
      'display_name': displayName,
      'avatar_url': avatarUrl,
      'updated_at': DateTime.now().toUtc().toIso8601String(),
    }, onConflict: 'space_id,user_id');
  }

  Future<List<Map<String, dynamic>>> fetchMembers(String spaceId) async {
    final rows =
        await _client!.from('space_members').select().eq('space_id', spaceId);
    return List<Map<String, dynamic>>.from(rows);
  }

  Future<List<Map<String, dynamic>>> fetchMembersSince(DateTime since) async {
    final rows = await _client!
        .from('space_members')
        .select()
        .gt('updated_at', since.toIso8601String())
        .order('updated_at', ascending: true);
    return List<Map<String, dynamic>>.from(rows);
  }

  Future<void> upsertMember(Map<String, dynamic> data) async {
    await _client!
        .from('space_members')
        .upsert(data, onConflict: 'space_id,user_id');
  }

  Future<void> transferOwnership({
    required String spaceId,
    required String newOwnerUserId,
  }) async {
    await _client!.rpc('transfer_space_ownership', params: {
      'p_space_id': spaceId,
      'p_new_owner_user_id': newOwnerUserId,
    });
  }

  @override
  Future<String?> resolveInviteCode(String inviteCode) async {
    final rows = await _client!
        .from('spaces')
        .select('id')
        .eq('invite_code', inviteCode)
        .isFilter('deleted_at', null)
        .limit(1);
    if (rows.isEmpty) return null;
    return rows[0]['id'] as String;
  }
}
