import 'package:allflow/core/formatters/date_formatters.dart';
import 'package:allflow/core/l10n/context_l10n.dart';
import 'package:allflow/core/theme/app_colors.dart';
import 'package:allflow/core/theme/app_radius.dart';
import 'package:allflow/core/theme/app_spacing.dart';
import 'package:allflow/core/theme/app_typography.dart';
import 'package:allflow/data/remote/supabase_space_client.dart';
import 'package:allflow/features/spaces/presentation/pages/shared_pool_page.dart';
import 'package:allflow/features/spaces/presentation/pages/space_detail_page.dart';
import 'package:allflow/features/spaces/presentation/providers/shared_tasks_provider.dart';
import 'package:allflow/features/spaces/presentation/providers/spaces_provider.dart';
import 'package:allflow/models/shared_task.dart';
import 'package:allflow/models/space.dart';
import 'package:allflow/shared/widgets/app_card.dart';
import 'package:allflow/shared/widgets/app_empty_state.dart';
import 'package:allflow/shared/widgets/app_page_header.dart';
import 'package:allflow/shared/widgets/app_page_scaffold.dart';
import 'package:allflow/shared/widgets/app_secondary_button.dart';
import 'package:allflow/shared/widgets/app_section_header.dart';
import 'package:allflow/shared/widgets/app_task_card.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class SpacesPage extends ConsumerStatefulWidget {
  const SpacesPage({super.key});

  @override
  ConsumerState<SpacesPage> createState() => _SpacesPageState();
}

class _SpacesPageState extends ConsumerState<SpacesPage> {
  void _ignoreTask(SharedTask task) {
    ref.read(sharedTasksProvider.notifier).ignoreTask(task.id);
  }

  Future<void> _pullTask(SharedTask task) async {
    await ref.read(sharedTasksProvider.notifier).pullTask(task);
  }

