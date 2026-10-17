part of 'app_slidable_action_row.dart';

class AppSlideCapsuleAction extends StatelessWidget {
  static const laneKey = ValueKey('app-slidable-action-lane');
  static const revealScaleKey = ValueKey('app-slidable-action-reveal-scale');

  const AppSlideCapsuleAction({
    super.key,
    required this.action,
    required this.actionIndex,
    required this.actionCount,
    required this.actionWidth,
  });

  final AppSlidableAction action;
  final int actionIndex;
  final int actionCount;
  final double actionWidth;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final paneData = ActionPane.of(context);
    // startPane(alignment.x = -1) → 胶囊贴 lane 右沿（=卡片左沿）
    // endPane  (alignment.x =  1) → 胶囊贴 lane 左沿（=卡片右沿）
    final edge = paneData == null
        ? Alignment.center
        : Alignment(-paneData.alignment.x, 0);
    final cardAdjacent = paneData != null &&
        ((paneData.alignment.x > 0 && actionIndex == 0) ||
            (paneData.alignment.x < 0 && actionIndex == actionCount - 1));
    final gap = AppSlidableTokens.capsuleGap +
        (cardAdjacent ? AppSlidableTokens.actionShadowOutset : 0);
    final leftGap = edge.x < 0 ? gap : AppSpacing.none;
    final rightGap = edge.x > 0 ? gap : AppSpacing.none;
    return Padding(
      padding: EdgeInsets.only(
        left: leftGap,
        right: rightGap,
      ),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final maxWidth = constraints.maxWidth.isFinite
              ? constraints.maxWidth
              : AppSlidableTokens.capsuleHeight;
          final buttonWidth = maxWidth < actionWidth ? maxWidth : actionWidth;
          final content = AppPressableSurface(
            onPressed: action.onPressed,
            semanticLabel: action.label,
            backgroundColor: action.backgroundColor,
            boxShadow: AppShadows.iconActionSurface(isDark),
            customBorder: action.showLabel
                ? AppShapes.smoothRect(AppSlidableTokens.capsuleHeight / 2)
                : AppShapes.circle(),
            padding: action.showLabel
                ? const EdgeInsets.symmetric(
                    horizontal: AppSlidableTokens.actionLabelHorizontalPadding,
                  )
                : null,
            constraints: BoxConstraints(
              minWidth: buttonWidth,
              maxWidth: buttonWidth,
              minHeight: AppSlidableTokens.capsuleHeight,
              maxHeight: AppSlidableTokens.capsuleHeight,
            ),
            child: Row(
              mainAxisSize: MainAxisSize.max,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  action.icon,
                  size: AppSlidableTokens.capsuleIconSize,
                  color: action.foregroundColor,
                ),
                if (action.showLabel) ...[
                  const SizedBox(width: AppSlidableTokens.actionLabelGap),
                  Flexible(
                    child: Text(
                      action.label,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTypography.bodySmall.copyWith(
                        color: action.foregroundColor,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ],
            ),
          );

          return _SlideCapsuleReveal(
            actionIndex: actionIndex,
            actionCount: actionCount,
            actionWidth: actionWidth,
            revealScale: action.showLabel
                ? AppSlidableTokens.labeledActionRevealScale
                : AppSlidableTokens.capsuleRevealScale,
            child: content,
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
    required this.showBottomDivider,
    required this.dividerIndent,
    required this.child,
  });

  final AppSlidableSurfaceStyle surfaceStyle;
  final double horizontalInset;
  final bool showBottomDivider;
  final double? dividerIndent;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);
    final surface = _buildSurface(context, colors);
    if (horizontalInset <= AppSpacing.none) return surface;

    final controller = Slidable.of(context);
    if (controller == null) return surface;

    return AnimatedBuilder(
      animation: controller.animation,
      child: surface,
      builder: (context, child) {
        final direction = controller.direction.value;
        final extentRatio = direction > 0
            ? controller.startActionPaneExtentRatio
            : direction < 0
                ? controller.endActionPaneExtentRatio
                : AppSpacing.none;
        final progress = extentRatio <= AppSpacing.none
            ? AppSpacing.none
            : (controller.animation.value / extentRatio)
                .clamp(AppMotion.hiddenProgress, AppMotion.visibleProgress)
                .toDouble();
        return Transform.translate(
          offset: Offset(-direction * horizontalInset * progress, 0),
          child: child,
        );
      },
    );
  }

