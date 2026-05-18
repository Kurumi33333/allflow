import 'package:allflow/core/l10n/context_l10n.dart';
import 'package:allflow/core/theme/app_colors.dart';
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
import 'dart:async';

enum _CaptureOptionType { pasteText, voiceInput, manualEntry }

class CapturePage extends ConsumerStatefulWidget {
  const CapturePage({super.key, this.onBackToHome});

  final VoidCallback? onBackToHome;

  @override
  ConsumerState<CapturePage> createState() => _CapturePageState();
}

class _CapturePageState extends ConsumerState<CapturePage> {
  final TextEditingController _quickAddController = TextEditingController();
  _QuickTag? _selectedTag;
  bool _isDisposing = false;
  bool _isStartingVoiceCapture = false;
  bool _acceptSpeechResults = true;
  Future<void>? _stopListeningFuture;

  @override
  void dispose() {
    _isDisposing = true;
    _acceptSpeechResults = false;
    _quickAddController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final l10n = context.l10n;
    final saveSourceText =
        ref.watch(settingsProvider.select((value) => value.saveSourceText));
    final optionConfigs = [
      _CaptureOption(
        type: _CaptureOptionType.pasteText,
        icon: Icons.assignment_outlined,
        iconColor: isDark ? AppColors.darkPrimary : AppColors.primary,
        bgColor: isDark ? AppColors.darkPrimaryLight : AppColors.primaryLight,
      ),
      _CaptureOption(
        type: _CaptureOptionType.voiceInput,
        icon: Icons.mic_none_outlined,
        iconColor: isDark ? AppColors.darkSuccess : AppColors.success,
        bgColor: isDark ? AppColors.darkSuccessSoft : AppColors.successSoft,
      ),
      _CaptureOption(
        type: _CaptureOptionType.manualEntry,
        icon: Icons.edit_outlined,
        iconColor:
            isDark ? AppColors.darkTextPrimary : AppColors.textPrimary,
        bgColor: isDark ? AppColors.darkSurfaceMuted : AppColors.surfaceMuted,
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
        AppPageHeader(
          leading: IconButton(
            icon: Icon(
              Icons.arrow_back_ios_new,
              size: 20,
              color: isDark
                  ? AppColors.darkTextPrimary
                  : AppColors.textPrimary,
            ),
            onPressed: _handleBack,
          ),
          title: l10n.captureTitle,
          subtitle: l10n.captureSubtitle,
        ),
        const SizedBox(height: AppSpacing.md),
        _buildAiPoweredBadge(context),
        const SizedBox(height: AppSpacing.sectionGap),
        _buildQuickAddSection(context),
        const SizedBox(height: AppSpacing.sectionGap),
        Row(
          children: [
            Expanded(
              child: _SquareOption(
                icon: Icons.camera_alt_outlined,
                iconColor: isDark ? AppColors.darkError : AppColors.error,
                bgColor:
                    isDark ? AppColors.darkErrorSoft : AppColors.errorSoft,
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
                iconColor: isDark ? AppColors.darkPrimary : AppColors.primary,
                bgColor:
                    isDark ? AppColors.darkPrimaryLight : AppColors.primaryLight,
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
      ],
    );
  }

  Future<void> _stopListening() {
    final existing = _stopListeningFuture;
    if (existing != null) return existing;
    final future = SpeechService.instance.stopListening();
    _stopListeningFuture = future.whenComplete(() {
      if (identical(_stopListeningFuture, future)) {
        _stopListeningFuture = null;
      }
    });
    return _stopListeningFuture!;
  }

  Future<void> _handleBack() async {
    _acceptSpeechResults = false;
    await _stopListening();
    if (!mounted) return;
    final navigator = Navigator.of(context);
    if (navigator.canPop()) {
      navigator.maybePop();
      return;
    }
    widget.onBackToHome?.call();
  }

  Widget _buildAiPoweredBadge(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Row(
      children: [
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
          decoration: BoxDecoration(
            color: isDark ? AppColors.darkPrimaryLight : AppColors.primaryLight,
            borderRadius: BorderRadius.circular(AppRadius.sm),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.auto_awesome,
                  size: 14,
                  color:
                      isDark ? AppColors.darkPrimary : AppColors.primary),
              const SizedBox(width: 4),
              Text(
                'AI POWERED',
                style: AppTypography.captionBold.copyWith(
                  color:
                      isDark ? AppColors.darkPrimary : AppColors.primary,
                  letterSpacing: 0.8,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  void _handleOptionTap(BuildContext context, _CaptureOptionType type) {
    switch (type) {
      case _CaptureOptionType.pasteText:
        _openComposer(
          title: context.l10n.capturePasteText,
          hint: context.l10n.captureQuickAddHint,
        );
        break;
      case _CaptureOptionType.voiceInput:
        _startVoiceCapture();
        break;
      case _CaptureOptionType.manualEntry:
        Navigator.of(context).push(
          MaterialPageRoute(
            builder: (_) => const EditTaskPage(),
            settings: const RouteSettings(name: 'edit_task'),
          ),
        );
        break;
    }
  }

  Future<void> _startVoiceCapture() async {
    if (_isStartingVoiceCapture) return;
    _isStartingVoiceCapture = true;
    _acceptSpeechResults = false;
    try {
      await _stopListening();
      if (!mounted || _isDisposing) return;

      final service = SpeechService.instance;
      final ok = await service.initialize();
      if (!mounted || _isDisposing) return;
      if (!ok) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('无法初始化语音识别')),
        );
        return;
      }
      _acceptSpeechResults = true;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('正在聆听，请说话...')),
      );
      await service.startListening(
        onResult: (text) {
          if (!mounted || _isDisposing || !_acceptSpeechResults) return;
          if (text.trim().isNotEmpty) {
            _acceptSpeechResults = false;
            unawaited(_captureText(text));
          }
        },
      );
    } finally {
      _isStartingVoiceCapture = false;
    }
  }

  Future<void> _openComposer({
    required String title,
    required String hint,
  }) async {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final l10n = context.l10n;
    final text = await showModalBottomSheet<String>(
      context: context,
      isScrollControlled: true,
      backgroundColor:
          isDark ? AppColors.darkSurfaceRaised : AppColors.surfaceRaised,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(AppRadius.sheet),
        ),
      ),
      builder: (ctx) => _CaptureComposerSheet(
        title: title,
        hint: hint,
        isDark: isDark,
        confirmLabel: l10n.draftsConfirmAll,
      ),
    );
    if (!mounted || _isDisposing) return;
    if (text != null && text.trim().isNotEmpty) {
      await _captureText(text.trim());
    }
  }

  Future<void> _captureText(String text) async {
    _acceptSpeechResults = false;
    await _stopListening();
    if (!mounted || _isDisposing) return;

    final notifier = ref.read(captureDraftsProvider.notifier);
    final saveSourceText = ref.read(settingsProvider).saveSourceText;
    notifier.setProcessing(true);
    final drafts = _buildDraftsFromText(text, tag: _selectedTag);
    notifier.setDrafts(
      drafts,
      sourceText: saveSourceText ? text : null,
    );
    if (!mounted || _isDisposing) return;
    final navigator = Navigator.of(context);
    await navigator.push(
      MaterialPageRoute(builder: (_) => const ReviewDraftsPage()),
    );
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
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final l10n = context.l10n;
    return AppCard(
      backgroundColor:
          isDark ? AppColors.darkPrimaryLight : AppColors.primaryLight,
      borderColor: isDark
          ? AppColors.darkPrimary.withValues(alpha: 0.2)
          : AppColors.primary.withValues(alpha: 0.12),
      showShadow: false,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(
            Icons.shield_outlined,
            size: 20,
            color: isDark ? AppColors.darkPrimary : AppColors.primary,
          ),
          const SizedBox(width: AppSpacing.sm + 4),
          Expanded(
            child: Text(
              saveSourceText
                  ? l10n.capturePrivacyNotice
                  : l10n.captureSourceTextDisabled,
              style: AppTypography.meta.copyWith(
                color: isDark
                    ? AppColors.darkTextSecondary
                    : AppColors.textSecondary,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildQuickAddSection(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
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
                Icons.bolt_outlined,
                color: isDark
                    ? AppColors.darkTextTertiary
                    : AppColors.textTertiary,
                size: 20,
              ),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: TextField(
                  controller: _quickAddController,
                  decoration: InputDecoration(
                    hintText: l10n.captureQuickAddHint,
                    border: InputBorder.none,
                    enabledBorder: InputBorder.none,
                    focusedBorder: InputBorder.none,
                    filled: false,
                    contentPadding: EdgeInsets.zero,
                    isDense: true,
                  ),
                  style: AppTypography.bodyLarge.copyWith(
                    color: isDark
                        ? AppColors.darkTextPrimary
                        : AppColors.textPrimary,
                  ),
                ),
              ),
              const SizedBox(width: AppSpacing.sm),
              GestureDetector(
                onTap: () {
                  final text = _quickAddController.text.trim();
                  if (text.isEmpty) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text(l10n.captureEmptyQuickAdd)),
                    );
                    return;
                  }
                   unawaited(_captureText(text));
                 },
                child: Container(
                  padding: const EdgeInsets.symmetric(
                      horizontal: 14, vertical: 8),
                  decoration: BoxDecoration(
                    color: isDark
                        ? AppColors.darkPrimary
                        : AppColors.primary,
                    borderRadius:
                        BorderRadius.circular(AppRadius.pill),
                  ),
                  child: Text(
                    l10n.captureQuickAddSubmit,
                    style: AppTypography.captionBold.copyWith(
                      color: Colors.white,
                    ),
                  ),
                ),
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
                    variant: entry.tag == _QuickTag.exam
                        ? AppTagChipVariant.important
                        : entry.tag == _QuickTag.assignment
                            ? AppTagChipVariant.course
                            : AppTagChipVariant.neutral,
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

class _CaptureComposerSheet extends StatefulWidget {
  const _CaptureComposerSheet({
    required this.title,
    required this.hint,
    required this.isDark,
    required this.confirmLabel,
  });

  final String title;
  final String hint;
  final bool isDark;
  final String confirmLabel;

  @override
  State<_CaptureComposerSheet> createState() => _CaptureComposerSheetState();
}

class _CaptureComposerSheetState extends State<_CaptureComposerSheet> {
  late final TextEditingController _controller;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(
        bottom: MediaQuery.of(context).viewInsets.bottom,
        left: AppSpacing.lg,
        right: AppSpacing.lg,
        top: AppSpacing.lg,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 40,
            height: 4,
            decoration: BoxDecoration(
              color: widget.isDark ? AppColors.darkBorder : AppColors.border,
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          Text(
            widget.title,
            style: AppTypography.sectionTitle.copyWith(
              color: widget.isDark
                  ? AppColors.darkTextPrimary
                  : AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          TextField(
            controller: _controller,
            autofocus: true,
            maxLines: 6,
            minLines: 3,
            decoration: InputDecoration(hintText: widget.hint),
          ),
          const SizedBox(height: AppSpacing.md),
          AppPrimaryButton(
            label: widget.confirmLabel,
            onPressed: () {
              Navigator.of(context).maybePop(_controller.text.trim());
            },
          ),
          const SizedBox(height: AppSpacing.lg),
        ],
      ),
    );
  }
}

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
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return AppTaskCard(
      onTap: onTap,
      title: title,
      subtitle: subtitle,
      leading: Container(
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          color: bgColor,
          borderRadius: BorderRadius.circular(AppRadius.sm),
        ),
        child: Icon(icon, color: iconColor, size: 20),
      ),
      trailing: Icon(
        Icons.chevron_right,
        color: isDark ? AppColors.darkTextTertiary : AppColors.textTertiary,
        size: 20,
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
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppRadius.xl),
        child: Ink(
          padding: const EdgeInsets.symmetric(vertical: AppSpacing.lg),
          decoration: BoxDecoration(
            color: isDark ? AppColors.darkSurfaceRaised : Colors.white,
            borderRadius: BorderRadius.circular(AppRadius.xl),
            border: Border.all(
              color: isDark ? AppColors.darkBorder : AppColors.border,
            ),
            boxShadow: isDark
                ? null
                : [
                    BoxShadow(
                      color: const Color(0xFF1F1F26).withValues(alpha: 0.06),
                      blurRadius: 20,
                      offset: const Offset(0, 6),
                    ),
                  ],
          ),
          child: Column(
            children: [
              Container(
                padding: const EdgeInsets.all(AppSpacing.md3),
                decoration: BoxDecoration(
                    color: bgColor, shape: BoxShape.circle),
                child: Icon(icon, color: iconColor, size: 22),
              ),
              const SizedBox(height: AppSpacing.sm),
              Text(
                title,
                style: AppTypography.cardTitle.copyWith(
                  color: isDark
                      ? AppColors.darkTextPrimary
                      : AppColors.textPrimary,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
