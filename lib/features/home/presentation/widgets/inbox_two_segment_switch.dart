import 'dart:ui';

import 'package:allflow/core/theme/app_spacing.dart';
import 'package:allflow/shared/widgets/actions/app_segmented_control.dart';
import 'package:flutter/material.dart';

class InboxTwoSegmentSwitch extends StatelessWidget {
  const InboxTwoSegmentSwitch({
    super.key,
    required this.selectedIndex,
    required this.onChanged,
    this.sharedBadgeCount = 0,
  });

  final int selectedIndex;
  final ValueChanged<int> onChanged;
  final int sharedBadgeCount;

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(999),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: AppSpacing.md, sigmaY: AppSpacing.md),
        child: AppSegmentedControl<int>(
          value: selectedIndex,
          onChanged: onChanged,
          items: [
            const AppSegmentedControlItem<int>(value: 0, label: '待办任务'),
            AppSegmentedControlItem<int>(
              value: 1,
              label: '共享任务',
              trailing: sharedBadgeCount > 0
                  ? Container(
                      width: 6,
                      height: 6,
                      decoration: BoxDecoration(
                        color: Theme.of(context).colorScheme.error,
                        shape: BoxShape.circle,
                      ),
                    )
                  : null,
            ),
          ],
        ),
      ),
    );
  }
}
