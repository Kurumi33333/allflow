import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:allflow/models/space.dart';
import 'package:allflow/models/space_member.dart';
import 'package:allflow/core/providers/database_provider.dart';
import 'package:allflow/features/spaces/data/space_repository.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

final spaceRepositoryProvider = Provider<SpaceRepository>((ref) {
  return SpaceRepository(ref.watch(appDatabaseProvider));
});

final spacesProvider = AsyncNotifierProvider<SpacesNotifier, List<Space>>(
  SpacesNotifier.new,
);

final spaceMembersProvider =
    StreamProvider.family<List<SpaceMember>, String>((ref, spaceId) {
  final repo = ref.watch(spaceRepositoryProvider);
  return repo.watchMembers(spaceId);
});

final spaceJoinRequestsProvider =
    StreamProvider.family<List<SpaceMember>, String>((ref, spaceId) {
  final repo = ref.watch(spaceRepositoryProvider);
  return repo.watchJoinRequests(spaceId);
});

final pendingSpaceApplicationsProvider = StreamProvider<List<Space>>((ref) {
  final repo = ref.watch(spaceRepositoryProvider);
  return repo.watchPendingApplications(_currentSpaceUserId());
});

final spacePermissionProvider =
    FutureProvider.family<SpacePermission, String>((ref, spaceId) async {
  final repo = ref.watch(spaceRepositoryProvider);
  final userId = _currentSpaceUserId();
  final member = await repo.getMember(spaceId: spaceId, userId: userId);
  final space = await repo.getById(spaceId);
  final isOwner =
      space?.ownerId == userId || member?.role == SpaceMemberRole.owner;
  final isActive = isOwner || member?.status == SpaceMemberStatus.active;
  final isAdmin =
      isOwner || (isActive && member?.role == SpaceMemberRole.admin);
  return SpacePermission(
    role: isOwner ? SpaceMemberRole.owner : member?.role,
    status: isOwner ? SpaceMemberStatus.active : member?.status,
    canManageMembers: isAdmin,
    canTransferOwnership: isOwner,
    canAssignAdmin: isOwner,
  );
});

class SpacePermission {
  const SpacePermission({
    required this.role,
    required this.status,
    required this.canManageMembers,
    required this.canTransferOwnership,
    required this.canAssignAdmin,
  });

  const SpacePermission.owner()
      : role = SpaceMemberRole.owner,
        status = SpaceMemberStatus.active,
        canManageMembers = true,
        canTransferOwnership = true,
        canAssignAdmin = true;

  const SpacePermission.admin()
      : role = SpaceMemberRole.admin,
        status = SpaceMemberStatus.active,
        canManageMembers = true,
        canTransferOwnership = false,
        canAssignAdmin = false;

  const SpacePermission.member()
      : role = SpaceMemberRole.member,
        status = SpaceMemberStatus.active,
        canManageMembers = false,
        canTransferOwnership = false,
        canAssignAdmin = false;

  final SpaceMemberRole? role;
  final SpaceMemberStatus? status;
  final bool canManageMembers;
  final bool canTransferOwnership;
  final bool canAssignAdmin;
}

String _currentSpaceUserId() {
  try {
    return Supabase.instance.client.auth.currentUser?.id ?? 'local_user';
  } catch (_) {
    return 'local_user';
  }
}

class SpacesNotifier extends AsyncNotifier<List<Space>> {
  StreamSubscription<List<Space>>? _watchSub;

  @override
  Future<List<Space>> build() async {
    final repo = ref.watch(spaceRepositoryProvider);
    final userId = _currentSpaceUserId();
    _watchSub?.cancel();
    final initial = Completer<List<Space>>();
    _watchSub = repo.watchAll(userId: userId).listen(
      (spaces) {
        if (!initial.isCompleted) {
          initial.complete(spaces);
          return;
        }
        _publishIfChanged(spaces);
      },
      onError: (Object error, StackTrace stackTrace) {
        if (!initial.isCompleted) {
          initial.completeError(error, stackTrace);
          return;
        }
        state = AsyncValue.error(error, stackTrace);
      },
    );
    ref.onDispose(() {
      _watchSub?.cancel();
      _watchSub = null;
    });
    return initial.future;
  }

