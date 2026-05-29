import 'package:allflow/core/theme/app_colors.dart';
import 'package:allflow/core/theme/app_radius.dart';
import 'package:allflow/core/theme/app_shadows.dart';
import 'package:allflow/features/home/presentation/widgets/inbox_progress_panel_active_state.dart';
import 'package:allflow/features/home/presentation/widgets/inbox_progress_panel_empty_state.dart';
import 'package:allflow/features/home/presentation/widgets/inbox_progress_panel_tokens.dart';
import 'package:allflow/shared/widgets/app_card.dart';
import 'package:flutter/material.dart';

class InboxProgressPanel extends StatelessWidget {
  const InboxProgressPanel({
    super.key,
    required this.done,
    required this.total,
    required this.progress,
    required this.todayPending,
    required this.sharedPending,
  });

  final int done;
  final int total;
  final double progress;
  final int todayPending;
  final int sharedPending;

  @override
  Widget build(BuildContext context) {
    final noPendingTasks = todayPending == 0 && sharedPending == 0;
    return LayoutBuilder(
      builder: (context, constraints) {
        final compact = constraints.maxWidth <
            InboxProgressPanelTokens.compactWidthThreshold;
        final ringSize = compact
            ? InboxProgressPanelTokens.compactRingSize
            : InboxProgressPanelTokens.regularRingSize;

        if (noPendingTasks) {
          return InboxProgressPanelEmptyState(compact: compact);
        }

        return AppCard(
          padding: EdgeInsets.all(
            compact
                ? InboxProgressPanelTokens.compactCardPadding
                : InboxProgressPanelTokens.regularCardPadding,
          ),
          borderRadius: AppRadius.card,
          backgroundColor: AppColors.surfaceRaised,
          borderColor: AppColors.borderSubtle,
          shadow: AppShadows.cardSoft,
          child: InboxProgressPanelActiveState(
            compact: compact,
            ringSize: ringSize,
            done: done,
            total: total,
            progress: progress,
            todayPending: todayPending,
            sharedPending: sharedPending,
          ),
        );
      },
    );
  }
}
