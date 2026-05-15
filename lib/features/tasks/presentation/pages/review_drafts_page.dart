import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:allflow/core/l10n/context_l10n.dart';
import 'package:allflow/data/mock_data.dart';
import 'package:allflow/models/task.dart';
import 'package:allflow/features/tasks/presentation/pages/edit_task_page.dart';

class ReviewDraftsPage extends StatefulWidget {
  const ReviewDraftsPage({super.key});

  @override
  State<ReviewDraftsPage> createState() => _ReviewDraftsPageState();
}

class _ReviewDraftsPageState extends State<ReviewDraftsPage> {
  late final List<Task> _drafts;

  @override
  void initState() {
    super.initState();
    _drafts = [
      Task(
        id: 'd1',
        userId: 'mock_user',
        title: '提交物理实验报告',
        courseName: '物理',
        dueAt: DateTime.now().add(const Duration(hours: 6)),
        isImportant: true,
        sourceText: '物理实验通知：所有同学需在周五晚前提交实验报告，逾期不收。',
      ),
      Task(
        id: 'd2',
        userId: 'mock_user',
        title: '高数测验 4',
        courseName: '数学',
        dueAt: DateTime.now().add(const Duration(days: 1)),
        isImportant: false,
        sourceText: 'QQ群提醒：明天进行高数测验 4。',
      ),
    ];
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = context.l10n;
    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      appBar: AppBar(
        title: Text(
          l10n.draftsTitle,
          style:
              const TextStyle(color: Colors.black, fontWeight: FontWeight.bold),
        ),
        centerTitle: true,
        backgroundColor: theme.scaffoldBackgroundColor,
        elevation: 0,
        leading: const SizedBox(),
        actions: [
          IconButton(
            icon: const Icon(Icons.close, color: Colors.black),
            onPressed: () => Navigator.of(context).pop(),
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24),
            child: Text(
              l10n.draftsDetectedCount(_drafts.length),
              style: TextStyle(
                  color: theme.colorScheme.onSurfaceVariant, fontSize: 13),
            ),
          ),
          const SizedBox(height: 16),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.symmetric(horizontal: 24),
              children: [
                _buildSourceSummary(),
                const SizedBox(height: 24),
                ..._drafts.asMap().entries.map((entry) {
                  final index = entry.key;
                  final task = entry.value;
                  final needsConfirm = index == 1;
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 24),
                    child: _DraftCard(
                      task: task,
                      confidence: needsConfirm
                          ? l10n.draftsNeedsConfirmation
                          : l10n.draftsHighConfidence,
                      confidenceColor:
                          needsConfirm ? Colors.red : theme.colorScheme.primary,
                      borderColor: needsConfirm
                          ? Colors.red.withValues(alpha: 0.3)
                          : null,
                      onDelete: () {
                        setState(() => _drafts.removeAt(index));
                      },
                      onToggleImportant: (value) {
                        setState(() => task.isImportant = value);
                      },
                      onOpen: () {
                        Navigator.of(context).push(
                          MaterialPageRoute(
                              builder: (_) => EditTaskPage(task: task)),
                        );
                      },
                    ),
                  );
                }),
                const SizedBox(height: 80),
              ],
            ),
          ),
          _buildBottomActions(theme),
        ],
      ),
    );
  }

  Widget _buildSourceSummary() {
    final theme = Theme.of(context);
    final l10n = context.l10n;
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: theme.colorScheme.primary,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(Icons.description_outlined,
              color: theme.colorScheme.onPrimary, size: 20),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  l10n.draftsSourceSummary,
                  style: TextStyle(
                    color: theme.colorScheme.onPrimary.withValues(alpha: 0.7),
                    fontWeight: FontWeight.bold,
                    fontSize: 12,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  mockTasks.first.sourceText ?? l10n.draftsNoSourceText,
                  style: TextStyle(
                    color: theme.colorScheme.onPrimary,
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBottomActions(ThemeData theme) {
    final l10n = context.l10n;
    return Container(
      padding: const EdgeInsets.fromLTRB(24, 16, 24, 32),
      decoration: BoxDecoration(
        color: theme.colorScheme.surface,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 10,
            offset: const Offset(0, -5),
          ),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            children: [
              Expanded(
                child: OutlinedButton(
                  onPressed: _drafts.isEmpty
                      ? null
                      : () {
                          final task = _drafts.removeAt(0);
                          mockTasks.insert(0, task);
                          setState(() {});
                        },
                  style: OutlinedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: Text(
                    l10n.draftsAddToMyTodo,
                    style: TextStyle(
                      color: theme.colorScheme.onSurface,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: OutlinedButton(
                  onPressed: _drafts.isEmpty
                      ? null
                      : () {
                          setState(() {
                            _drafts.removeAt(0);
                          });
                        },
                  style: OutlinedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: Text(
                    l10n.draftsPostToSpace,
                    style: TextStyle(
                      color: theme.colorScheme.onSurface,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          SizedBox(
            width: double.infinity,
            height: 56,
            child: ElevatedButton(
              onPressed: _drafts.isEmpty
                  ? null
                  : () {
                      for (final draft in _drafts) {
                        mockTasks.insert(0, draft);
                      }
                      setState(() {
                        _drafts.clear();
                      });
                    },
              style: ElevatedButton.styleFrom(
                backgroundColor: theme.colorScheme.primary,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
                elevation: 0,
              ),
              child: Text(
                l10n.draftsConfirmAll,
                style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: theme.colorScheme.onPrimary),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _DraftCard extends StatelessWidget {
  const _DraftCard({
    required this.task,
    required this.confidence,
    required this.confidenceColor,
    required this.onDelete,
    required this.onToggleImportant,
    required this.onOpen,
    this.borderColor,
  });

  final Task task;
  final String confidence;
  final Color confidenceColor;
  final Color? borderColor;
  final VoidCallback onDelete;
  final ValueChanged<bool> onToggleImportant;
  final VoidCallback onOpen;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = context.l10n;
    final dueDate = DateFormat('yyyy-MM-dd', 'zh_CN').format(task.dueAt);
    final time = DateFormat('HH:mm', 'zh_CN').format(task.dueAt);

    return GestureDetector(
      onTap: onOpen,
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: theme.colorScheme.surface,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
              color: borderColor ??
                  theme.colorScheme.outlineVariant.withValues(alpha: 0.6)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.auto_awesome, color: confidenceColor, size: 16),
                const SizedBox(width: 8),
                Text(
                  confidence,
                  style: TextStyle(
                    color: confidenceColor,
                    fontWeight: FontWeight.bold,
                    fontSize: 12,
                  ),
                ),
                const Spacer(),
                GestureDetector(
                  onTap: onDelete,
                  child: Icon(
                    Icons.delete_outline,
                    color: theme.colorScheme.onSurfaceVariant,
                    size: 20,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),
            Text(
              l10n.draftsTaskTitle,
              style: TextStyle(
                color: theme.colorScheme.onSurfaceVariant,
                fontWeight: FontWeight.bold,
                fontSize: 11,
              ),
            ),
            const SizedBox(height: 8),
            _InputBox(Icons.email, task.title),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        l10n.draftsDueDate,
                        style: TextStyle(
                          color: theme.colorScheme.onSurfaceVariant,
                          fontWeight: FontWeight.bold,
                          fontSize: 11,
                        ),
                      ),
                      const SizedBox(height: 8),
                      _InputBox(Icons.calendar_today, dueDate),
                    ],
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        l10n.draftsTime,
                        style: TextStyle(
                          color: theme.colorScheme.onSurfaceVariant,
                          fontWeight: FontWeight.bold,
                          fontSize: 11,
                        ),
                      ),
                      const SizedBox(height: 8),
                      _InputBox(Icons.email, time),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),
            Row(
              children: [
                Icon(Icons.school_outlined,
                    size: 18, color: theme.colorScheme.onSurfaceVariant),
                const SizedBox(width: 8),
                Text(
                  task.courseName,
                  style: TextStyle(
                      color: theme.colorScheme.onSurfaceVariant, fontSize: 13),
                ),
                const Spacer(),
                Switch(
                  value: task.isImportant,
                  onChanged: onToggleImportant,
                  activeTrackColor:
                      theme.colorScheme.primary.withValues(alpha: 0.3),
                  activeThumbColor: theme.colorScheme.primary,
                ),
                const SizedBox(width: 8),
                Text(
                  l10n.draftsImportant,
                  style: TextStyle(
                      color: theme.colorScheme.onSurfaceVariant, fontSize: 13),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _InputBox extends StatelessWidget {
  const _InputBox(this.icon, this.value);

  final IconData icon;
  final String value;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
      decoration: BoxDecoration(
        color:
            theme.colorScheme.surfaceContainerHighest.withValues(alpha: 0.35),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Row(
        children: [
          Icon(icon, size: 18, color: theme.colorScheme.onSurfaceVariant),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              value,
              style: TextStyle(
                  fontWeight: FontWeight.w500,
                  color: theme.colorScheme.onSurface),
            ),
          ),
        ],
      ),
    );
  }
}
