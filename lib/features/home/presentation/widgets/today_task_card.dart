import 'package:allflow/models/task.dart';
import 'package:allflow/shared/widgets/task_card.dart';
import 'package:flutter/material.dart';

class TodayTaskCard extends StatelessWidget {
  const TodayTaskCard({
    super.key,
    required this.task,
    required this.isOverdue,
    required this.onTap,
    required this.onCompleteTap,
    this.compact = false,
    this.margin,
  });

  final Task task;
  final bool isOverdue;
  final VoidCallback onTap;
  final VoidCallback onCompleteTap;
  final bool compact;
  final EdgeInsetsGeometry? margin;

  @override
  Widget build(BuildContext context) {
    return TaskCard.fromTask(
      task: task,
      isOverdue: isOverdue,
      onTap: onTap,
      onCompleteTap: onCompleteTap,
      margin: margin,
    );
  }
}