  Future<void> _createSpace() async {
    final nameCtrl = TextEditingController();
    final typeCtrl = TextEditingController(text: 'class');
    final result = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        final l10n = dialogContext.l10n;
        return AlertDialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadius.xl),
        ),
        title: Text(l10n.spacesTitle),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: nameCtrl,
              decoration: const InputDecoration(labelText: '空间名称'),
            ),
            const SizedBox(height: AppSpacing.md),
            TextField(
              controller: typeCtrl,
              decoration: const InputDecoration(labelText: '类型(class/group)'),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: Text(l10n.commonCancel),
          ),
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: Text(l10n.commonSave),
          ),
        ],
      );
      },
    );
    if (result != true) return;
    final name = nameCtrl.text.trim();
    if (name.isEmpty) return;
    await ref.read(spacesProvider.notifier).addSpace(
          Space(
            id: '',
            name: name,
            type: typeCtrl.text.trim().isEmpty
                ? 'class'
                : typeCtrl.text.trim(),
            ownerId: Supabase.instance.client.auth.currentUser?.id,
            memberCount: 1,
          ),
        );
  }

  Future<void> _joinSpaceByCode() async {
    final codeCtrl = TextEditingController();
    final joined = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        final l10n = dialogContext.l10n;
        return AlertDialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadius.xl),
        ),
        title: Text(l10n.spacesJoinCode),
        content: TextField(
          controller: codeCtrl,
          decoration: const InputDecoration(labelText: '邀请码'),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: Text(l10n.commonCancel),
          ),
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: Text(l10n.commonSave),
          ),
        ],
      );
      },
    );
    if (joined != true) return;
    final inviteCode = codeCtrl.text.trim();
    if (inviteCode.isEmpty) return;

    final client = SupabaseSpaceClient(Supabase.instance.client);
    final spaceId = await client.resolveInviteCode(inviteCode);
    if (spaceId == null) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('邀请码无效')),
      );
      return;
    }

    final remoteSpaces = await client.fetchAll();
    final row = remoteSpaces.cast<Map<String, dynamic>>().firstWhere(
          (entry) => entry['id'] == spaceId,
          orElse: () => <String, dynamic>{
            'id': spaceId,
            'name': inviteCode,
            'type': 'class',
          },
        );
    final currentUser = Supabase.instance.client.auth.currentUser;
    if (currentUser == null) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('请先登录后再加入空间')),
      );
      return;
    }
    await client.joinSpace(spaceId, currentUser.id, 'member');
    await ref.read(spacesProvider.notifier).addSpace(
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

  String _postedByInitial(String postedBy) {
    final trimmed = postedBy.trim();
    if (trimmed.isEmpty) return '?';
    return trimmed.substring(0, 1).toUpperCase();
  }

  String _postedByLabel(BuildContext context, String postedBy) {
    final trimmed = postedBy.trim();
    if (trimmed.isEmpty) return context.l10n.spacesPostedBy('Unknown');
    return context.l10n.spacesPostedBy(trimmed);
  }

  Widget _buildLoadingState() {
    return const Padding(
      padding: EdgeInsets.only(top: AppSpacing.xl),
      child: Center(child: CircularProgressIndicator()),
    );
  }

  Widget _buildErrorState(BuildContext context, VoidCallback onRetry) {
    return AppEmptyState(
      icon: Icons.error_outline,
      message: context.l10n.authUnknownError,
      actionLabel: context.l10n.commonSave,
      onAction: onRetry,
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final l10n = context.l10n;
    final spacesAsync = ref.watch(spacesProvider);
    final tasksAsync = ref.watch(sharedTasksProvider);
    final newCount = tasksAsync.value?.length ?? 0;

    return AppPageScaffold(
      title: l10n.spacesTitle,
      children: [
        AppPageHeader(
          leading: Navigator.of(context).canPop()
              ? IconButton(
                  icon: Icon(Icons.arrow_back_ios_new,
                      size: 20,
                      color: isDark
                          ? AppColors.darkTextPrimary
                          : AppColors.textPrimary),
                  onPressed: () => Navigator.of(context).maybePop(),
                )
              : null,
          title: l10n.spacesTitle,
          subtitle: l10n.spacesSubtitle,
          trailing: Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: isDark ? AppColors.darkPrimary : AppColors.primary,
              shape: BoxShape.circle,
            ),
            child: IconButton(
              icon: const Icon(Icons.add, color: Colors.white, size: 20),
              onPressed: _createSpace,
              padding: EdgeInsets.zero,
            ),
          ),
        ),
        const SizedBox(height: AppSpacing.sectionGap),
        AppSectionHeader(
          title: l10n.spacesYourSpaces,
          trailing: AppSecondaryButton(
            label: l10n.spacesJoinCode,
            expand: false,
            softBlue: true,
            onPressed: _joinSpaceByCode,
          ),
        ),
        const SizedBox(height: AppSpacing.blockGap),
        ...spacesAsync.when(
          data: (spaces) {
            if (spaces.isEmpty) {
              return [
                _buildJoinSpaceCard(context),
                const SizedBox(height: AppSpacing.md),
                AppEmptyState(
                  icon: Icons.groups_outlined,
                  message: l10n.spacesEmpty,
                  actionLabel: l10n.spacesJoinCode,
                  onAction: _joinSpaceByCode,
                ),
              ];
            }
            return [
              _buildJoinSpaceCard(context),
              const SizedBox(height: AppSpacing.md),
              ...spaces.map((space) => _SpaceCard(space: space)),
            ];
          },
          loading: () => [_buildLoadingState()],
          error: (_, __) => [
            _buildErrorState(
                context, () => ref.invalidate(spacesProvider)),
          ],
        ),
        const SizedBox(height: AppSpacing.sectionGap),
        AppSectionHeader(
          title: l10n.spacesSharedPool,
          trailing: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (newCount > 0)
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.sm,
                    vertical: AppSpacing.xs,
                  ),
                  decoration: BoxDecoration(
                    color: isDark
                        ? AppColors.darkPrimaryLight
                        : AppColors.primaryLight,
                    borderRadius: BorderRadius.circular(AppRadius.xs),
                  ),
                  child: Text(
                    '$newCount ${l10n.spacesNewBadge}',
                    style: AppTypography.captionBold.copyWith(
                      color: isDark
                          ? AppColors.darkPrimary
                          : AppColors.primary,
                    ),
                  ),
                ),
              const SizedBox(width: AppSpacing.sm),
              TextButton(
                onPressed: () => Navigator.of(context).push(
                  MaterialPageRoute(
                      builder: (_) => const SharedPoolPage()),
                ),
                child: Text(l10n.spacesViewAll),
              ),
            ],
          ),
        ),
        const SizedBox(height: AppSpacing.blockGap),
        ...tasksAsync.when(
          data: (tasks) {
            if (tasks.isEmpty) {
              return [
                AppEmptyState(
                  icon: Icons.inbox_outlined,
                  message: l10n.spacesEmpty,
                ),
              ];
            }
            return tasks
                .map(
                  (task) => _SharedTaskCard(
                    task: task,
                    postedByLabel: _postedByLabel(context, task.postedBy),
                    postedByInitial: _postedByInitial(task.postedBy),
                    onIgnore: () => _ignoreTask(task),
                    onAdd: () => _pullTask(task),
                  ),
                )
                .toList();
          },
          loading: () => [_buildLoadingState()],
          error: (_, __) => [
            _buildErrorState(
                context, () => ref.invalidate(sharedTasksProvider)),
          ],
        ),
      ],
    );
  }

  Widget _buildJoinSpaceCard(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return AppCard(
      backgroundColor:
          isDark ? AppColors.darkPrimaryLight : AppColors.primaryLight,
      borderColor: isDark
          ? AppColors.darkPrimary.withValues(alpha: 0.2)
          : AppColors.primary.withValues(alpha: 0.12),
      showShadow: false,
      onTap: _joinSpaceByCode,
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: (isDark ? AppColors.darkPrimary : AppColors.primary)
                  .withValues(alpha: 0.15),
              borderRadius: BorderRadius.circular(AppRadius.sm),
            ),
            child: Icon(Icons.vpn_key_outlined,
                color: isDark ? AppColors.darkPrimary : AppColors.primary,
                size: 20),
          ),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '加入新空间',
                  style: AppTypography.cardTitle.copyWith(
                    color: isDark
                        ? AppColors.darkTextPrimary
                        : AppColors.textPrimary,
                  ),
                ),
                Text(
                  '输入邀请码加入班级或小组',
                  style: AppTypography.meta.copyWith(
                    color: isDark
                        ? AppColors.darkTextTertiary
                        : AppColors.textTertiary,
                  ),
                ),
              ],
            ),
          ),
          Icon(Icons.chevron_right,
              color: isDark
                  ? AppColors.darkTextTertiary
                  : AppColors.textTertiary),
        ],
      ),
    );
  }
}

