import 'package:flutter/material.dart';
import 'package:allflow/core/theme/app_action_tokens.dart';
import 'package:allflow/core/theme/app_icons.dart';
import 'package:allflow/core/l10n/context_l10n.dart';
import 'package:allflow/core/theme/app_page_layout_tokens.dart';
import 'package:allflow/core/theme/app_spacing.dart';
import 'package:allflow/core/theme/app_typography.dart';
import 'package:allflow/features/capture/presentation/pages/capture_page.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:allflow/features/spaces/presentation/providers/shared_tasks_provider.dart';
import 'package:allflow/features/spaces/presentation/widgets/space_detail_task_card.dart';
import 'package:allflow/models/shared_task.dart';
import 'package:allflow/models/space.dart';
import 'package:allflow/shared/navigation/app_page_route.dart';
import 'package:allflow/shared/widgets/app_empty_state.dart';
import 'package:allflow/shared/widgets/actions/app_icon_button.dart';
import 'package:allflow/shared/widgets/actions/app_header_round_icon_action.dart';
import 'package:allflow/shared/widgets/app_glass_app_bar.dart';
import 'package:allflow/shared/widgets/app_page_scaffold.dart';
import 'package:allflow/core/theme/app_colors.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class SpaceDetailPage extends ConsumerStatefulWidget {
  const SpaceDetailPage({super.key, required this.space});

  final Space space;

  @override
  ConsumerState<SpaceDetailPage> createState() => _SpaceDetailPageState();
}

class _SpaceDetailPageState extends ConsumerState<SpaceDetailPage> {
  bool _canPublish = false;
  int _permissionRequestId = 0;

  List<SharedTask> get _tasks {
    final all = ref.watch(sharedTasksProvider).value ?? const [];
    return all.where((task) => task.spaceId == widget.space.id).toList();
  }

  @override
  void initState() {
    super.initState();
    _refreshPublishPermission();
  }

  @override
  void didUpdateWidget(SpaceDetailPage oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.space.id != widget.space.id) {
      _refreshPublishPermission();
    }
  }

  void _ignoreTask(SharedTask task) {
    ref.read(sharedTasksProvider.notifier).ignoreTask(task.id);
  }

  void _pullTask(SharedTask task) {
    ref.read(sharedTasksProvider.notifier).pullTask(task);
  }

  String _currentUserId() {
    try {
      return Supabase.instance.client.auth.currentUser?.id ?? 'local_user';
    } catch (_) {
      return 'local_user';
    }
  }

  Future<void> _refreshPublishPermission() async {
    final requestId = ++_permissionRequestId;
    var allowed = false;
    try {
      allowed = await ref.read(sharedTaskRepositoryProvider).canPublish(
            spaceId: widget.space.id,
            userId: _currentUserId(),
          );
    } catch (_) {
      allowed = false;
    }
    if (!mounted || requestId != _permissionRequestId) return;
    setState(() => _canPublish = allowed);
  }

  void _openCreateSharedTask() {
    Navigator.of(context).push(
      appSecondaryPageRoute(
        builder: (_) => CapturePage(targetSpace: widget.space),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final l10n = context.l10n;

    return AppPageScaffold(
      safeArea: false,
      extendBodyBehindAppBar: true,
      appBar: AppGlassAppBar(
        title: widget.space.name,
      ),
      leading: AppHeaderRoundIconAction(
        icon: AppIcons.arrow_back_ios_new,
        tooltip: '返回',
        onPressed: () => Navigator.of(context).maybePop(),
      ),
      body: Stack(
        fit: StackFit.expand,
        children: [
          ListView(
            padding: EdgeInsets.fromLTRB(
              AppSpacing.pageHorizontal,
              AppPageLayoutTokens.appBarHeaderActionContentInset(context),
              AppSpacing.pageHorizontal,
              AppActionTokens.captureFabSize + AppSpacing.xl2,
            ),
            children: [
              Text(l10n.spacesDetailSharedTasks,
                  style: AppTypography.sectionTitle.copyWith(
                    color: isDark
                        ? AppColors.darkTextPrimary
                        : AppColors.textPrimary,
                  )),
              const SizedBox(height: AppSpacing.blockGap),
              if (_tasks.isEmpty)
                AppEmptyState(
                  icon: AppIcons.inbox_outlined,
                  message: l10n.spacesSharedPoolEmpty,
                  variant: AppEmptyStateVariant.quiet,
                )
              else
                ..._tasks.map(
                  (task) => SpaceDetailTaskCard(
                    task: task,
                    isDark: isDark,
                    onIgnore: () => _ignoreTask(task),
                    onAdd: () => _pullTask(task),
                  ),
                ),
            ],
          ),
          if (_canPublish)
            Positioned(
              right: AppSpacing.pageHorizontal,
              bottom: MediaQuery.paddingOf(context).bottom +
                  AppSpacing.pageHorizontal,
              child: AppIconButton(
                onPressed: _openCreateSharedTask,
                tooltip: l10n.sharedTaskCreateTitle,
                semanticLabel: l10n.sharedTaskCreateTitle,
                icon: AppIcons.plus,
                variant: AppActionVariant.primary,
                size: AppActionSize.lg,
                buttonSize: AppActionTokens.captureFabSize,
                iconSize: AppActionTokens.captureFabIconSize,
                shadow: [
                  BoxShadow(
                    color: AppColors.primary.withValues(
                      alpha: AppActionTokens.captureFabShadowAlpha,
                    ),
                    blurRadius: AppActionTokens.captureFabShadowBlurRadius,
                    offset: AppActionTokens.captureFabShadowOffset,
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}