  Widget _buildSurface(BuildContext context, AppColorsExtension colors) {
    if (surfaceStyle == AppSlidableSurfaceStyle.divider &&
        dividerIndent != null) {
      return Padding(
        padding: EdgeInsets.symmetric(horizontal: horizontalInset),
        child: Column(
          key: AppSlidableTaskRow.surfaceKey,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            child,
            if (showBottomDivider)
              Padding(
                padding: EdgeInsets.only(left: dividerIndent!),
                child: SizedBox(
                  height: AppSlidableTokens.dividerExtent,
                  child: Align(
                    alignment: Alignment.bottomCenter,
                    child: SizedBox(
                      height: AppSlidableTokens.hairlineThickness,
                      width: double.infinity,
                      child: ColoredBox(color: colors.border),
                    ),
                  ),
                ),
              ),
          ],
        ),
      );
    }
    if (surfaceStyle == AppSlidableSurfaceStyle.divider) {
      return Padding(
        padding: EdgeInsets.symmetric(horizontal: horizontalInset),
        child: Container(
          key: AppSlidableTaskRow.surfaceKey,
          decoration: BoxDecoration(
            color: Colors.transparent,
            border: Border(
              bottom: showBottomDivider
                  ? BorderSide(color: colors.borderSubtle)
                  : BorderSide.none,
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
        clipBehavior: Clip.none,
        decoration: ShapeDecoration(
          color: colors.taskCardSurface,
          shape: AppShapes.smoothRect(
            AppSlidableTokens.rowRadius,
            side: BorderSide(
              color: colors.borderSubtle
                  .withValues(alpha: AppSlidableTokens.cardBorderAlpha),
            ),
          ),
        ),
        child: child,
      ),
    );
  }
}

/// 露出区不铺底色——透明让页面灰底透出，胶囊固定在最终位置。
class _AppSlidableActionLaneMotion extends StatelessWidget {
  const _AppSlidableActionLaneMotion();

  @override
  Widget build(BuildContext context) {
    final paneData = ActionPane.of(context)!;
    return Padding(
      padding: EdgeInsetsDirectional.only(
        start: paneData.alignment.x < 0
            ? AppSlidableTokens.outerEdgeGap +
                AppSlidableTokens.actionShadowOutset
            : AppSpacing.none,
        top: AppSlidableTokens.actionShadowOutset,
        end: paneData.alignment.x > 0
            ? AppSlidableTokens.outerEdgeGap +
                AppSlidableTokens.actionShadowOutset
            : AppSpacing.none,
        bottom: AppSlidableTokens.actionShadowOutset,
      ),
      child: Flex(
        key: AppSlideCapsuleAction.laneKey,
        direction: paneData.direction,
        mainAxisAlignment: paneData.alignment.x > 0
            ? MainAxisAlignment.start
            : MainAxisAlignment.end,
        children: paneData.children,
      ),
    );
  }
}

class _SlideCapsuleReveal extends StatelessWidget {
  const _SlideCapsuleReveal({
    required this.actionIndex,
    required this.actionCount,
    required this.actionWidth,
    required this.revealScale,
    required this.child,
  });

  final int actionIndex;
  final int actionCount;
  final double actionWidth;
  final double revealScale;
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
        final rawProgress = (controller.animation.value / paneData.extentRatio)
            .clamp(AppMotion.hiddenProgress, AppMotion.visibleProgress)
            .toDouble();
        final progress = _actionRevealProgress(paneData, rawProgress);
        return SingleMotionBuilder(
          motion: AppMotion.slidableActionRevealMotion(context),
          from: AppMotion.hiddenProgress,
          value: progress,
          child: child,
          builder: (context, value, child) {
            final opacityValue = value
                .clamp(
                  AppMotion.hiddenProgress,
                  AppMotion.visibleProgress,
                )
                .toDouble();
            final scale =
                revealScale + (AppMotion.visibleProgress - revealScale) * value;
            return Transform.scale(
              key: AppSlideCapsuleAction.revealScaleKey,
              scale: scale,
              alignment: Alignment.center,
              child: Opacity(
                opacity: opacityValue,
                child: child,
              ),
            );
          },
        );
      },
    );
  }

  double _actionRevealProgress(ActionPaneData paneData, double paneProgress) {
    final paneWidth = AppSlidableTokens.actionPaneWidth(
      actionCount,
      actionWidth: actionWidth,
    );
    final exposedWidth = paneWidth * paneProgress;
    final revealOrder =
        paneData.alignment.x > 0 ? actionCount - actionIndex - 1 : actionIndex;
    final revealStart = AppSlidableTokens.outerEdgeGap +
        actionWidth +
        revealOrder * (actionWidth + AppSlidableTokens.capsuleGap);
    return exposedWidth >= revealStart
        ? AppMotion.visibleProgress
        : AppMotion.hiddenProgress;
  }
}
