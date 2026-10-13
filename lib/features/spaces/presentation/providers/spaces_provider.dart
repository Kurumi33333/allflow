import 'dart:async';

import 'package:allflow/core/providers/shared_preferences_provider.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:allflow/models/space.dart';
import 'package:allflow/models/space_member.dart';
import 'package:allflow/core/providers/database_provider.dart';
import 'package:allflow/features/spaces/data/space_repository.dart';
import 'package:allflow/features/settings/presentation/providers/settings_provider.dart';
import 'package:allflow/core/auth/current_user.dart';

final spaceRepositoryProvider = Provider<SpaceRepository>((ref) {
  return SpaceRepository(ref.watch(appDatabaseProvider));
});

final spacesProvider = AsyncNotifierProvider<SpacesNotifier, List<Space>>(
  SpacesNotifier.new,
);

final pinnedSpaceIdsProvider =
    NotifierProvider<PinnedSpaceIdsNotifier, List<String>>(
  PinnedSpaceIdsNotifier.new,
  dependencies: [sharedPreferencesProvider],
);

final sortedSpacesProvider = Provider.autoDispose<AsyncValue<List<Space>>>(
  (ref) {
    final pinnedIds = ref.watch(pinnedSpaceIdsProvider);
    return ref.watch(spacesProvider).whenData(
          (spaces) => sortSpacesByPinnedIds(spaces, pinnedIds),
        );
  },
  dependencies: [pinnedSpaceIdsProvider],
);

final spaceMembersProvider =
    StreamProvider.autoDispose.family<List<SpaceMember>, String>(
  (ref, spaceId) {
    final repo = ref.watch(spaceRepositoryProvider);
    final settings = ref.watch(settingsProvider);
    return repo.watchMembers(spaceId).map(
          (members) => _withCurrentUserProfile(
            members,
            userId: currentUserIdOrLocal(),
            displayName: settings.displayName,
            avatarUrl: currentUserAvatarUrlOrNull(),
          ),
        );
  },
  dependencies: [settingsProvider],
);

final spaceJoinRequestsProvider =
    StreamProvider.autoDispose.family<List<SpaceMember>, String>(
  (ref, spaceId) {
    final repo = ref.watch(spaceRepositoryProvider);
    final settings = ref.watch(settingsProvider);
    return repo.watchJoinRequests(spaceId).map(
          (members) => _withCurrentUserProfile(
            members,
            userId: currentUserIdOrLocal(),
            displayName: settings.displayName,
            avatarUrl: currentUserAvatarUrlOrNull(),
          ),
        );
  },
  dependencies: [settingsProvider],
);

final pendingSpaceApplicationsProvider =
    StreamProvider.autoDispose<List<Space>>((ref) {
  final repo = ref.watch(spaceRepositoryProvider);
  return repo.watchPendingApplications(currentUserIdOrLocal());
});

final activeSpaceMembersProvider =
    StreamProvider.autoDispose<List<SpaceMember>>((ref) {
  final settings = ref.watch(settingsProvider);
  return ref.watch(spaceRepositoryProvider).watchActiveMembers().map(
        (members) => _withCurrentUserProfile(
          members,
          userId: currentUserIdOrLocal(),
          displayName: settings.displayName,
          avatarUrl: currentUserAvatarUrlOrNull(),
        ),
      );
}, dependencies: [settingsProvider]);

