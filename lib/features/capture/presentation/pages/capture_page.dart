import 'dart:async';
import 'dart:convert';

import 'package:allflow/core/l10n/context_l10n.dart';
import 'package:allflow/core/theme/app_spacing.dart';
import 'package:allflow/data/remote/supabase_task_client.dart';
import 'package:allflow/features/capture/presentation/providers/capture_drafts_provider.dart';
import 'package:allflow/features/capture/presentation/services/capture_submission_service.dart';
import 'package:allflow/features/capture/presentation/services/capture_time_rule_parser.dart';
import 'package:allflow/features/capture/presentation/widgets/capture_page_body.dart';
import 'package:allflow/features/capture/presentation/widgets/capture_highlight_text_controller.dart';
import 'package:allflow/features/settings/presentation/providers/settings_provider.dart';
import 'package:allflow/features/tasks/presentation/pages/edit_task_page.dart';
import 'package:allflow/features/tasks/presentation/pages/review_drafts_page.dart';
import 'package:allflow/features/tasks/presentation/providers/task_actions_provider.dart';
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
  const CapturePage({
    super.key,
    this.onBackToHome,
    this.isActive = true,
  });

  final VoidCallback? onBackToHome;
  final bool isActive;

  @override
  ConsumerState<CapturePage> createState() => _CapturePageState();
}

