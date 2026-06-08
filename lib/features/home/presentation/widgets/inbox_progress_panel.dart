import 'package:allflow/core/theme/app_colors.dart';
import 'package:allflow/core/theme/app_radius.dart';
import 'package:allflow/core/theme/app_shadows.dart';
import 'package:allflow/features/home/presentation/widgets/inbox_progress_panel_active_state.dart';
import 'package:allflow/features/home/presentation/widgets/inbox_progress_panel_tokens.dart';
import 'package:allflow/shared/widgets/app_card.dart';
import 'package:flutter/material.dart';

class InboxProgressPanel extends StatelessWidget {
  const InboxProgressPanel({
    super.key,
    required this.done,
    required this.total,
    required this.progress,
  });

  final int done;
  final int total;
  final double progress;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return LayoutBuilder(
      builder: (context, constraints) {
        final compact = constraints.maxWidth <
            InboxProgressPanelTokens.compactWidthThreshold;
        final ringSize = compact
            ? InboxProgressPanelTokens.compactRingSize
            : InboxProgressPanelTokens.regularRingSize;

        return AppCard(
          padding: EdgeInsets.all(
            compact
                ? InboxProgressPanelTokens.compactCardPadding
                : InboxProgressPanelTokens.regularCardPadding,
          ),
          borderRadius: AppRadius.card,
          backgroundColor:
              isDark ? AppColors.darkSurfaceRaised : AppColors.surfaceRaised,
          borderColor: isDark ? AppColors.darkBorder : AppColors.borderSubtle,
          shadow: AppShadows.cardSoft,
          child: InboxProgressPanelActiveState(
            compact: compact,
            ringSize: ringSize,
            done: done,
            total: total,
            progress: progress,
          ),
        );
      },
    );
  }
}