class _SpaceCard extends StatelessWidget {
  const _SpaceCard({required this.space});

  final Space space;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final l10n = context.l10n;
    final accent = space.type == 'class'
        ? (isDark ? AppColors.darkPrimary : AppColors.primary)
        : (isDark ? AppColors.darkSuccess : AppColors.success);

    return AppTaskCard(
      margin: const EdgeInsets.only(bottom: AppSpacing.md),
      onTap: () => Navigator.of(context).push(
        MaterialPageRoute(builder: (_) => SpaceDetailPage(space: space)),
      ),
      title: space.name,
      subtitle:
          '${l10n.spacesMembers(space.memberCount)} · ${space.type == 'class' ? l10n.spacesTypeClass : l10n.spacesTypeGroup}',
      leading: Container(
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          color: accent,
          borderRadius: BorderRadius.circular(AppRadius.sm),
        ),
        child: Icon(
          space.type == 'class'
              ? Icons.school_outlined
              : Icons.groups_outlined,
          color: Colors.white,
          size: 20,
        ),
      ),
      trailing: Icon(
        Icons.chevron_right,
        color: isDark ? AppColors.darkTextTertiary : AppColors.textTertiary,
        size: 20,
      ),
    );
  }
}

class _SharedTaskCard extends StatelessWidget {
  const _SharedTaskCard({
    required this.task,
    required this.postedByLabel,
    required this.postedByInitial,
    required this.onIgnore,
    required this.onAdd,
  });

  final SharedTask task;
  final String postedByLabel;
  final String postedByInitial;
  final VoidCallback onIgnore;
  final VoidCallback onAdd;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final l10n = context.l10n;
    return AppCard(
      margin: const EdgeInsets.only(bottom: AppSpacing.md),
      padding: const EdgeInsets.all(AppSpacing.cardPaddingLarge),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              CircleAvatar(
                radius: 16,
                backgroundColor: isDark
                    ? AppColors.darkPrimaryLight
                    : AppColors.primaryLight,
                child: Text(
                  postedByInitial,
                  style: AppTypography.captionBold.copyWith(
                    color: isDark
                        ? AppColors.darkPrimary
                        : AppColors.primary,
                  ),
                ),
              ),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      postedByLabel,
                      style: AppTypography.meta.copyWith(
                        color: isDark
                            ? AppColors.darkTextTertiary
                            : AppColors.textTertiary,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      task.title,
                      style: AppTypography.sectionTitle.copyWith(
                        color: isDark
                            ? AppColors.darkTextPrimary
                            : AppColors.textPrimary,
                      ),
                    ),
                  ],
                ),
              ),
              if (task.isImportant)
                Icon(Icons.star,
                    color:
                        isDark ? AppColors.darkWarning : AppColors.warning,
                    size: 20),
            ],
          ),
          const SizedBox(height: AppSpacing.sm),
          Row(
            children: [
              Icon(
                Icons.calendar_today_outlined,
                size: 13,
                color: isDark ? AppColors.darkError : AppColors.error,
              ),
              const SizedBox(width: 4),
              Text(
                formatSharedDue(task.dueAt),
                style: AppTypography.meta.copyWith(
                  color: isDark ? AppColors.darkError : AppColors.error,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.md),
          Row(
            children: [
              GestureDetector(
                onTap: onIgnore,
                child: Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: isDark
                        ? AppColors.darkSurfaceSecondary
                        : AppColors.surfaceSecondary,
                    borderRadius: BorderRadius.circular(AppRadius.sm),
                  ),
                  child: Icon(Icons.close,
                      size: 18,
                      color: isDark
                          ? AppColors.darkTextTertiary
                          : AppColors.textTertiary),
                ),
              ),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: GestureDetector(
                  onTap: onAdd,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: AppSpacing.md, vertical: 10),
                    decoration: BoxDecoration(
                      color: isDark
                          ? AppColors.darkPrimary
                          : AppColors.primary,
                      borderRadius:
                          BorderRadius.circular(AppRadius.pill),
                    ),
                    alignment: Alignment.center,
                    child: Text(
                      l10n.spacesAddToMyTodo,
                      style: AppTypography.button.copyWith(
                        color: Colors.white,
                        fontSize: 14,
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
          if (task.pulledCount > 0) ...[
            const SizedBox(height: AppSpacing.sm),
            Text(
              '${task.pulledCount} 位同学已添加',
              style: AppTypography.caption.copyWith(
                color: isDark
                    ? AppColors.darkTextTertiary
                    : AppColors.textTertiary,
              ),
            ),
          ],
        ],
      ),
    );
  }
}