class _CapturePageState extends ConsumerState<CapturePage>
    with SingleTickerProviderStateMixin {
  final CaptureTimeRuleParser _timeRuleParser = const CaptureTimeRuleParser();
  final CaptureHighlightTextController _quickAddController =
      CaptureHighlightTextController();
  final CaptureSubmissionService _submissionService =
      const CaptureSubmissionService();
  late final AnimationController _highlightFadeController;
  late final Animation<double> _highlightFadeAnimation;
  CaptureSubmissionDecision _latestDecision = const CaptureSubmissionDecision(
    route: CaptureSubmissionRoute.aiReview,
    parseResult: CaptureParseResult(
      rawText: '',
      cleanedText: '',
      confidence: CaptureParseConfidence.none,
      matchedSpans: [],
      isSingleTaskCandidate: true,
      canDirectCreate: false,
    ),
    resolvedTitle: '',
  );
  bool _isDisposing = false;
  bool _isStartingVoiceCapture = false;
  bool _acceptSpeechResults = true;
  Future<void>? _stopListeningFuture;
  Timer? _highlightEntryTimer;
  final FocusNode _inputFocusNode = FocusNode();

  @override
  void initState() {
    super.initState();
    _highlightFadeController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 220),
    );
    _highlightFadeAnimation = CurvedAnimation(
      parent: _highlightFadeController,
      curve: Curves.easeOut,
    );
    _highlightFadeController.addListener(() {
      _quickAddController.setHighlightOpacity(_highlightFadeAnimation.value);
    });
    _quickAddController.setHighlightOpacity(1);
    _refreshSmartDecision(rebuild: false);
    WidgetsBinding.instance.addPostFrameCallback((_) => _ensureInputFocus());
  }

  @override
  void didUpdateWidget(covariant CapturePage oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!oldWidget.isActive && widget.isActive) {
      WidgetsBinding.instance.addPostFrameCallback((_) => _ensureInputFocus());
    } else if (oldWidget.isActive && !widget.isActive) {
      _inputFocusNode.unfocus();
    }
  }

  @override
  void dispose() {
    _isDisposing = true;
    _acceptSpeechResults = false;
    _highlightEntryTimer?.cancel();
    _inputFocusNode.dispose();
    _highlightFadeController.dispose();
    _quickAddController.dispose();
    super.dispose();
  }

  void _ensureInputFocus() {
    if (!mounted || _isDisposing || !widget.isActive) return;
    if (!_inputFocusNode.hasFocus) {
      _inputFocusNode.requestFocus();
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final l10n = context.l10n;
    final isProcessing =
        ref.watch(captureDraftsProvider.select((value) => value.isProcessing));
    final dueAt = _latestDecision.parseResult.dueAt;
    final hasRecognizedDueAt = dueAt != null;
    final recognitionHint = hasRecognizedDueAt
        ? '已识别时间：${_formatDueAtHint(dueAt)}'
        : '未识别到明确时间，将交给AI解析';

    return PopScope(
      canPop: !isProcessing,
      child: Stack(
        children: [
          AppPageScaffold(
            title: l10n.captureTitle,
            body: Padding(
              padding: const EdgeInsets.only(
                left: AppSpacing.pageHorizontal,
                right: AppSpacing.pageHorizontal,
                top: AppSpacing.pageTop,
                bottom: 100,
              ),
              child: Column(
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
                  const SizedBox(height: AppSpacing.sectionGap),
                  Expanded(
                    child: AbsorbPointer(
                      absorbing: isProcessing,
                      child: CapturePageBody(
                        isDark: isDark,
                        controller: _quickAddController,
                        inputFocusNode: _inputFocusNode,
                        quickAddSubmitText: '智能创建任务',
                        recognitionHint: recognitionHint,
                        hasRecognizedDueAt: hasRecognizedDueAt,
                        onInputChanged: (_) => _refreshSmartDecision(),
                        onQuickAddSubmit: () => unawaited(
                          _submitSmartCreate(
                            _quickAddController.text.trim(),
                            source: CaptureInputSource.typed,
                          ),
                        ),
                        onVoiceInputTap: () => unawaited(_startVoiceCapture()),
                        onPhotoTap: () => _showComingSoon('拍照功能即将上线'),
                        onGalleryTap: () => _showComingSoon('相册功能即将上线'),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          if (isProcessing)
            Positioned.fill(
              child: _CaptureBlockingOverlay(isDark: isDark),
            ),
        ],
      ),
    );
  }

  void _refreshSmartDecision({bool rebuild = true}) {
    if (_isDisposing) return;
    final text = _quickAddController.text.trim();
    final decision = _submissionService.evaluate(text);
    final changed = _quickAddController.updateMatchedSpans(
      decision.parseResult.matchedSpans,
    );
    if (changed && decision.parseResult.matchedSpans.isNotEmpty) {
      _highlightEntryTimer?.cancel();
      _quickAddController.setHighlightOpacity(0);
      _highlightEntryTimer = Timer(const Duration(milliseconds: 90), () {
        if (!mounted || _isDisposing) return;
        _highlightFadeController.forward(from: 0);
      });
    } else if (decision.parseResult.matchedSpans.isEmpty) {
      _highlightEntryTimer?.cancel();
      _quickAddController.setHighlightOpacity(1);
    }
    if (mounted && rebuild) {
      setState(() {
        _latestDecision = decision;
      });
      return;
    }
    _latestDecision = decision;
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
          final trimmed = text.trim();
          if (trimmed.isNotEmpty) {
            _acceptSpeechResults = false;
            _quickAddController.text = trimmed;
            _refreshSmartDecision();
            unawaited(
              _submitSmartCreate(trimmed, source: CaptureInputSource.voice),
            );
          }
        },
      );
    } finally {
      _isStartingVoiceCapture = false;
    }
  }

  Future<void> _submitSmartCreate(
    String text, {
    required CaptureInputSource source,
  }) async {
    if (text.trim().isEmpty) return;
    if (ref.read(captureDraftsProvider).isProcessing) return;
    final decision = _submissionService.evaluate(text);
    final changed = _quickAddController.updateMatchedSpans(
      decision.parseResult.matchedSpans,
    );
    if (changed && decision.parseResult.matchedSpans.isNotEmpty) {
      _highlightEntryTimer?.cancel();
      _quickAddController.setHighlightOpacity(0);
      _highlightEntryTimer = Timer(const Duration(milliseconds: 90), () {
        if (!mounted || _isDisposing) return;
        _highlightFadeController.forward(from: 0);
      });
    }
    if (mounted) {
      setState(() => _latestDecision = decision);
    } else {
      _latestDecision = decision;
    }

    if (decision.route == CaptureSubmissionRoute.directCreate &&
        decision.parseResult.dueAt != null) {
      try {
        await _createTaskWithRules(
          originalText: text,
          resolvedTitle: decision.resolvedTitle,
          dueAt: decision.parseResult.dueAt!,
          source: source,
        );
        return;
      } catch (_) {
        if (mounted && !_isDisposing) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('规则创建失败，已切换到 AI 解析流程。')),
          );
        }
      }
    }

    await _captureTextWithAi(text);
  }

  Future<void> _createTaskWithRules({
    required String originalText,
    required String resolvedTitle,
    required DateTime dueAt,
    required CaptureInputSource source,
  }) async {
    _acceptSpeechResults = false;
    await _stopListening();
    if (!mounted || _isDisposing) return;

    final notifier = ref.read(captureDraftsProvider.notifier);
    notifier.setProcessing(true);
    try {
      final userId =
          Supabase.instance.client.auth.currentUser?.id ?? 'local_user';
      final task = Task(
        id: const Uuid().v4(),
        userId: userId,
        title: resolvedTitle.trim().isEmpty
            ? originalText.trim()
            : resolvedTitle.trim(),
        dueAt: dueAt,
        status: TaskStatus.pending,
        sourceText: originalText,
      );
      final created =
          await ref.read(taskActionsProvider.notifier).createTask(task);
      if (!mounted || _isDisposing) return;
      _quickAddController.clear();
      _refreshSmartDecision();
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            source == CaptureInputSource.voice
                ? '语音任务已创建，已打开详情。'
                : '任务已创建，已打开详情。',
          ),
        ),
      );
      await Navigator.of(context).push(
        MaterialPageRoute(builder: (_) => EditTaskPage(task: created)),
      );
    } finally {
      final current = ref.read(captureDraftsProvider).isProcessing;
      if (current) {
        notifier.setProcessing(false);
      }
    }
  }

  Future<void> _captureTextWithAi(String text) async {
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
        );
        if (drafts.isEmpty) {
          drafts = _buildDraftsFromText(text);
          if (mounted && !_isDisposing) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text('AI 未识别到可靠任务，已转为手动草稿。')),
            );
          }
        }
      } catch (_) {
        drafts = _buildDraftsFromText(text);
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
  }) {
    final userId =
        Supabase.instance.client.auth.currentUser?.id ?? 'local_user';
    final fallbackDueAt = _fallbackDueAt();
    final dueHints = _buildDueHintsFromText(originalText);

    return result.tasks
        .asMap()
        .entries
        .map((entry) {
          final index = entry.key;
          final draft = entry.value;
          final title = draft.title.trim();
          if (title.isEmpty) return null;
          final hintedDueAt = _matchHintedDueAt(
            draft: draft,
            taskIndex: index,
            hints: dueHints,
          );
          final resolvedDueAt = _resolveDueAt(
            draft: draft,
            originalText: originalText,
            fallbackDueAt: fallbackDueAt,
            hintedDueAt: hintedDueAt,
          );
          return Task(
            id: const Uuid().v4(),
            userId: userId,
            title: title,
            dueAt: resolvedDueAt,
            courseName: (draft.courseName ?? '').trim().isNotEmpty
                ? draft.courseName!.trim()
                : '',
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
    DateTime? hintedDueAt,
  }) {
    final parsed = draft.dueAt;
    if (parsed == null) {
      final dueAtFromNote = _resolveDueAtFromNote(draft.note);
      return dueAtFromNote ?? hintedDueAt ?? fallbackDueAt;
    }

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

  DateTime? _resolveDueAtFromNote(String? note) {
    final content = note?.trim();
    if (content == null || content.isEmpty) return null;
    return _timeRuleParser.parse(content).dueAt;
  }

  List<_DueHint> _buildDueHintsFromText(String text) {
    final segments = _splitIntoHintSegments(text);
    if (segments.isEmpty) {
      return const [];
    }

    return segments
        .map((segment) {
          final parsed = _timeRuleParser.parse(segment);
          if (parsed.dueAt == null) return null;
          return _DueHint(segment: segment, dueAt: parsed.dueAt!);
        })
        .whereType<_DueHint>()
        .toList(growable: false);
  }

  List<String> _splitIntoHintSegments(String text) {
    final primarySegments = text
        .split(RegExp(r'\r?\n|然后|并且|接着|之后|随后|;|；|。|，|,'))
        .map((segment) => segment.trim())
        .where((segment) => segment.isNotEmpty)
        .toList(growable: false);
    if (primarySegments.isEmpty) {
      return const [];
    }

    final segments = <String>[];
    for (final segment in primarySegments) {
      segments.addAll(_splitByDateAnchors(segment));
    }
    return segments;
  }

  List<String> _splitByDateAnchors(String text) {
    final trimmed = text.trim();
    if (trimmed.isEmpty) return const [];

    final anchorPattern = RegExp(
      r'(今天|明天|后天|下周[一二三四五六日天]|\d{4}[-/.]\d{1,2}[-/.]\d{1,2}|\d{1,2}月\d{1,2}日?)',
    );
    final matches = anchorPattern.allMatches(trimmed).toList(growable: false);
    if (matches.length <= 1) {
      return [trimmed];
    }

    final parts = <String>[];
    for (var i = 0; i < matches.length; i++) {
      final start = matches[i].start;
      final end = i + 1 < matches.length ? matches[i + 1].start : trimmed.length;
      final part = trimmed.substring(start, end).trim();
      if (part.isNotEmpty) {
        parts.add(part);
      }
    }
    return parts.isEmpty ? [trimmed] : parts;
  }

  DateTime? _matchHintedDueAt({
    required TaskDraft draft,
    required int taskIndex,
    required List<_DueHint> hints,
  }) {
    if (hints.isEmpty) return null;

    final title = draft.title.trim();
    if (title.isNotEmpty) {
      for (final hint in hints) {
        if (hint.segment.contains(title)) {
          return hint.dueAt;
        }
      }
    }

    if (taskIndex >= 0 && taskIndex < hints.length) {
      return hints[taskIndex].dueAt;
    }
    return hints.last.dueAt;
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

    final dotMinute =
        RegExp(r'(\d{1,2})\s*点\s*(\d{1,2})\s*分?').firstMatch(normalized);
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

  String _formatDueAtHint(DateTime dueAt) {
    final month = dueAt.month.toString().padLeft(2, '0');
    final day = dueAt.day.toString().padLeft(2, '0');
    final hour = dueAt.hour.toString().padLeft(2, '0');
    final minute = dueAt.minute.toString().padLeft(2, '0');
    return '$month-$day $hour:$minute';
  }
}

class _DueHint {
  const _DueHint({
    required this.segment,
    required this.dueAt,
  });

  final String segment;
  final DateTime dueAt;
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
                Text('通常只需要几秒钟，请稍候',
                    style: subtitleStyle, textAlign: TextAlign.center),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