final spacePermissionProvider = FutureProvider.autoDispose
    .family<SpacePermission, String>((ref, spaceId) async {
  final repo = ref.watch(spaceRepositoryProvider);
  final userId = currentUserIdOrLocal();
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

class PinnedSpaceIdsNotifier extends Notifier<List<String>> {
  static const key = 'spaces.pinned_ids';
  StreamSubscription<List<String>>? _watchSub;

  @override
  List<String> build() {
    final prefs = ref.watch(sharedPreferencesProvider);
    final repo = ref.watch(spaceRepositoryProvider);
    final initial = _normalize(prefs.getStringList(key) ?? const []);
    _watchSub?.cancel();
    _watchSub = repo.watchPinnedSpaceIds(currentUserIdOrLocal()).listen(
      (ids) async {
        final next = _normalize(ids);
        state = next;
        await prefs.setStringList(key, next);
      },
    );
    ref.onDispose(() {
      _watchSub?.cancel();
      _watchSub = null;
    });
    return initial;
  }

  bool isPinned(String spaceId) => state.contains(spaceId);

  Future<void> toggle(String spaceId) async {
    final before = state;
    final pinned = !isPinned(spaceId);
    final next = isPinned(spaceId)
        ? [
            for (final id in state)
              if (id != spaceId) id,
          ]
        : [spaceId, ...state];
    state = _normalize(next);
    try {
      await ref.read(sharedPreferencesProvider).setStringList(key, state);
      await ref.read(spaceRepositoryProvider).setPinned(
            spaceId: spaceId,
            userId: currentUserIdOrLocal(),
            pinned: pinned,
          );
    } catch (_) {
      state = before;
      await ref.read(sharedPreferencesProvider).setStringList(key, before);
      rethrow;
    }
  }

  List<String> _normalize(List<String> ids) {
    final seen = <String>{};
    return [
      for (final id in ids)
        if (id.trim().isNotEmpty && seen.add(id)) id,
    ];
  }
}

List<Space> sortSpacesByPinnedIds(
  List<Space> spaces,
  List<String> pinnedIds,
) {
  if (spaces.isEmpty || pinnedIds.isEmpty) return spaces;
  final pinnedOrder = {
    for (var index = 0; index < pinnedIds.length; index++)
      pinnedIds[index]: index,
  };
  final sorted = [...spaces];
  sorted.sort((a, b) {
    final aOrder = pinnedOrder[a.id];
    final bOrder = pinnedOrder[b.id];
    if (aOrder == null && bOrder == null) return 0;
    if (aOrder == null) return 1;
    if (bOrder == null) return -1;
    return aOrder.compareTo(bOrder);
  });
  return sorted;
}

class SpacesNotifier extends AsyncNotifier<List<Space>> {
  StreamSubscription<List<Space>>? _watchSub;

  @override
  Future<List<Space>> build() async {
    final repo = ref.watch(spaceRepositoryProvider);
    final userId = currentUserIdOrLocal();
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
    final settings = ref.read(settingsProvider);
    final created = await repo.create(
      space,
      ownerDisplayName: settings.displayName,
    );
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
      actorUserId: currentUserIdOrLocal(),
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
      actorUserId: currentUserIdOrLocal(),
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
      actorUserId: currentUserIdOrLocal(),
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
      actorUserId: currentUserIdOrLocal(),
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
      actorUserId: currentUserIdOrLocal(),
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

List<SpaceMember> _withCurrentUserProfile(
  List<SpaceMember> members, {
  required String userId,
  required String displayName,
  required String? avatarUrl,
}) {
  final resolvedName = displayName.trim();
  final resolvedAvatarUrl = avatarUrl?.trim();
  return [
    for (final member in members)
      if (member.userId == userId)
        SpaceMember(
          id: member.id,
          spaceId: member.spaceId,
          userId: member.userId,
          role: member.role,
          status: member.status,
          displayName: member.displayName?.trim().isNotEmpty == true
              ? member.displayName
              : resolvedName.isNotEmpty
                  ? resolvedName
                  : null,
          avatarUrl: member.avatarUrl?.trim().isNotEmpty == true
              ? member.avatarUrl
              : resolvedAvatarUrl?.isNotEmpty == true
                  ? resolvedAvatarUrl
                  : null,
          approvedBy: member.approvedBy,
          approvedAt: member.approvedAt,
          removedBy: member.removedBy,
          removedAt: member.removedAt,
          pinnedAt: member.pinnedAt,
          joinedAt: member.joinedAt,
          updatedAt: member.updatedAt,
        )
      else
        member,
  ];
}
