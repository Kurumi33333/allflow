import 'package:allflow/core/theme/app_action_tokens.dart';
import 'package:allflow/core/theme/app_colors.dart';
import 'package:allflow/core/theme/app_icons.dart';
import 'package:allflow/core/theme/app_spacing.dart';
import 'package:allflow/core/theme/app_task_category_tokens.dart';
import 'package:allflow/features/tasks/domain/task_category_presets.dart';
import 'package:allflow/shared/widgets/actions/app_chip.dart';
import 'package:flutter/material.dart';

class TaskCategoryFilterChips extends StatefulWidget {
  const TaskCategoryFilterChips({
    super.key,
    required this.selectedKey,
    required this.onChanged,
  });

  final String selectedKey;
  final ValueChanged<String> onChanged;

  @override
  State<TaskCategoryFilterChips> createState() =>
      _TaskCategoryFilterChipsState();
}

class _TaskCategoryFilterChipsState extends State<TaskCategoryFilterChips> {
  final _scrollController = ScrollController();
  var _canScrollBack = false;
  var _canScrollForward = false;
  var _metricsUpdateScheduled = false;

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_updateScrollHints);
  }

  @override
  void dispose() {
    _scrollController
      ..removeListener(_updateScrollHints)
      ..dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    _scheduleMetricsUpdate();
    final items = [
      const _FilterItem(key: TaskCategoryPresets.allKey, label: '全部'),
      for (final category in TaskCategoryPresets.all)
        _FilterItem(key: category.key, label: category.name),
    ];
    final surface = AppColors.of(context).surface;

    return Stack(
      children: [
        SingleChildScrollView(
          controller: _scrollController,
          scrollDirection: Axis.horizontal,
          child: Row(
            children: [
              for (var index = 0; index < items.length; index++) ...[
                AppChip(
                  label: items[index].label,
                  selected: widget.selectedKey == items[index].key,
                  leading: items[index].key == TaskCategoryPresets.allKey
                      ? Icon(
                          AppIcons.crop_square_rounded,
                          size: AppActionTokens.iconSize(AppActionSize.sm),
                        )
                      : Icon(
                          AppTaskCategoryTokens.icon(items[index].key),
                          size: AppActionTokens.iconSize(AppActionSize.sm),
                          color: AppTaskCategoryTokens.color(items[index].key),
                        ),
                  variant: AppChipVariant.course,
                  size: AppActionSize.sm,
                  onTap: () => widget.onChanged(items[index].key),
                ),
                if (index < items.length - 1)
                  const SizedBox(width: AppSpacing.xs),
              ],
            ],
          ),
        ),
        if (_canScrollBack)
          Positioned(
            left: 0,
            top: 0,
            bottom: 0,
            child: IgnorePointer(
              child: SizedBox(
                width: AppSpacing.lg,
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.centerLeft,
                      end: Alignment.centerRight,
                      colors: [surface, surface.withValues(alpha: 0)],
                    ),
                  ),
                ),
              ),
            ),
          ),
        if (_canScrollForward)
          Positioned(
            right: 0,
            top: 0,
            bottom: 0,
            child: IgnorePointer(
              child: SizedBox(
                width: AppSpacing.lg,
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.centerLeft,
                      end: Alignment.centerRight,
                      colors: [surface.withValues(alpha: 0), surface],
                    ),
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  }

  void _scheduleMetricsUpdate() {
    if (_metricsUpdateScheduled) return;
    _metricsUpdateScheduled = true;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _metricsUpdateScheduled = false;
      if (mounted) _updateScrollHints();
    });
  }

  void _updateScrollHints() {
    if (!_scrollController.hasClients) return;
    final position = _scrollController.position;
    final canScrollBack = position.extentBefore > AppSpacing.micro;
    final canScrollForward = position.extentAfter > AppSpacing.micro;
    if (_canScrollBack == canScrollBack &&
        _canScrollForward == canScrollForward) {
      return;
    }
    setState(() {
      _canScrollBack = canScrollBack;
      _canScrollForward = canScrollForward;
    });
  }
}

class _FilterItem {
  const _FilterItem({required this.key, required this.label});

  final String key;
  final String label;
}
