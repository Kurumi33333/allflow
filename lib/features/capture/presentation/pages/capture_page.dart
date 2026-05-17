import 'package:allflow/core/l10n/context_l10n.dart';
import 'package:allflow/features/capture/presentation/providers/capture_drafts_provider.dart';
import 'package:allflow/features/settings/presentation/providers/settings_provider.dart';
import 'package:allflow/features/tasks/presentation/pages/edit_task_page.dart';
import 'package:allflow/features/tasks/presentation/pages/review_drafts_page.dart';
import 'package:allflow/models/task.dart';
import 'package:allflow/services/speech/speech_service.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:uuid/uuid.dart';

enum _CaptureOptionType { pasteText, voiceInput, manualEntry }

class CapturePage extends ConsumerStatefulWidget {
  const CapturePage({super.key});

  @override
  ConsumerState<CapturePage> createState() => _CapturePageState();
}

class _CapturePageState extends ConsumerState<CapturePage> {
  static const _optionConfigs = [
    _CaptureOption(
      type: _CaptureOptionType.pasteText,
      icon: Icons.assignment_outlined,
      iconColor: Color(0xFF6750A4),
      bgColor: Color(0xFFF0EFFF),
    ),
    _CaptureOption(
      type: _CaptureOptionType.voiceInput,
      icon: Icons.mic_none_outlined,
      iconColor: Color(0xFF5D5FEF),
      bgColor: Color(0xFFF1FBFF),
    ),
    _CaptureOption(
      type: _CaptureOptionType.manualEntry,
      icon: Icons.edit_outlined,
      iconColor: Colors.black87,
      bgColor: Color(0xFFFAFAFA),
    ),
  ];

  final TextEditingController _quickAddController = TextEditingController();
  _QuickTag? _selectedTag;

  @override
  void dispose() {
    _quickAddController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = context.l10n;
    final saveSourceText = ref.watch(settingsProvider.select((value) => value.saveSourceText));
    final options = [
      _CaptureOptionUi(
        config: _optionConfigs[0],
        title: l10n.capturePasteText,
        subtitle: saveSourceText ? l10n.capturePasteTextSubtitle : '已关闭原始文本保存',
      ),
      _CaptureOptionUi(
        config: _optionConfigs[1],
        title: l10n.captureVoiceInput,
        subtitle: l10n.captureVoiceInputSubtitle,
      ),
      _CaptureOptionUi(
        config: _optionConfigs[2],
        title: l10n.captureManualEntry,
        subtitle: l10n.captureManualEntrySubtitle,
      ),
    ];
    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      appBar: AppBar(
        backgroundColor: theme.scaffoldBackgroundColor,
        elevation: 0,
        actions: [
          IconButton(
            icon: Icon(Icons.close, color: theme.colorScheme.onSurface),
            onPressed: () => Navigator.of(context).pop(),
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: Column(
        children: [
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 24),
              child: Column(
                children: [
                  Text(
                    l10n.captureTitle,
                    style: TextStyle(
                        fontSize: 28,
                        fontWeight: FontWeight.bold,
                        color: theme.colorScheme.onSurface),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    l10n.captureSubtitle,
                    style: TextStyle(
                        color: theme.colorScheme.onSurfaceVariant,
                        fontSize: 16),
                  ),
                  const SizedBox(height: 32),
                  Row(
                    children: [
                      Expanded(
                        child: _SquareOption(
                          icon: Icons.camera_alt_outlined,
                          iconColor: const Color(0xFFFF5D5D),
                          bgColor: const Color(0xFFFFE8E8),
                          title: l10n.capturePhoto,
                          onTap: () => _openComposer(
                            context,
                            title: l10n.capturePhoto,
                            hint: l10n.captureQuickAddHint,
                          ),
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: _SquareOption(
                          icon: Icons.image_outlined,
                          iconColor: const Color(0xFF5D5FEF),
                          bgColor: const Color(0xFFF0EFFF),
                          title: l10n.captureGallery,
                          onTap: () => _openComposer(
                            context,
                            title: l10n.captureGallery,
                            hint: l10n.captureQuickAddHint,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  ...options.map(
                    (opt) => Padding(
                      padding: const EdgeInsets.only(bottom: 16),
                      child: _FullWidthOption(
                        icon: opt.config.icon,
                        iconColor: opt.config.iconColor,
                        bgColor: opt.config.bgColor,
                        title: opt.title,
                        subtitle: opt.subtitle,
                        onTap: () => _handleOptionTap(context, opt.config.type),
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  _buildPrivacyBanner(context, saveSourceText),
                ],
              ),
            ),
          ),
          _buildQuickAddSection(context),
        ],
      ),
    );
  }

  void _handleOptionTap(BuildContext context, _CaptureOptionType type) {
    switch (type) {
      case _CaptureOptionType.pasteText:
        _openComposer(
          context,
          title: context.l10n.capturePasteText,
          hint: context.l10n.captureQuickAddHint,
        );
        break;
      case _CaptureOptionType.voiceInput:
        _startVoiceCapture(context);
        break;
      case _CaptureOptionType.manualEntry:
        Navigator.of(context).push(
          MaterialPageRoute(builder: (_) => const EditTaskPage()),
        );
        break;
    }
  }

  Future<void> _startVoiceCapture(BuildContext context) async {
    final service = SpeechService.instance;
    final ok = await service.initialize();
    if (!ok) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('无法初始化语音识别')),
        );
      }
      return;
    }
    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('正在聆听，请说话...')),
      );
    }
    await service.startListening(
      onResult: (text) {
        if (text.trim().isNotEmpty && context.mounted) {
          _captureText(context, text);
        }
      },
    );
  }

  Future<void> _openComposer(
    BuildContext context, {
    required String title,
    required String hint,
  }) async {
    final controller = TextEditingController();
    final theme = Theme.of(context);
    final l10n = context.l10n;
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: theme.scaffoldBackgroundColor,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) {
        return Padding(
          padding: EdgeInsets.only(
            bottom: MediaQuery.of(ctx).viewInsets.bottom,
            left: 24,
            right: 24,
            top: 24,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(title,
                  style: const TextStyle(
                      fontSize: 18, fontWeight: FontWeight.bold)),
              const SizedBox(height: 16),
              TextField(
                controller: controller,
                autofocus: true,
                maxLines: 6,
                minLines: 3,
                decoration: InputDecoration(
                  hintText: hint,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              SizedBox(
                width: double.infinity,
                height: 48,
                child: ElevatedButton(
                  onPressed: () {
                    final text = controller.text.trim();
                    Navigator.of(ctx).pop();
                    if (text.isNotEmpty) {
                      _captureText(context, text);
                    }
                  },
                  child: Text(l10n.draftsConfirmAll),
                ),
              ),
              const SizedBox(height: 24),
            ],
          ),
        );
      },
    );
    controller.dispose();
  }

