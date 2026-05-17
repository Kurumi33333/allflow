import 'package:allflow/core/l10n/context_l10n.dart';
import 'package:allflow/core/theme/app_radius.dart';
import 'package:allflow/core/theme/app_spacing.dart';
import 'package:allflow/core/theme/app_typography.dart';
import 'package:allflow/features/capture/presentation/providers/capture_drafts_provider.dart';
import 'package:allflow/features/settings/presentation/providers/settings_provider.dart';
import 'package:allflow/features/tasks/presentation/pages/edit_task_page.dart';
import 'package:allflow/features/tasks/presentation/pages/review_drafts_page.dart';
import 'package:allflow/models/task.dart';
import 'package:allflow/services/speech/speech_service.dart';
import 'package:allflow/shared/widgets/app_card.dart';
import 'package:allflow/shared/widgets/app_page_header.dart';
import 'package:allflow/shared/widgets/app_page_scaffold.dart';
import 'package:allflow/shared/widgets/app_primary_button.dart';
import 'package:allflow/shared/widgets/app_tag_chip.dart';
import 'package:allflow/shared/widgets/app_task_card.dart';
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
    final saveSourceText =
        ref.watch(settingsProvider.select((value) => value.saveSourceText));
    final optionConfigs = [
      _CaptureOption(
        type: _CaptureOptionType.pasteText,
        icon: Icons.assignment_outlined,
        iconColor: theme.colorScheme.primary,
        bgColor: theme.colorScheme.primaryContainer,
      ),
      _CaptureOption(
        type: _CaptureOptionType.voiceInput,
        icon: Icons.mic_none_outlined,
        iconColor: theme.colorScheme.tertiary,
        bgColor: theme.colorScheme.tertiaryContainer,
      ),
      _CaptureOption(
        type: _CaptureOptionType.manualEntry,
        icon: Icons.edit_outlined,
        iconColor: theme.colorScheme.onSurface,
        bgColor: theme.colorScheme.surfaceContainerHighest
            .withValues(alpha: 0.35),
      ),
    ];
    final options = [
      _CaptureOptionUi(
        config: optionConfigs[0],
        title: l10n.capturePasteText,
        subtitle: saveSourceText
            ? l10n.capturePasteTextSubtitle
            : l10n.captureSourceTextDisabled,
      ),
      _CaptureOptionUi(
        config: optionConfigs[1],
        title: l10n.captureVoiceInput,
        subtitle: l10n.captureVoiceInputSubtitle,
      ),
      _CaptureOptionUi(
        config: optionConfigs[2],
        title: l10n.captureManualEntry,
        subtitle: l10n.captureManualEntrySubtitle,
      ),
    ];

    return AppPageScaffold(
      title: l10n.captureTitle,
      children: [
        const SizedBox(height: AppSpacing.sm),
        AppPageHeader(
          title: l10n.captureTitle,
          subtitle: l10n.captureSubtitle,
        ),
        const SizedBox(height: AppSpacing.sectionGap),
        _buildQuickAddSection(context),
        const SizedBox(height: AppSpacing.sectionGap),
        Row(
          children: [
            Expanded(
              child: _SquareOption(
                icon: Icons.camera_alt_outlined,
                iconColor: theme.colorScheme.error,
                bgColor: theme.colorScheme.errorContainer,
                title: l10n.capturePhoto,
                onTap: () {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('拍照功能即将上线')),
                  );
                },
              ),
            ),
            const SizedBox(width: AppSpacing.md),
            Expanded(
              child: _SquareOption(
                icon: Icons.image_outlined,
                iconColor: theme.colorScheme.primary,
                bgColor: theme.colorScheme.primaryContainer,
                title: l10n.captureGallery,
                onTap: () {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('相册功能即将上线')),
                  );
                },
              ),
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.md),
        ...options.map(
          (opt) => Padding(
            padding: const EdgeInsets.only(bottom: AppSpacing.md),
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
        const SizedBox(height: AppSpacing.md),
        _buildPrivacyBanner(context, saveSourceText),
        const SizedBox(height: AppSpacing.xl),
      ],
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
      backgroundColor: theme.colorScheme.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(AppRadius.sheet),
        ),
      ),
      builder: (ctx) {
        return Padding(
          padding: EdgeInsets.only(
            bottom: MediaQuery.of(ctx).viewInsets.bottom,
            left: AppSpacing.lg,
            right: AppSpacing.lg,
            top: AppSpacing.lg,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                title,
                style: AppTypography.sectionTitle.copyWith(
                  color: theme.colorScheme.onSurface,
                ),
              ),
              const SizedBox(height: AppSpacing.md),
              TextField(
                controller: controller,
                autofocus: true,
                maxLines: 6,
                minLines: 3,
                decoration: InputDecoration(hintText: hint),
              ),
              const SizedBox(height: AppSpacing.md),
              AppPrimaryButton(
                label: l10n.draftsConfirmAll,
                onPressed: () {
                  final text = controller.text.trim();
                  Navigator.of(ctx).pop();
                  if (text.isNotEmpty) {
                    _captureText(context, text);
                  }
                },
              ),
              const SizedBox(height: AppSpacing.lg),
            ],
          ),
        );
      },
    );
    controller.dispose();
  }

  Future<void> _captureText(BuildContext context, String text) async {
    final notifier = ref.read(captureDraftsProvider.notifier);
    final saveSourceText = ref.read(settingsProvider).saveSourceText;
    notifier.setProcessing(true);
    final drafts = _buildDraftsFromText(text, tag: _selectedTag);
    notifier.setDrafts(
      drafts,
      sourceText: saveSourceText ? text : null,
    );
    if (context.mounted) {
      await Navigator.of(context).push(
        MaterialPageRoute(builder: (_) => const ReviewDraftsPage()),
      );
    }
  }

  List<Task> _buildDraftsFromText(String text, {_QuickTag? tag}) {
    final userId =
        Supabase.instance.client.auth.currentUser?.id ?? 'local_user';
    final courseName = switch (tag) {
      _QuickTag.exam => '考试',
      _QuickTag.assignment => '作业',
      _QuickTag.meeting => '会议',
      null => '',
    };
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
        courseName: courseName,
        isImportant: false,
        status: TaskStatus.pending,
        sourceText: text,
      );
    }).toList();
  }

  Widget _buildPrivacyBanner(BuildContext context, bool saveSourceText) {
    final theme = Theme.of(context);
    final l10n = context.l10n;
    return AppCard(
      backgroundColor:
          theme.colorScheme.surfaceContainerHighest.withValues(alpha: 0.35),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(
            Icons.info_outline,
            size: 20,
            color: theme.colorScheme.onSurfaceVariant,
          ),
          const SizedBox(width: AppSpacing.sm + 4),
          Expanded(
            child: Text(
              saveSourceText
                  ? l10n.capturePrivacyNotice
                  : l10n.captureSourceTextDisabled,
              style: AppTypography.meta.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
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
    return AppCard(
      padding: const EdgeInsets.all(AppSpacing.cardPaddingLarge),
      child: Column(
        children: [
          Row(
            children: [
              Icon(
                Icons.bolt,
                color: theme.colorScheme.onSurfaceVariant,
                size: 18,
              ),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: TextField(
                  controller: _quickAddController,
                  decoration: InputDecoration(
                    hintText: l10n.captureQuickAddHint,
                    border: InputBorder.none,
                  ),
                ),
              ),
              const SizedBox(width: AppSpacing.sm),
              AppPrimaryButton(
                label: l10n.captureQuickAddSubmit,
                expand: false,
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
            ],
          ),
          const SizedBox(height: AppSpacing.md),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: quickTags.map((entry) {
                final isSelected = _selectedTag == entry.tag;
                return Padding(
                  padding: const EdgeInsets.only(right: AppSpacing.sm),
                  child: AppTagChip(
                    label: entry.label,
                    selected: isSelected,
                    onTap: () => setState(
                      () => _selectedTag = isSelected ? null : entry.tag,
                    ),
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
  const _CaptureOptionUi({
    required this.config,
    required this.title,
    required this.subtitle,
  });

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
    return AppTaskCard(
      onTap: onTap,
      title: title,
      subtitle: subtitle,
      leading: Container(
        padding: const EdgeInsets.all(AppSpacing.sm),
        decoration: BoxDecoration(
          color: bgColor,
          borderRadius: BorderRadius.circular(AppRadius.md),
        ),
        child: Icon(icon, color: iconColor),
      ),
      trailing: Icon(
        Icons.chevron_right,
        color: theme.colorScheme.onSurfaceVariant,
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
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppRadius.xl),
        child: Ink(
          padding: const EdgeInsets.symmetric(vertical: AppSpacing.lg),
          decoration: BoxDecoration(
            color: theme.colorScheme.surface,
            borderRadius: BorderRadius.circular(AppRadius.xl),
            border: Border.all(color: theme.colorScheme.outlineVariant),
          ),
          child: Column(
            children: [
              Container(
                padding: const EdgeInsets.all(AppSpacing.sm),
                decoration: BoxDecoration(color: bgColor, shape: BoxShape.circle),
                child: Icon(icon, color: iconColor),
              ),
              const SizedBox(height: AppSpacing.sm),
              Text(
                title,
                style: AppTypography.cardTitle.copyWith(
                  color: theme.colorScheme.onSurface,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
