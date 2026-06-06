import 'package:allflow/core/theme/app_colors.dart';
import 'package:allflow/core/theme/app_icons.dart';
import 'package:allflow/core/theme/app_motion.dart';
import 'package:allflow/core/theme/app_radius.dart';
import 'package:allflow/core/theme/app_slidable_tokens.dart';
import 'package:allflow/core/theme/app_spacing.dart';
import 'package:allflow/core/theme/app_typography.dart';
import 'package:allflow/shared/widgets/actions/app_pressable_surface.dart';
import 'package:flutter/material.dart';
import 'package:flutter_slidable/flutter_slidable.dart';
import 'package:motor/motor.dart';

class AppSlidableAction {
  const AppSlidableAction({
    required this.icon,
    required this.label,
    required this.backgroundColor,
    required this.onPressed,
  });

  final IconData icon;
  final String label;
  final Color backgroundColor;
  final VoidCallback onPressed;
}

class AppSlidableActionRow extends StatelessWidget {
  const AppSlidableActionRow({
    super.key,
    required this.child,
    this.startActions = const [],
    this.endActions = const [],
    this.groupTag,
  });

  final Widget child;
  final List<AppSlidableAction> startActions;
  final List<AppSlidableAction> endActions;
  final Object? groupTag;

  @override
  Widget build(BuildContext context) {
    final movingSurface = _AppSlidableMovingSurface(child: child);

    final Widget row;
    if (startActions.isEmpty && endActions.isEmpty) {
      row = movingSurface;
    } else {
      row = Slidable(
        key: key,
        groupTag: groupTag,
        startActionPane: _buildPane(startActions),
        endActionPane: _buildPane(endActions),
        child: movingSurface,
      );
    }

    // 卡间距放在 Slidable 之外：滑动时间距不动、露出页面灰底，
    // 每张卡作为独立实体滑出。单一来源，所有调用方自动获得一致间距。
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.sm),
      child: row,
    );
  }

  ActionPane? _buildPane(List<AppSlidableAction> actions) {
    if (actions.isEmpty) return null;
    return ActionPane(
      motion: const _AppSlidableActionLaneMotion(),
      extentRatio: actions.length > 1
          ? AppSlidableTokens.doubleActionExtentRatio
          : AppSlidableTokens.singleActionExtentRatio,
      children: [
        for (final action in actions)
          Expanded(
            child: AppSlideCapsuleAction(action: action),
          ),
      ],
    );
  }
}

class AppSlidableActionScope extends StatelessWidget {
  const AppSlidableActionScope({
    super.key,
    required this.child,
  });

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return SlidableAutoCloseBehavior(child: child);
  }
}

class AppSlidableTaskRow extends StatelessWidget {
  static const surfaceKey = ValueKey('app-slidable-task-row-surface');

  const AppSlidableTaskRow({
    super.key,
    required this.taskId,
    required this.completed,
    required this.onCompleteToggle,
    required this.onEdit,
    required this.child,
  });

  final String taskId;
  final bool completed;
  final VoidCallback onCompleteToggle;
  final VoidCallback onEdit;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return AppSlidableActionRow(
      key: ValueKey('slidable-task-$taskId'),
      groupTag: 'task-actions',
      startActions: [
        AppSlidableAction(
          icon: completed
              ? AppIcons.restart_alt_outlined
              : AppIcons.check_rounded,
          label: completed ? '恢复' : '完成',
          backgroundColor: completed ? AppColors.warning : AppColors.success,
          onPressed: onCompleteToggle,
        ),
      ],
      endActions: [
        AppSlidableAction(
          icon: AppIcons.edit_outlined,
          label: '编辑',
          backgroundColor: AppColors.primary,
          onPressed: onEdit,
        ),
      ],
      child: child,
    );
  }
}

class AppSlideCapsuleAction extends StatelessWidget {
  static const laneKey = ValueKey('app-slidable-action-lane');

  const AppSlideCapsuleAction({
    super.key,
    required this.action,
  });