  Future<void> _captureText(BuildContext context, String text) async {
    final notifier = ref.read(captureDraftsProvider.notifier);
    notifier.setProcessing(true);
    final drafts = _buildDraftsFromText(text);
    notifier.setDrafts(drafts, sourceText: text);
    if (context.mounted) {
      await Navigator.of(context).push(
        MaterialPageRoute(builder: (_) => const ReviewDraftsPage()),
      );
    }
  }

  List<Task> _buildDraftsFromText(String text) {
    final userId =
        Supabase.instance.client.auth.currentUser?.id ?? 'local_user';
    final lines = text
        .split(RegExp(r'\r?\n'))
        .map((l) => l.trim())
        .where((l) => l.isNotEmpty)
        .toList();
    if (lines.isEmpty) return const [];
    return lines.map((line) {
      final now = DateTime.now();
      return Task(
        id: const Uuid().v4(),
        userId: userId,
        title: line,
        dueAt: DateTime(now.year, now.month, now.day + 1),
        courseName: '',
        isImportant: false,
        status: TaskStatus.pending,
        sourceText: text,
      );
    }).toList();
  }

  Widget _buildPrivacyBanner(BuildContext context, bool saveSourceText) {
    final theme = Theme.of(context);
    final l10n = context.l10n;
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: theme.colorScheme.surfaceContainerHighest.withValues(alpha: 0.35),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(Icons.info_outline,
              size: 20, color: theme.colorScheme.onSurfaceVariant),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              saveSourceText ? l10n.capturePrivacyNotice : '已关闭原始文本保存，系统只保留结构化结果。',
              style: TextStyle(
                color: theme.colorScheme.onSurfaceVariant,
                fontSize: 12,
                height: 1.4,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildQuickAddSection(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = context.l10n;
    final quickTags = [
      (tag: _QuickTag.exam, label: l10n.captureTagExam),
      (tag: _QuickTag.assignment, label: l10n.captureTagAssignment),
      (tag: _QuickTag.meeting, label: l10n.captureTagMeeting),
    ];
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
        children: [
          Row(
            children: [
              const Icon(Icons.bolt, color: Colors.grey, size: 18),
              const SizedBox(width: 8),
              Expanded(
                child: TextField(
                  controller: _quickAddController,
                  decoration: InputDecoration(
                    hintText: l10n.captureQuickAddHint,
                    hintStyle: TextStyle(
                        color: theme.colorScheme.onSurfaceVariant,
                        fontSize: 14),
                    border: InputBorder.none,
                  ),
                ),
              ),
              Container(
                decoration: BoxDecoration(
                  color: theme.colorScheme.primary,
                  shape: BoxShape.circle,
                ),
                child: IconButton(
                  icon: Icon(Icons.arrow_upward,
                      color: theme.colorScheme.onPrimary),
                  onPressed: () {
                    final text = _quickAddController.text.trim();
                    if (text.isEmpty) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(content: Text(l10n.captureEmptyQuickAdd)),
                      );
                      return;
                    }
                    _captureText(context, text);
                  },
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: quickTags.map((entry) {
                final isSelected = _selectedTag == entry.tag;
                return Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: _TagChip(
                    label: entry.label,
                    isSelected: isSelected,
                    onTap: () => setState(
                        () => _selectedTag = isSelected ? null : entry.tag),
                  ),
                );
              }).toList(),
            ),
          ),
        ],
      ),
    );
  }
}

