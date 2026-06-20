import 'package:allflow/core/l10n/context_l10n.dart';
import 'package:allflow/data/remote/supabase_space_client.dart';
import 'package:allflow/features/spaces/data/space_repository.dart';
import 'package:allflow/features/spaces/presentation/providers/shared_tasks_provider.dart';
import 'package:allflow/features/spaces/presentation/providers/spaces_provider.dart';
import 'package:allflow/features/spaces/presentation/widgets/spaces_dialogs.dart';
import 'package:allflow/models/shared_task.dart';
import 'package:allflow/models/space.dart';
import 'package:allflow/shared/widgets/app_feedback_snack_bar.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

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
  final normalizedInviteCode = normalizeInviteCode(inviteCode);
  if (!context.mounted) return;
  final l10n = context.l10n;

  final client = SupabaseSpaceClient(Supabase.instance.client);
  final row = await resolveJoinSpaceByInviteCode(
    inviteCode: normalizedInviteCode,
    client: client,
  );
  if (row == null) {
    if (!context.mounted) return;
    showAppFeedbackSnackBar(context, l10n.spacesInviteCodeInvalid);
    return;
  }
  final currentUser = Supabase.instance.client.auth.currentUser;
  if (currentUser == null) {
    if (!context.mounted) return;
    showAppFeedbackSnackBar(context, l10n.spacesJoinNeedLogin);
    return;
  }

  final spaceId = row['id'] as String;
  final displayName = _displayNameForUser(currentUser);
  final avatarUrl = currentUser.userMetadata?['avatar_url'] as String?;
  await client.joinSpace(
    spaceId,
    currentUser.id,
    'member',
    status: 'pending',
    displayName: displayName,
    avatarUrl: avatarUrl,
  );
  await ref.read(spaceRepositoryProvider).requestJoin(
        spaceId: spaceId,
        userId: currentUser.id,
        displayName: displayName,
        avatarUrl: avatarUrl,
      );
  await ref.read(spacesProvider.notifier).saveJoinedSpace(
        Space(
          id: row['id'] as String,
          name: row['name'] as String? ?? normalizedInviteCode,
          type: row['type'] as String? ?? 'class',
          ownerId: row['owner_id'] as String?,
          inviteCode: row['invite_code'] as String?,
          memberCount: (row['space_members'] as List?)?.length ?? 0,
        ),
      );
  if (!context.mounted) return;
  showAppFeedbackSnackBar(context, l10n.spacesJoinRequestSubmitted);
}

String? _displayNameForUser(User user) {
  for (final key in ['display_name', 'name', 'full_name']) {
    final raw = user.userMetadata?[key];
    if (raw is String && raw.trim().isNotEmpty) {
      return raw.trim();
    }
  }
  return user.email;
}

Future<Map<String, dynamic>?> resolveJoinSpaceByInviteCode({
  required String inviteCode,
  required SpaceJoinRemoteClient client,
}) async {
  final normalizedInviteCode = normalizeInviteCode(inviteCode);
  final spaceId = await client.resolveInviteCode(normalizedInviteCode);
  if (spaceId == null) {
    return null;
  }
  return await client.fetchById(spaceId) ??
      <String, dynamic>{
        'id': spaceId,
        'name': normalizedInviteCode,
        'type': 'class',
      };
}

String normalizeInviteCode(String inviteCode) {
  return inviteCode.replaceAll(RegExp(r'\s+'), '').toUpperCase();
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
