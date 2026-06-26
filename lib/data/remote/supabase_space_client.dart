import 'package:supabase_flutter/supabase_flutter.dart';

abstract class SpaceJoinRemoteClient {
  Future<Map<String, dynamic>?> resolveInviteCode(String inviteCode);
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

  static const _legacyMemberColumns = 'id,space_id,user_id,role,joined_at';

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
    final now = DateTime.now().toUtc().toIso8601String();
    try {
      await _client!.from('space_members').upsert({
        'space_id': spaceId,
        'user_id': userId,
        'role': role,
        'status': status,
        'display_name': displayName,
        'avatar_url': avatarUrl,
        'pinned_at': null,
        'updated_at': now,
      }, onConflict: 'space_id,user_id');
    } catch (error) {
      if (!_isMissingSpaceMemberColumn(error)) rethrow;
      await _client!.from('space_members').upsert({
        'space_id': spaceId,
        'user_id': userId,
        'role': role,
        'joined_at': now,
      }, onConflict: 'space_id,user_id');
    }
  }

  Future<List<Map<String, dynamic>>> fetchMembers(String spaceId) async {
    final rows =
        await _client!.from('space_members').select().eq('space_id', spaceId);
    return List<Map<String, dynamic>>.from(rows);
  }

  Future<List<Map<String, dynamic>>> fetchMembersSince(DateTime since) async {
    try {
      final rows = await _client!
          .from('space_members')
          .select()
          .gt('updated_at', since.toIso8601String())
          .order('updated_at', ascending: true);
      return List<Map<String, dynamic>>.from(rows);
    } catch (error) {
      if (!_isMissingSpaceMemberColumn(error)) rethrow;
      final rows = await _client!
          .from('space_members')
          .select(_legacyMemberColumns)
          .gt('joined_at', since.toIso8601String())
          .order('joined_at', ascending: true);
      return List<Map<String, dynamic>>.from(rows)
          .map(_withLegacyMemberDefaults)
          .toList();
    }
  }

  Future<void> upsertMember(Map<String, dynamic> data) async {
    try {
      await _client!
          .from('space_members')
          .upsert(data, onConflict: 'space_id,user_id');
    } catch (error) {
      if (!_isMissingSpaceMemberColumn(error)) rethrow;
      await _client!.from('space_members').upsert({
        'id': data['id'],
        'space_id': data['space_id'],
        'user_id': data['user_id'],
        'role': data['role'],
        'joined_at': data['joined_at'],
      }, onConflict: 'space_id,user_id');
    }
  }

  Future<void> updateMemberPreferences(Map<String, dynamic> data) async {
    await _client!
        .from('space_members')
        .update({
          'pinned_at': data['pinned_at'],
          'updated_at': data['updated_at'],
        })
        .eq('space_id', data['space_id'] as String)
        .eq('user_id', data['user_id'] as String);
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
  Future<Map<String, dynamic>?> resolveInviteCode(String inviteCode) async {
    final result = await _client!.rpc(
      'resolve_space_invite_code',
      params: {'p_invite_code': inviteCode},
    );
    if (result is List && result.isNotEmpty) {
      return Map<String, dynamic>.from(result.first as Map);
    }
    if (result is Map && result.isNotEmpty) {
      return Map<String, dynamic>.from(result);
    }
    return null;
  }

  bool _isMissingSpaceMemberColumn(Object error) {
    final text = error.toString();
    final mentionsMemberColumn = text.contains('space_members.') ||
        text.contains('status') ||
        text.contains('display_name') ||
        text.contains('avatar_url') ||
        text.contains('pinned_at') ||
        text.contains('updated_at');
    return mentionsMemberColumn &&
        (text.contains('does not exist') ||
            text.contains('schema cache') ||
            text.contains('42703'));
  }

  Map<String, dynamic> _withLegacyMemberDefaults(Map<String, dynamic> row) {
    final joinedAt = row['joined_at'];
    return <String, dynamic>{
      ...row,
      'status': row['status'] ?? 'active',
      'display_name': row['display_name'],
      'avatar_url': row['avatar_url'],
      'updated_at': row['updated_at'] ?? joinedAt,
      'pinned_at': row['pinned_at'],
      'approved_by': row['approved_by'],
      'approved_at': row['approved_at'],
      'removed_by': row['removed_by'],
      'removed_at': row['removed_at'],
    };
  }
}