  final AppSlidableAction action;

  @override
  Widget build(BuildContext context) {
    final content = AppPressableSurface(
      onPressed: action.onPressed,
      semanticLabel: action.label,
      backgroundColor: action.backgroundColor,
      borderRadius: BorderRadius.circular(AppRadius.pill),
      constraints: const BoxConstraints(
        minWidth: AppSlidableTokens.capsuleMinWidth,
        minHeight: AppSlidableTokens.capsuleHeight,
      ),
      padding: const EdgeInsets.symmetric(
        horizontal: AppSlidableTokens.capsuleHorizontalPadding,
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            action.icon,
            size: AppSlidableTokens.capsuleIconSize,
            color: Colors.white,
          ),
          const SizedBox(width: AppSpacing.xs2),
          Text(
            action.label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: AppTypography.button.copyWith(color: Colors.white),
          ),
        ],
      ),
    );

    return Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSlidableTokens.capsuleSideGap,
      ),
      child: Center(
        child: _SlideCapsuleReveal(child: content),
      ),
    );
  }
}

/// 滑动面 = 完整任务卡：白底 + 恒定四角圆角 + 细描边，作为实体整体滑出。
/// 不再依赖外层「大卡」分组，露出区直接是页面灰底 + 浮动胶囊。
class _AppSlidableMovingSurface extends StatelessWidget {
  const _AppSlidableMovingSurface({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Container(
      key: AppSlidableTaskRow.surfaceKey,
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: isDark ? AppColors.darkSurfaceRaised : AppColors.surfaceRaised,
        borderRadius: BorderRadius.circular(AppSlidableTokens.rowRadius),
        border: Border.all(
          color: (isDark ? AppColors.darkBorder : AppColors.borderSubtle)
              .withValues(alpha: AppSlidableTokens.cardBorderAlpha),
        ),
      ),
      child: child,
    );
  }
}

/// 露出区不再铺底色——透明让页面灰底透出，胶囊浮于其上。
/// 胶囊位置贴着卡片边缘动态滑入（非固定位置），与卡片边同速跟随。
class _AppSlidableActionLaneMotion extends StatelessWidget {
  const _AppSlidableActionLaneMotion();

  @override
  Widget build(BuildContext context) {
    final paneData = ActionPane.of(context)!;
    final controller = Slidable.of(context)!;
    final startOffset = Offset(paneData.alignment.x, paneData.alignment.y);
    final animation = controller.animation
        .drive(CurveTween(curve: Interval(0, paneData.extentRatio)))
        .drive(Tween(begin: startOffset, end: Offset.zero));

    return SlideTransition(
      position: animation,
      child: Flex(
        key: AppSlideCapsuleAction.laneKey,
        direction: paneData.direction,
        children: paneData.children,
      ),
    );
  }
}

class _SlideCapsuleReveal extends StatelessWidget {
  const _SlideCapsuleReveal({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    if (AppMotion.systemReduced(context)) return child;
    final controller = Slidable.of(context);
    final paneData = ActionPane.of(context);
    if (controller == null || paneData == null) return child;

    return AnimatedBuilder(
      animation: controller.animation,
      child: child,
      builder: (context, child) {
        final progress = (controller.animation.value / paneData.extentRatio)
            .clamp(AppMotion.hiddenProgress, AppMotion.visibleProgress)
            .toDouble();
        return SingleMotionBuilder(
          motion: AppMotion.taskInteractiveMotion(context),
          value: progress,
          child: child,
          builder: (context, value, child) {
            final clampedValue = value
                .clamp(
                  AppMotion.hiddenProgress,
                  AppMotion.visibleProgress,
                )
                .toDouble();
            final scale = AppSlidableTokens.capsuleRevealScale +
                (AppMotion.visibleProgress -
                        AppSlidableTokens.capsuleRevealScale) *
                    clampedValue;
            return Transform.scale(
              scale: scale,
              child: Opacity(
                opacity: clampedValue,
                child: child,
              ),
            );
          },
        );
      },
    );
  }
}