class _CaptureOption {
  const _CaptureOption({
    required this.type,
    required this.icon,
    required this.iconColor,
    required this.bgColor,
  });

  final _CaptureOptionType type;
  final IconData icon;
  final Color iconColor;
  final Color bgColor;
}

class _CaptureOptionUi {
  const _CaptureOptionUi(
      {required this.config, required this.title, required this.subtitle});

  final _CaptureOption config;
  final String title;
  final String subtitle;
}

enum _QuickTag { exam, assignment, meeting }

class _FullWidthOption extends StatelessWidget {
  const _FullWidthOption({
    required this.icon,
    required this.iconColor,
    required this.bgColor,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  final IconData icon;
  final Color iconColor;
  final Color bgColor;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: theme.colorScheme.surface,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
              color: theme.colorScheme.outlineVariant.withValues(alpha: 0.6)),
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: bgColor,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(icon, color: iconColor),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                      color: theme.colorScheme.onSurface,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    subtitle,
                    style: TextStyle(
                        color: theme.colorScheme.onSurfaceVariant,
                        fontSize: 12),
                  ),
                ],
              ),
            ),
            Icon(Icons.chevron_right,
                color: theme.colorScheme.onSurfaceVariant),
          ],
        ),
      ),
    );
  }
}

class _SquareOption extends StatelessWidget {
  const _SquareOption({
    required this.icon,
    required this.iconColor,
    required this.bgColor,
    required this.title,
    required this.onTap,
  });

  final IconData icon;
  final Color iconColor;
  final Color bgColor;
  final String title;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 24),
        decoration: BoxDecoration(
          color: theme.colorScheme.surface,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
              color: theme.colorScheme.outlineVariant.withValues(alpha: 0.6)),
        ),
        child: Column(
          children: [
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(color: bgColor, shape: BoxShape.circle),
              child: Icon(icon, color: iconColor),
            ),
            const SizedBox(height: 12),
            Text(
              title,
              style: TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 16,
                  color: theme.colorScheme.onSurface),
            ),
          ],
        ),
      ),
    );
  }
}

class _TagChip extends StatelessWidget {
  const _TagChip({
    required this.label,
    required this.isSelected,
    required this.onTap,
  });

  final String label;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        decoration: BoxDecoration(
          color: isSelected
              ? theme.colorScheme.primary
              : theme.colorScheme.surface,
          borderRadius: BorderRadius.circular(999),
          border: Border.all(
              color: theme.colorScheme.outlineVariant.withValues(alpha: 0.6)),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontWeight: FontWeight.bold,
            fontSize: 12,
            color: isSelected
                ? theme.colorScheme.onPrimary
                : theme.colorScheme.onSurface,
          ),
        ),
      ),
    );
  }
}
