import 'package:allflow/core/l10n/context_l10n.dart';
import 'package:allflow/core/theme/app_colors.dart';
import 'package:allflow/core/theme/app_icons.dart';
import 'package:allflow/core/theme/app_motion.dart';
import 'package:allflow/core/theme/app_shadows.dart';
import 'package:allflow/core/theme/app_shapes.dart';
import 'package:allflow/core/theme/app_spacing.dart';
import 'package:allflow/core/theme/app_typography.dart';
import 'package:allflow/features/home/presentation/widgets/inbox_page_tokens.dart';
import 'package:allflow/models/task.dart';
import 'package:allflow/shared/widgets/actions/app_pressable_surface.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

/// 收集箱顶部的今日概览：日期、今日剩余、今日进度和逾期入口。
class InboxTodayOverviewCard extends StatelessWidget {
  const InboxTodayOverviewCard({
    super.key,
    required this.now,
    required this.completed,
    required this.todayPendingCount,
    required this.overdueCount,
    this.onOverdueReview,
  });

  final DateTime now;
  final List<Task> completed;
  final int todayPendingCount;
  final int overdueCount;
  final VoidCallback? onOverdueReview;

  int get _doneToday {
    var count = 0;
    for (final task in completed) {
      final at = task.completedAt;
      if (at != null && DateUtils.isSameDay(at, now)) count++;
    }
    return count;
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final doneToday = _doneToday;
    final todayTotal = doneToday + todayPendingCount;
    final progress = todayTotal == 0 ? 0.0 : doneToday / todayTotal;
    final muted =
        Colors.white.withValues(alpha: InboxPageTokens.heroMutedAlpha);
    final headline = todayPendingCount > 0
        ? '今天还有 $todayPendingCount 项待办'
        : todayTotal > 0
            ? '今天的任务都完成了'
            : '今天没有安排，轻松一点';

    return DecoratedBox(
      decoration: ShapeDecoration(
        gradient: AppColors.heroGradient(isDark),
        shape: AppShapes.smoothRect(InboxPageTokens.heroRadius),
        shadows: AppShadows.tinted(
          AppColors.heroGradientEnd,
          alpha: isDark ? 0 : InboxPageTokens.heroShadowAlpha,
          blur: AppSpacing.lg,
          y: AppSpacing.sm,
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.all(InboxPageTokens.heroPadding),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              DateFormat('M月d日 EEEE', 'zh_CN').format(now),
              style: AppTypography.captionBold.copyWith(color: muted),
            ),
            const SizedBox(height: AppSpacing.xs2),
            Text(
              headline,
              style: AppTypography.headlineMedium.copyWith(
                color: Colors.white,
                fontSize: InboxPageTokens.heroHeadlineSize,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: AppSpacing.md),
            Row(
              children: [
                Expanded(
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(
                      InboxPageTokens.heroProgressHeight,
                    ),
                    child: TweenAnimationBuilder<double>(
                      tween: Tween(end: progress),
                      duration: AppMotion.normal,
                      builder: (context, value, _) => LinearProgressIndicator(
                        value: value,
                        minHeight: InboxPageTokens.heroProgressHeight,
                        color: Colors.white,
                        backgroundColor: Colors.white.withValues(
                          alpha: InboxPageTokens.heroTrackAlpha,
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: AppSpacing.md3),
                Text(
                  '今日 $doneToday/$todayTotal',
                  style: AppTypography.captionBold.copyWith(color: muted),
                ),
              ],
            ),
            if (overdueCount > 0) ...[
              const SizedBox(height: AppSpacing.md),
              _HeroPill(
                icon: AppIcons.warning_amber,
                label: '$overdueCount 项逾期 · ${context.l10n.inboxOverdueReview}',
                onPressed: onOverdueReview,
                semanticLabel: context.l10n.inboxOverdueReviewTooltip,
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _HeroPill extends StatelessWidget {
  const _HeroPill({
    required this.icon,
    required this.label,
    required this.onPressed,
    required this.semanticLabel,
  });

  final IconData icon;
  final String label;
  final VoidCallback? onPressed;
  final String semanticLabel;

  @override
  Widget build(BuildContext context) {
    final content = Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: AppSpacing.md2, color: Colors.white),
        const SizedBox(width: AppSpacing.xs2),
        Text(
          label,
          style: AppTypography.captionBold.copyWith(color: Colors.white),
        ),
        const SizedBox(width: AppSpacing.xs),
        Icon(
          AppIcons.chevron_right_rounded,
          size: AppSpacing.md2,
          color: Colors.white,
        ),
      ],
    );
    return AppPressableSurface(
      onPressed: onPressed,
      semanticLabel: semanticLabel,
      backgroundColor:
          Colors.white.withValues(alpha: InboxPageTokens.heroPillAlpha),
      customBorder: const StadiumBorder(),
      widthFactor: 1,
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.md3,
        vertical: AppSpacing.xs2,
      ),
      child: content,
    );
  }
}
