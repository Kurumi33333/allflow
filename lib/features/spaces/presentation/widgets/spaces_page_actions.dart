import 'package:allflow/shared/widgets/app_dialog.dart';
import 'package:allflow/core/l10n/context_l10n.dart';
import 'package:allflow/core/auth/current_user.dart';
import 'package:allflow/core/theme/app_colors.dart';
import 'package:allflow/core/theme/app_action_tokens.dart';
import 'package:allflow/core/theme/app_icons.dart';
import 'package:allflow/core/theme/app_spacing.dart';
import 'package:allflow/data/remote/supabase_space_client.dart';
import 'package:allflow/features/settings/presentation/providers/settings_provider.dart';
import 'package:allflow/features/spaces/data/space_repository.dart';
import 'package:allflow/features/spaces/presentation/providers/shared_tasks_provider.dart';
import 'package:allflow/features/spaces/presentation/providers/space_accent_colors_provider.dart';
import 'package:allflow/features/spaces/presentation/providers/spaces_provider.dart';
import 'package:allflow/features/spaces/presentation/widgets/spaces_dialogs.dart';
import 'package:allflow/models/shared_task.dart';
import 'package:allflow/models/space.dart';
import 'package:allflow/shared/widgets/app_feedback_snack_bar.dart';
import 'package:allflow/shared/widgets/actions/app_pressable_surface.dart';
import 'package:allflow/shared/widgets/actions/app_button.dart';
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
  final currentUser = Supabase.instance.client.auth.currentUser;
  if (currentUser == null) {
    if (!context.mounted) return;
    showAppFeedbackSnackBar(context, l10n.spacesJoinNeedLogin);
    return;
  }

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

  final spaceId = row['id'] as String;
  final settings = ref.read(settingsProvider);
  final displayName = _displayNameForUser(
    currentUser,
    fallback: settings.displayName,
    emailFallback: settings.email,
  );
  final avatarUrl = currentUserAvatarUrlOrNull();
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
          memberCount: _memberCountFromJoinRow(row),
        ),
      );
  if (!context.mounted) return;
  showAppFeedbackSnackBar(context, l10n.spacesJoinRequestSubmitted);
}

String? _displayNameForUser(
  User user, {
  String? fallback,
  String? emailFallback,
}) {
  for (final key in ['display_name', 'name', 'full_name']) {
    final raw = user.userMetadata?[key];
    if (raw is String && raw.trim().isNotEmpty) {
      return raw.trim();
    }
  }
  final fallbackName = fallback?.trim();
  if (fallbackName != null && fallbackName.isNotEmpty) return fallbackName;
  final email = user.email?.trim();
  if (email != null && email.isNotEmpty) return email;
  final fallbackEmail = emailFallback?.trim();
  if (fallbackEmail != null && fallbackEmail.isNotEmpty) return fallbackEmail;
  return null;
}

Future<Map<String, dynamic>?> resolveJoinSpaceByInviteCode({
  required String inviteCode,
  required SpaceJoinRemoteClient client,
}) async {
  final normalizedInviteCode = normalizeInviteCode(inviteCode);
  return client.resolveInviteCode(normalizedInviteCode);
}

String normalizeInviteCode(String inviteCode) {
  return inviteCode.replaceAll(RegExp(r'\s+'), '').toUpperCase();
}

int _memberCountFromJoinRow(Map<String, dynamic> row) {
  final rawCount = row['member_count'];
  if (rawCount is num) return rawCount.toInt();
  return (row['space_members'] as List?)?.length ?? 0;
}

void ignoreSharedTask(WidgetRef ref, SharedTask task) {
  ref.read(sharedTasksProvider.notifier).ignoreTask(task.id);
}

Future<void> chooseSpaceAccentColor({
  required BuildContext context,
  required WidgetRef ref,
  required String spaceId,
}) async {
  const colors = <({String name, Color color})>[
    (name: '蓝色', color: AppColors.primary),
    (name: '紫色', color: AppColors.sharedFg),
    (name: '绿色', color: AppColors.success),
    (name: '橙色', color: AppColors.warning),
    (name: '红色', color: AppColors.danger),
  ];
  final current = ref.read(spaceAccentColorsProvider)[spaceId];
  final selected = await showAppDialog<int>(
    context: context,
    builder: (dialogContext) => AlertDialog(
      title: const Text('空间颜色'),
      content: Wrap(
        spacing: AppSpacing.md,
        runSpacing: AppSpacing.md,
        children: [
          for (final item in colors)
            Tooltip(
              message: item.name,
              child: AppPressableSurface(
                onPressed: () => Navigator.of(dialogContext).pop(
                  item.color.toARGB32(),
                ),
                customBorder: const CircleBorder(),
                padding: const EdgeInsets.all(AppSpacing.xs),
                child: CircleAvatar(
                  radius: AppSpacing.md,
                  backgroundColor: item.color,
                  child: current == item.color.toARGB32()
                      ? Icon(
                          AppIcons.check,
                          color: Colors.white,
                          size: AppSpacing.md,
                        )
                      : null,
                ),
              ),
            ),
        ],
      ),
      actions: [
        AppButton(
          onPressed: () => Navigator.of(dialogContext).pop(-1),
          label: '恢复默认色',
          variant: AppActionVariant.tertiary,
          size: AppActionSize.sm,
          expand: false,
          backgroundColor: Colors.transparent,
        ),
      ],
    ),
  );
  if (selected == null || !context.mounted) return;
  await ref.read(spaceAccentColorsProvider.notifier).setColor(
        spaceId,
        selected == -1 ? null : selected,
      );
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
