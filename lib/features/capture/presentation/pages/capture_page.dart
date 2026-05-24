import 'dart:async';
import 'dart:convert';

import 'package:allflow/core/l10n/context_l10n.dart';
import 'package:allflow/data/remote/supabase_task_client.dart';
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
import 'package:allflow/services/ai/ai_parsing_service.dart';
import 'package:allflow/services/ai/ai_draft_parser.dart';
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
    final isProcessing =
        ref.watch(captureDraftsProvider.select((value) => value.isProcessing));
    final saveSourceText =
        ref.watch(settingsProvider.select((value) => value.saveSourceText));
    final options = buildCapturePageOptions(
      l10n: l10n,
      colorScheme: Theme.of(context).colorScheme,
      saveSourceText: saveSourceText,
    );

    return WillPopScope(
      onWillPop: () async => !isProcessing,
      child: Stack(
        children: [
          AppPageScaffold(
            title: l10n.captureTitle,
            children: [
              AppPageHeader(
                leading: IconButton(
                  icon: Icon(
                    Icons.arrow_back_ios_new,
                    size: 20,
                    color: Theme.of(context).colorScheme.onSurface,
                  ),
                  onPressed: isProcessing ? null : _handleBack,
                ),
                title: l10n.captureTitle,
                subtitle: l10n.captureSubtitle,
              ),
              AbsorbPointer(
                absorbing: isProcessing,
                child: CapturePageBody(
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
              ),
            ],
          ),
          if (isProcessing)
            Positioned.fill(
              child: _CaptureBlockingOverlay(isDark: isDark),
            ),
        ],
      ),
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
    if (ref.read(captureDraftsProvider).isProcessing) return;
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
    if (ref.read(captureDraftsProvider).isProcessing) return;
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
    if (ref.read(captureDraftsProvider).isProcessing) return;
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
    if (text.trim().isEmpty) return;
    if (ref.read(captureDraftsProvider).isProcessing) return;

    _acceptSpeechResults = false;
    await _stopListening();
    if (!mounted || _isDisposing) return;

    final notifier = ref.read(captureDraftsProvider.notifier);
    final saveSourceText = ref.read(settingsProvider).saveSourceText;
    notifier.setProcessing(true);
    try {
      List<Task> drafts;
      String? aiRawResponse;
      try {
        final aiService = AiParsingService(
          SupabaseRemoteClient(Supabase.instance.client),
        );
        final envelope = await aiService.parseDetailed(text);
        aiRawResponse = jsonEncode(envelope.rawResponse);
        drafts = _buildDraftsFromAiResult(
          envelope.result,
          originalText: text,
          tag: _selectedTag,
        );
        if (drafts.isEmpty) {
          drafts = _buildDraftsFromText(text, tag: _selectedTag);
          if (mounted && !_isDisposing) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text('AI 未识别到可靠任务，已转为手动草稿。')),
            );
          }
        }
      } catch (_) {
        drafts = _buildDraftsFromText(text, tag: _selectedTag);
        if (mounted && !_isDisposing) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('AI 解析失败，已转为手动草稿。')),
          );
        }
      }

      notifier.setDrafts(
        drafts,
        sourceText: saveSourceText ? text : null,
        aiRawResponse: aiRawResponse,
      );
      if (!mounted || _isDisposing) return;
      await Navigator.of(context).push(
        MaterialPageRoute(builder: (_) => const ReviewDraftsPage()),
      );
    } finally {
      final current = ref.read(captureDraftsProvider).isProcessing;
      if (current) {
        notifier.setProcessing(false);
      }
    }
  }

  List<Task> _buildDraftsFromAiResult(
    AiParseResult result, {
    required String originalText,
    CaptureQuickTag? tag,
  }) {
    final userId =
        Supabase.instance.client.auth.currentUser?.id ?? 'local_user';
    final fallbackCourseName = switch (tag) {
      CaptureQuickTag.exam => '考试',
      CaptureQuickTag.assignment => '作业',
      CaptureQuickTag.meeting => '会议',
      null => '',
    };
    final fallbackDueAt = _fallbackDueAt();

    return result.tasks
        .map((draft) {
          final title = draft.title.trim();
          if (title.isEmpty) return null;
          final resolvedDueAt = _resolveDueAt(
            draft: draft,
            originalText: originalText,
            fallbackDueAt: fallbackDueAt,
          );
          return Task(
            id: const Uuid().v4(),
            userId: userId,
            title: title,
            dueAt: resolvedDueAt,
            courseName: (draft.courseName ?? '').trim().isNotEmpty
                ? draft.courseName!.trim()
                : fallbackCourseName,
            isImportant: draft.isImportant,
            status: TaskStatus.pending,
            note: _mergeNote(draft.note, result.sourceSummary),
            sourceText: originalText,
          );
        })
        .whereType<Task>()
        .toList();
  }

  DateTime _fallbackDueAt() {
    final now = DateTime.now();
    return DateTime(now.year, now.month, now.day + 1, 18, 0);
  }

  DateTime _resolveDueAt({
    required TaskDraft draft,
    required String originalText,
    required DateTime fallbackDueAt,
  }) {
    final parsed = draft.dueAt;
    if (parsed == null) return fallbackDueAt;

    if (_isDateOnlyIso(draft.dueAtRaw)) {
      return DateTime(parsed.year, parsed.month, parsed.day, 23, 59);
    }

    if (parsed.hour == 0 && parsed.minute == 0) {
      final extracted = _extractTimeFromText(originalText);
      if (extracted != null) {
        return DateTime(
          parsed.year,
          parsed.month,
          parsed.day,
          extracted.hour,
          extracted.minute,
        );
      }
    }
    return parsed;
  }

  bool _isDateOnlyIso(String? input) {
    if (input == null) return false;
    return RegExp(r'^\d{4}-\d{2}-\d{2}$').hasMatch(input.trim());
  }

  TimeOfDay? _extractTimeFromText(String text) {
    final normalized = text.replaceAll('：', ':');

    final hhmm = RegExp(r'(\d{1,2})\s*:\s*(\d{2})').firstMatch(normalized);
    if (hhmm != null) {
      final h = int.tryParse(hhmm.group(1)!);
      final m = int.tryParse(hhmm.group(2)!);
      if (h != null && m != null) {
        return TimeOfDay(
          hour: _to24Hour(h, normalized),
          minute: m.clamp(0, 59).toInt(),
        );
      }
    }

    final halfMatch = RegExp(r'(\d{1,2})\s*点半').firstMatch(normalized);
    if (halfMatch != null) {
      final h = int.tryParse(halfMatch.group(1)!);
      if (h != null) {
        return TimeOfDay(hour: _to24Hour(h, normalized), minute: 30);
      }
    }

    final dotMinute = RegExp(r'(\d{1,2})\s*点\s*(\d{1,2})\s*分?').firstMatch(normalized);
    if (dotMinute != null) {
      final h = int.tryParse(dotMinute.group(1)!);
      final m = int.tryParse(dotMinute.group(2)!);
      if (h != null && m != null) {
        return TimeOfDay(
          hour: _to24Hour(h, normalized),
          minute: m.clamp(0, 59).toInt(),
        );
      }
    }

    final dotOnly = RegExp(r'(\d{1,2})\s*点').firstMatch(normalized);
    if (dotOnly != null) {
      final h = int.tryParse(dotOnly.group(1)!);
      if (h != null) {
        return TimeOfDay(hour: _to24Hour(h, normalized), minute: 0);
      }
    }
    return null;
  }

  int _to24Hour(int hour, String text) {
    var h = hour.clamp(0, 23).toInt();
    final hasPm = RegExp(r'下午|晚上|傍晚|晚间').hasMatch(text);
    final hasNoon = RegExp(r'中午').hasMatch(text);
    final hasAm = RegExp(r'上午|早上|清晨|凌晨').hasMatch(text);

    if (hasPm || hasNoon) {
      if (h < 12) h += 12;
    } else if (hasAm && h == 12) {
      h = 0;
    }
    return h;
  }

  String? _mergeNote(String? note, String sourceSummary) {
    final cleanNote = note?.trim() ?? '';
    final cleanSummary = sourceSummary.trim();
    if (cleanSummary.isEmpty) {
      return cleanNote.isEmpty ? null : cleanNote;
    }
    if (cleanNote.isEmpty) {
      return '来源摘要：$cleanSummary';
    }
    return '$cleanNote\n\n来源摘要：$cleanSummary';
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

class _CaptureBlockingOverlay extends StatelessWidget {
  const _CaptureBlockingOverlay({required this.isDark});

  final bool isDark;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final titleStyle = Theme.of(context).textTheme.titleMedium?.copyWith(
          fontWeight: FontWeight.w700,
          color: isDark ? colorScheme.onSurface : colorScheme.onSurface,
        );
    final subtitleStyle = Theme.of(context).textTheme.bodySmall?.copyWith(
          color: isDark
              ? colorScheme.onSurface.withValues(alpha: 0.72)
              : colorScheme.onSurface.withValues(alpha: 0.68),
        );
    return Stack(
      children: [
        ModalBarrier(
          dismissible: false,
          color: Colors.black.withValues(alpha: 0.36),
        ),
        Center(
          child: Container(
            width: 260,
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 18),
            decoration: BoxDecoration(
              color: isDark ? colorScheme.surfaceContainerHigh : Colors.white,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                SizedBox(
                  width: 24,
                  height: 24,
                  child: CircularProgressIndicator(strokeWidth: 2.6),
                ),
                SizedBox(height: 12),
                Text('正在解析任务', style: titleStyle, textAlign: TextAlign.center),
                SizedBox(height: 6),
                Text('通常只需要几秒钟，请稍候', style: subtitleStyle, textAlign: TextAlign.center),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
