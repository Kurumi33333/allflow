import 'package:allflow/core/l10n/context_l10n.dart';
import 'package:allflow/data/remote/supabase_space_client.dart';
import 'package:allflow/features/spaces/presentation/providers/shared_tasks_provider.dart';
import 'package:allflow/features/spaces/presentation/providers/spaces_provider.dart';
import 'package:allflow/features/spaces/presentation/widgets/spaces_dialogs.dart';
import 'package:allflow/models/shared_task.dart';
import 'package:allflow/models/space.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:uuid/uuid.dart';

const _uuid = Uuid();

Future<void> createSpace({
  required BuildContext context,
  required WidgetRef ref,
}) async {
  final result = await showCreateSpaceDialog(context);
  if (result == null) return;

  await ref.read(spacesProvider.notifier).addSpace(
        Space(
          id: '',
          name: result.name,
          type: result.type,
          ownerId: Supabase.instance.client.auth.currentUser?.id,
          memberCount: 1,
        ),
      );
}

Future<void> joinSpaceByCode({
  required BuildContext context,
  required WidgetRef ref,
}) async {
  final inviteCode = await showJoinSpaceDialog(context);
  if (inviteCode == null) return;

  final client = SupabaseSpaceClient(Supabase.instance.client);
  final row = await resolveJoinSpaceByInviteCode(
    inviteCode: inviteCode,
    client: client,
  );
  if (row == null) {
    if (!context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('邀请码无效')),
    );
    return;
  }
  final currentUser = Supabase.instance.client.auth.currentUser;
  if (currentUser == null) {
    if (!context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('请先登录后再加入空间')),
    );
    return;
  }

  final spaceId = row['id'] as String;
  await client.joinSpace(spaceId, currentUser.id, 'member');
  await ref.read(spaceRepositoryProvider).saveJoinedMember(
        id: _uuid.v4(),
        spaceId: spaceId,
        userId: currentUser.id,
        role: 'member',
        joinedAt: DateTime.now(),
      );
  await ref.read(spacesProvider.notifier).saveJoinedSpace(
        Space(
          id: row['id'] as String,
          name: row['name'] as String? ?? inviteCode,
          type: row['type'] as String? ?? 'class',
          ownerId: row['owner_id'] as String?,
          inviteCode: row['invite_code'] as String?,
          memberCount: (row['space_members'] as List?)?.length ?? 0,
        ),
      );
}

Future<Map<String, dynamic>?> resolveJoinSpaceByInviteCode({
  required String inviteCode,
  required SpaceJoinRemoteClient client,
}) async {
  final spaceId = await client.resolveInviteCode(inviteCode);
  if (spaceId == null) {
    return null;
  }
  return await client.fetchById(spaceId) ??
      <String, dynamic>{
        'id': spaceId,
        'name': inviteCode,
        'type': 'class',
      };
}

void ignoreSharedTask(WidgetRef ref, SharedTask task) {
  ref.read(sharedTasksProvider.notifier).ignoreTask(task.id);
}

Future<void> pullSharedTask(WidgetRef ref, SharedTask task) async {
  await ref.read(sharedTasksProvider.notifier).pullTask(task);
}

String postedByInitial(String postedBy) {
  final trimmed = postedBy.trim();
  if (trimmed.isEmpty) return '?';
  return trimmed.substring(0, 1).toUpperCase();
}

String postedByLabel(BuildContext context, String postedBy) {
  final trimmed = postedBy.trim();
  if (trimmed.isEmpty) return context.l10n.spacesPostedBy('Unknown');
  return context.l10n.spacesPostedBy(trimmed);
}