  void _publishIfChanged(List<Space> spaces) {
    final current = state.value;
    if (_sameSnapshot(current, spaces)) return;
    state = AsyncValue.data(spaces);
  }

  bool _sameSnapshot(List<Space>? current, List<Space> next) {
    if (current == null || current.length != next.length) return false;
    for (var index = 0; index < current.length; index++) {
      final before = current[index];
      final after = next[index];
      if (before.id != after.id ||
          before.updatedAt != after.updatedAt ||
          before.memberCount != after.memberCount) {
        return false;
      }
    }
    return true;
  }

  Future<void> addSpace(Space space) async {
    final repo = ref.read(spaceRepositoryProvider);
    final created = await repo.create(space);
    final current = state.value ?? [];
    if (current.any((item) => item.id == created.id)) return;
    state = AsyncValue.data([created, ...current]);
  }

  Future<void> saveJoinedSpace(Space space) async {
    final repo = ref.read(spaceRepositoryProvider);
    final saved = await repo.saveJoinedSpace(space);
    final current = state.value ?? [];
    final next = [
      saved,
      for (final item in current)
        if (item.id != saved.id) item,
    ];
    state = AsyncValue.data(next);
  }

  Future<void> renameSpace({
    required String id,
    required String name,
  }) async {
    final repo = ref.read(spaceRepositoryProvider);
    final renamed = await repo.rename(id, name);
    final current = state.value ?? [];
    state = AsyncValue.data([
      for (final item in current)
        if (item.id == id) renamed else item,
    ]);
  }

  Future<void> removeSpace(String id) async {
    final repo = ref.read(spaceRepositoryProvider);
    await repo.softDelete(id);
    final current = state.value ?? [];
    state = AsyncValue.data(current.where((space) => space.id != id).toList());
  }

  Future<void> approveMember({
    required String spaceId,
    required String userId,
  }) async {
    final repo = ref.read(spaceRepositoryProvider);
    await repo.approveMember(
      spaceId: spaceId,
      userId: userId,
      actorUserId: _currentSpaceUserId(),
    );
    _invalidateMembers(spaceId);
  }

  Future<void> rejectMember({
    required String spaceId,
    required String userId,
  }) async {
    final repo = ref.read(spaceRepositoryProvider);
    await repo.rejectMember(
      spaceId: spaceId,
      userId: userId,
      actorUserId: _currentSpaceUserId(),
    );
    _invalidateMembers(spaceId);
  }

  Future<void> removeMember({
    required String spaceId,
    required String userId,
  }) async {
    final repo = ref.read(spaceRepositoryProvider);
    await repo.removeMember(
      spaceId: spaceId,
      userId: userId,
      actorUserId: _currentSpaceUserId(),
    );
    _invalidateMembers(spaceId);
  }

  Future<void> setMemberRole({
    required String spaceId,
    required String userId,
    required SpaceMemberRole role,
  }) async {
    final repo = ref.read(spaceRepositoryProvider);
    await repo.setRole(
      spaceId: spaceId,
      userId: userId,
      role: role,
      actorUserId: _currentSpaceUserId(),
    );
    _invalidateMembers(spaceId);
  }

  Future<void> transferOwnership({
    required String spaceId,
    required String userId,
  }) async {
    final repo = ref.read(spaceRepositoryProvider);
    final updated = await repo.transferOwnership(
      spaceId: spaceId,
      newOwnerUserId: userId,
      actorUserId: _currentSpaceUserId(),
    );
    final current = state.value ?? [];
    state = AsyncValue.data([
      for (final item in current)
        if (item.id == spaceId) updated else item,
    ]);
    _invalidateMembers(spaceId);
  }

  void _invalidateMembers(String spaceId) {
    ref.invalidate(spaceMembersProvider(spaceId));
    ref.invalidate(spaceJoinRequestsProvider(spaceId));
    ref.invalidate(spacePermissionProvider(spaceId));
  }
}
