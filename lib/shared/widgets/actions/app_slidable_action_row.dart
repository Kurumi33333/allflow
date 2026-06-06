import 'package:allflow/core/theme/app_colors.dart';
import 'package:allflow/core/theme/app_icons.dart';
import 'package:allflow/core/theme/app_motion.dart';
import 'package:allflow/core/theme/app_radius.dart';
import 'package:allflow/core/theme/app_slidable_tokens.dart';
import 'package:allflow/core/theme/app_spacing.dart';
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

enum AppSlidableSurfaceStyle {
  card,
  divider,
}

class AppSlidableActionRow extends StatelessWidget {
  const AppSlidableActionRow({
    super.key,
    required this.child,
    this.startActions = const [],
    this.endActions = const [],
    this.groupTag,
    this.surfaceStyle = AppSlidableSurfaceStyle.card,
    this.horizontalSurfaceInset = AppSpacing.none,
  });

  final Widget child;
  final List<AppSlidableAction> startActions;
  final List<AppSlidableAction> endActions;
  final Object? groupTag;
  final AppSlidableSurfaceStyle surfaceStyle;
  final double horizontalSurfaceInset;

  @override
  Widget build(BuildContext context) {
    final movingSurface = _AppSlidableMovingSurface(
      surfaceStyle: surfaceStyle,
      horizontalInset: horizontalSurfaceInset,
      child: child,
    );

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

    final bottomGap = switch (surfaceStyle) {
      AppSlidableSurfaceStyle.card => AppSpacing.sm,
      AppSlidableSurfaceStyle.divider => AppSpacing.none,
    };

    return Padding(
      padding: EdgeInsets.only(bottom: bottomGap),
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
    required this.onDelete,
    required this.child,
    this.surfaceStyle = AppSlidableSurfaceStyle.card,
    this.horizontalSurfaceInset = AppSpacing.none,
  });

  final String taskId;
  final bool completed;
  final VoidCallback onCompleteToggle;
  final VoidCallback onEdit;
  final VoidCallback onDelete;
  final Widget child;
  final AppSlidableSurfaceStyle surfaceStyle;
  final double horizontalSurfaceInset;

  @override
  Widget build(BuildContext context) {
    return AppSlidableActionRow(
      key: ValueKey('slidable-task-$taskId'),
      groupTag: 'task-actions',
      surfaceStyle: surfaceStyle,
      horizontalSurfaceInset: horizontalSurfaceInset,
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
        AppSlidableAction(
          icon: AppIcons.delete_outline,
          label: '删除',
          backgroundColor: AppColors.error,
          onPressed: onDelete,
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
    final paneData = ActionPane.of(context);
    // startPane(alignment.x = -1) → 胶囊贴 lane 右沿（=卡片左沿）
    // endPane  (alignment.x =  1) → 胶囊贴 lane 左沿（=卡片右沿）
    final edge = paneData == null
        ? Alignment.center
        : Alignment(-paneData.alignment.x, 0);
    return Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSlidableTokens.capsuleSideGap,
      ),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final maxWidth = constraints.maxWidth.isFinite
              ? constraints.maxWidth
              : AppSlidableTokens.capsuleMinWidth;
          final minWidth = maxWidth < AppSlidableTokens.capsuleMinWidth
              ? maxWidth
              : AppSlidableTokens.capsuleMinWidth;
          final content = AppPressableSurface(
            onPressed: action.onPressed,
            semanticLabel: action.label,
            backgroundColor: action.backgroundColor,
            borderRadius: BorderRadius.circular(AppRadius.pill),
            constraints: BoxConstraints(
              minWidth: minWidth,
              maxWidth: maxWidth,
              minHeight: AppSlidableTokens.capsuleHeight,
            ),
            padding: const EdgeInsets.symmetric(
              horizontal: AppSlidableTokens.capsuleHorizontalPadding,
            ),
            child: Row(
              mainAxisSize: MainAxisSize.max,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  action.icon,
                  size: AppSlidableTokens.capsuleIconSize,
                  color: Colors.white,
                ),
              ],
            ),
          );

          return Align(
            alignment: edge,
            child: _SlideCapsuleReveal(child: content),
          );
        },
      ),
    );
  }
}

/// 滑动面 = 完整任务卡：白底 + 恒定四角圆角 + 细描边，作为实体整体滑出。
/// 不再依赖外层「大卡」分组，露出区直接是页面灰底 + 浮动胶囊。
class _AppSlidableMovingSurface extends StatelessWidget {
  const _AppSlidableMovingSurface({
    required this.surfaceStyle,
    required this.horizontalInset,
    required this.child,
  });

  final AppSlidableSurfaceStyle surfaceStyle;
  final double horizontalInset;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    if (surfaceStyle == AppSlidableSurfaceStyle.divider) {
      return Padding(
        padding: EdgeInsets.symmetric(horizontal: horizontalInset),
        child: Container(
          key: AppSlidableTaskRow.surfaceKey,
          decoration: const BoxDecoration(
            color: Colors.transparent,
            border: Border(
              bottom: BorderSide(color: AppColors.divider),
            ),
          ),
          child: child,
        ),
      );
    }

    return Padding(
      padding: EdgeInsets.symmetric(horizontal: horizontalInset),
      child: Container(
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
      ),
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
              alignment: Alignment(-paneData.alignment.x, 0),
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
