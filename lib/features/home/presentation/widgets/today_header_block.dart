import 'package:allflow/core/l10n/context_l10n.dart';
import 'package:allflow/core/theme/app_colors.dart';
import 'package:allflow/core/theme/app_typography.dart';
import 'package:allflow/features/home/presentation/widgets/today_entrance_fade_slide.dart';
import 'package:flutter/material.dart';

class TodayHeaderBlock extends StatelessWidget {
  const TodayHeaderBlock({
    super.key,
    required this.dateStr,
    required this.pendingCount,
  });

  final String dateStr;
  final int pendingCount;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        TodayEntranceFadeSlide(
          delay: Duration.zero,
          child: Text(
            l10n.commonToday,
            style: AppTypography.headlineLarge.copyWith(
              color: AppColors.textPrimary,
            ),
          ),
        ),
        const SizedBox(height: 6),
        TodayEntranceFadeSlide(
          delay: const Duration(milliseconds: 24),
          child: Text(
            '$dateStr · $pendingCount 待完成',
            style: AppTypography.bodyLarge.copyWith(
              color: AppColors.textSecondary,
              fontWeight: FontWeight.w400,
            ),
          ),
        ),
      ],
    );
  }
}
