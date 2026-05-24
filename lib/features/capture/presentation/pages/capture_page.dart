import 'dart:async';

import 'package:allflow/core/l10n/context_l10n.dart';
import 'package:allflow/core/theme/app_radius.dart';
import 'package:allflow/features/capture/presentation/providers/capture_drafts_provider.dart';
import 'package:allflow/features/capture/presentation/widgets/capture_composer_sheet.dart';
import 'package:allflow/features/capture/presentation/widgets/capture_page_body.dart';
import 'package:allflow/features/capture/presentation/widgets/capture_page_options.dart';
import 'package:allflow/features/capture/presentation/widgets/capture_quick_add_section.dart';
import 'package:allflow/features/settings/presentation/providers/settings_provider.dart';
import 'package:allflow/features/tasks/presentation/pages/edit_task_page.dart';
import 'package:allflow/features/tasks/presentation/pages/review_drafts_page.dart';
import 'package:allflow/models/task.dart';
import 'package:allflow/services/speech/speech_service.dart';
import 'package:allflow/shared/widgets/app_page_header.dart';
import 'package:allflow/shared/widgets/app_page_scaffold.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:uuid/uuid.dart';

class CapturePage extends ConsumerStatefulWidget {
  const CapturePage({super.key, this.onBackToHome});

  final VoidCallback? onBackToHome;

  @override
  ConsumerState<CapturePage> createState() => _CapturePageState();
}

class _CapturePageState extends ConsumerState<CapturePage> {
  final TextEditingController _quickAddController = TextEditingController();
  CaptureQuickTag? _selectedTag;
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
    final options = buildCapturePageOptions(
      l10n: l10n,
      colorScheme: Theme.of(context).colorScheme,
      saveSourceText: saveSourceText,
    );

    return AppPageScaffold(
      title: l10n.captureTitle,
      children: [
        AppPageHeader(
          leading: IconButton(
            icon: Icon(
              Icons.arrow_back_ios_new,
              size: 20,
              color: Theme.of(context).colorScheme.onSurface,
            ),
            onPressed: _handleBack,
          ),
          title: l10n.captureTitle,
          subtitle: l10n.captureSubtitle,
        ),
        CapturePageBody(
          isDark: isDark,
          controller: _quickAddController,
          selectedTag: _selectedTag,
          saveSourceText: saveSourceText,
          options: options,
          onTagChanged: (value) => setState(() => _selectedTag = value),
          onQuickAddSubmit: () =>
              unawaited(_captureText(_quickAddController.text.trim())),
          onPhotoTap: () => _showComingSoon('拍照功能即将上线'),
          onGalleryTap: () => _showComingSoon('相册功能即将上线'),
          onOptionTap: (type) => _handleOptionTap(context, type),
        ),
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

  void _handleOptionTap(BuildContext context, CapturePageOptionType type) {
    switch (type) {
      case CapturePageOptionType.pasteText:
        _openComposer(
          title: context.l10n.capturePasteText,
          hint: context.l10n.captureQuickAddHint,
        );
        break;
      case CapturePageOptionType.voiceInput:
        _startVoiceCapture();
        break;
      case CapturePageOptionType.manualEntry:
        Navigator.of(context).push(
          MaterialPageRoute(
            builder: (_) => const EditTaskPage(),
            settings: const RouteSettings(name: 'edit_task'),
          ),
        );
        break;
    }
  }

  void _showComingSoon(String message) {
    if (!mounted) {
      return;
    }
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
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
      backgroundColor: Theme.of(context).colorScheme.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(AppRadius.sm),
        ),
      ),
      builder: (ctx) => CaptureComposerSheet(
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
    await Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => const ReviewDraftsPage()),
    );
  }

  List<Task> _buildDraftsFromText(String text, {CaptureQuickTag? tag}) {
    final userId =
        Supabase.instance.client.auth.currentUser?.id ?? 'local_user';
    final courseName = switch (tag) {
      CaptureQuickTag.exam => '考试',
      CaptureQuickTag.assignment => '作业',
      CaptureQuickTag.meeting => '会议',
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
}
