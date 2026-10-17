import 'package:allflow/core/auth/current_user.dart';
import 'package:allflow/core/formatters/date_formatters.dart';
import 'package:allflow/core/theme/app_colors.dart';
import 'package:allflow/core/theme/app_icon_tokens.dart';
import 'package:allflow/core/theme/app_icons.dart';
import 'package:allflow/core/theme/app_spacing.dart';
import 'package:allflow/core/theme/app_typography.dart';
import 'package:allflow/models/shared_task_update_event.dart';
import 'package:allflow/models/space_member.dart';
import 'package:allflow/features/spaces/presentation/widgets/space_member_row.dart';
import 'package:allflow/features/spaces/presentation/widgets/space_group_card.dart';
import 'package:flutter/material.dart';

class SpaceActivityFeed extends StatelessWidget {
  const SpaceActivityFeed({
    super.key,
    required this.events,
    required this.members,
    this.cardColor,
  });

  final List<SharedTaskUpdateEvent> events;
  final List<SpaceMember> members;
  final Color? cardColor;

  @override
  Widget build(BuildContext context) {
    if (events.isEmpty) return const SizedBox.shrink();
    final visibleEvents = events.take(5).toList(growable: false);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const SpaceSectionHeader(label: '最近动态'),
        const SizedBox(height: AppSpacing.sm),
        SpaceGroupCard(
          color: cardColor,
          children: [
            for (final event in visibleEvents)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: AppSpacing.md3),
                child: _ActivityRow(event: event, members: members),
              ),
          ],
        ),
      ],
    );
  }
}

class _ActivityRow extends StatelessWidget {
  const _ActivityRow({required this.event, required this.members});

  final SharedTaskUpdateEvent event;
  final List<SpaceMember> members;

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        DecoratedBox(
          decoration: BoxDecoration(
            color: colors.primary,
            shape: BoxShape.circle,
          ),
          child: SizedBox.square(
            dimension: AppSpacing.lg2,
            child: Icon(
              _iconFor(event.changedFields),
              size: AppIconTokens.xs,
              color: Colors.white,
            ),
          ),
        ),
        const SizedBox(width: AppSpacing.sm),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                '${_actorName(event.updatedBy)}${_messageFor(event.changedFields)}',
                style: AppTypography.bodyMedium.copyWith(
                  color: colors.textPrimary,
                ),
              ),
              const SizedBox(height: AppSpacing.micro),
              Text(
                formatTaskListTime(event.createdAt),
                style: AppTypography.meta.copyWith(
                  color: colors.textTertiary,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  String _actorName(String userId) {
    if (userId == currentUserIdOrLocal()) return '你';
    for (final member in members) {
      if (member.userId == userId) return memberDisplayName(member);
    }
    return '成员';
  }

  String _messageFor(List<String> fields) {
    if (fields.contains('due_at')) return '修改了截止时间';
    if (fields.contains('completed')) return '完成了任务';
    if (fields.contains('ignored')) return '忽略了任务';
    if (fields.contains('restored')) return '恢复了任务';
    if (fields.contains('pulled')) return '添加到自己的待办';
    if (fields.contains('created')) return '发布了任务';
    if (fields.contains('deleted')) return '删除了任务';
    if (fields.contains('title')) return '修改了标题';
    if (fields.contains('important')) return '修改了重要性';
    if (fields.contains('note')) return '修改了备注';
    if (fields.contains('source')) return '修改了来源文本';
    return '更新了任务';
  }

  IconData _iconFor(List<String> fields) {
    if (fields.contains('completed')) return AppIcons.check_circle_outline;
    if (fields.contains('ignored')) return AppIcons.visibility_off;
    if (fields.contains('due_at')) return AppIcons.calendar_today_outlined;
    return AppIcons.notes_outlined;
  }
}
