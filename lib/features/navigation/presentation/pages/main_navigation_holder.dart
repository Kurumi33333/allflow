import 'package:flutter/foundation.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter/services.dart';
import 'dart:async';
import 'dart:io';

import 'package:allflow/core/theme/app_colors.dart';
import 'package:allflow/core/theme/app_motion.dart';
import 'package:allflow/core/auth/current_user.dart';
import 'package:allflow/core/l10n/context_l10n.dart';
import 'package:allflow/core/logging/app_log.dart';
import 'package:allflow/core/providers/shared_preferences_provider.dart';
import 'package:allflow/features/capture/presentation/providers/capture_drafts_provider.dart';
import 'package:allflow/features/capture/presentation/providers/shared_capture_queue_provider.dart';
import 'package:allflow/features/capture/presentation/services/capture_draft_builder.dart';
import 'package:allflow/features/capture/presentation/services/capture_due_at_picker.dart';
import 'package:allflow/features/capture/presentation/services/capture_input_sanitizer.dart';
import 'package:allflow/features/capture/presentation/services/capture_image_recognition_service.dart';
import 'package:allflow/features/capture/presentation/services/capture_speech_controller.dart';
import 'package:allflow/features/capture/presentation/services/clipboard_capture_service.dart';
import 'package:allflow/features/capture/presentation/services/capture_submission_service.dart';
import 'package:allflow/features/capture/presentation/widgets/capture_panel.dart';
import 'package:allflow/features/capture/presentation/widgets/capture_panel_action.dart';
import 'package:allflow/features/capture/presentation/widgets/capture_highlight_text_controller.dart';
import 'package:allflow/features/capture/presentation/widgets/capture_quick_add_section.dart';
import 'package:allflow/features/capture/presentation/widgets/capture_tokens.dart';
import 'package:allflow/features/home/presentation/pages/inbox_page.dart';
import 'package:allflow/features/navigation/presentation/widgets/main_navigation_shell.dart';
import 'package:allflow/features/profile/presentation/pages/profile_page.dart';
import 'package:allflow/features/settings/presentation/providers/settings_provider.dart';
import 'package:allflow/features/spaces/presentation/pages/spaces_page.dart';
import 'package:allflow/features/tasks/presentation/providers/task_actions_provider.dart';
import 'package:allflow/shared/widgets/app_feedback_snack_bar.dart';
import 'package:flutter/material.dart';
import 'package:allflow/features/calendar/presentation/pages/calendar_page.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:quick_actions/quick_actions.dart';
import 'package:allflow/models/task.dart';
import 'package:uuid/uuid.dart';

class MainNavigationHolder extends ConsumerStatefulWidget {
  const MainNavigationHolder({super.key});

  @override
  ConsumerState<MainNavigationHolder> createState() =>
      _MainNavigationHolderState();
}

class _MainNavigationHolderState extends ConsumerState<MainNavigationHolder>
    with WidgetsBindingObserver {
  static const _inboxIndex = 0;
  static const _calendarIndex = 1;
  static const _spacesIndex = 2;
  static const _profileIndex = 3;
  static const _captureQuickAddHintSeenKey =
      'inbox_capture_quick_add_first_use_hint_seen';
  static const _shortcutPasteTask = 'paste_task';
  static const _shortcutNewTask = 'new_task';
  static const _shortcutScanTask = 'scan_task';

  int _selectedIndex = _inboxIndex;
  final Set<int> _visitedIndexes = {_inboxIndex};
  final CaptureHighlightTextController _quickCaptureController =
      CaptureHighlightTextController();
  late final CaptureSpeechController _quickCaptureSpeechController;
  final CaptureSubmissionService _quickCaptureSubmission =
      const CaptureSubmissionService();
  final QuickActions _quickActions = const QuickActions();
  late final ClipboardCaptureService _clipboardCapture =
      ClipboardCaptureService(ref.read(sharedPreferencesProvider));
  late CaptureSubmissionDecision _quickCaptureDecision;
  DateTime? _quickCaptureDueAtOverride;
  String? _quickCaptureDueAtSourceText;
  bool _capturePanelCreated = false;
  bool _capturePanelVisible = false;
  String? _captureInitialText;
  CapturePanelAction? _captureInitialAction;
  DateTime? _captureInitialDueAt;
  DateTime? _calendarFocusDate;
  var _calendarFocusRequest = 0;

  // Page widgets are cached so a setState here (tab switch, quick-capture
  // typing, panel toggles) does not hand the tab pages new widget instances
  // and rebuild their whole subtrees. Recreate only when their inputs change.
  late final Widget _inboxPage = InboxPage(
    onOpenCalendarDate: _openCalendarForDate,
    onSelectionModeChanged: _handleInboxSelectionModeChanged,
  );
  Widget? _calendarPage;
  int? _calendarPageRequest;

  Widget get _cachedCalendarPage {
    if (_calendarPage == null ||
        _calendarPageRequest != _calendarFocusRequest) {
      _calendarPageRequest = _calendarFocusRequest;
      _calendarPage = CalendarPage(
        focusDate: _calendarFocusDate,
        focusDateRequest: _calendarFocusRequest,
        onCreateTaskAt: _openCaptureAt,
      );
    }
    return _calendarPage!;
  }

  CaptureVoiceState _quickCaptureVoiceState = CaptureVoiceState.idle;
  var _isDisposing = false;
  bool _sharedCaptureOpenScheduled = false;
  bool _isOpeningSharedCapture = false;
  bool _quickCaptureExpanded = false;
  bool _captureQuickAddHintSeen = false;
  bool _inboxSelectionMode = false;
  Timer? _tabWarmUpTimer;
  var _quickCaptureExpandRequest = 0;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _captureQuickAddHintSeen = ref
            .read(sharedPreferencesProvider)
            .getBool(_captureQuickAddHintSeenKey) ??
        false;
    _quickCaptureDecision = _quickCaptureSubmission.evaluate('');
    _quickCaptureSpeechController = CaptureSpeechController(
      isActive: () =>
          _selectedIndex != _spacesIndex && _selectedIndex != _profileIndex,
      isDisposing: () => _isDisposing,
      isProcessing: () => ref.read(captureDraftsProvider).isProcessing,
      onStateChanged: _setQuickCaptureVoiceState,
      onText: _applyQuickCaptureSpeechText,
      onError: _showQuickCaptureSpeechError,
    );
    _tabWarmUpTimer = Timer(AppMotion.tabWarmUpDelay, _warmUpNextTab);
    if (!kIsWeb) {
      AppLog.fireAndReport(
        _quickActions.initialize(_handleShortcut),
        module: 'navigation',
        operation: 'init launcher shortcuts',
      );
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        _registerShortcuts();
        _offerClipboardText();
      });
    }
  }

  /// Launcher long-press menu on the app icon.
  void _registerShortcuts() {
    final l10n = context.l10n;
    AppLog.fireAndReport(
      _quickActions.setShortcutItems([
        ShortcutItem(
          type: _shortcutPasteTask,
          localizedTitle: l10n.shortcutPasteTask,
          icon: 'ic_shortcut_paste_task',
        ),
        ShortcutItem(
          type: _shortcutNewTask,
          localizedTitle: l10n.shortcutNewTask,
          icon: 'ic_shortcut_new_task',
        ),
        ShortcutItem(
          type: _shortcutScanTask,
          localizedTitle: l10n.shortcutScanTask,
          icon: 'ic_shortcut_scan_task',
        ),
      ]),
      module: 'navigation',
      operation: 'register launcher shortcuts',
    );
  }

  void _handleShortcut(String type) {
    if (!mounted) return;
    switch (type) {
      case _shortcutPasteTask:
        AppLog.fireAndReport(
          _pasteClipboardAsTask(),
          module: 'capture',
          operation: 'paste clipboard shortcut',
        );
      case _shortcutNewTask:
        setState(() {
          _selectedIndex = _inboxIndex;
          _visitedIndexes.add(_inboxIndex);
          _quickCaptureExpandRequest++;
        });
      case _shortcutScanTask:
        _openCaptureWithAction('', CapturePanelAction.camera);
    }
  }

  Future<void> _pasteClipboardAsTask() async {
    final text = await _clipboardCapture.readText();
    if (!mounted) return;
    ScaffoldMessenger.of(context).hideCurrentSnackBar();
    if (text == null) {
      showAppFeedbackSnackBar(context, context.l10n.captureClipboardEmpty);
      return;
    }
    _enqueueClipboardText(text);
  }

  /// Offers text copied in another app since the last check.
  void _offerClipboardText() {
    AppLog.fireAndReport(
      () async {
        final text = await _clipboardCapture.takeNewText();
        if (text == null || !mounted) return;
        final l10n = context.l10n;
        showAppFeedbackSnackBar(
          context,
          l10n.captureClipboardDetected,
          action: SnackBarAction(
            label: l10n.captureClipboardAdd,
            onPressed: () => _enqueueClipboardText(text),
          ),
        );
      }(),
      module: 'capture',
      operation: 'offer clipboard text',
    );
  }

  void _enqueueClipboardText(String text) {
    ref.read(sharedCaptureQueueProvider.notifier).enqueue(
          SharedCapturePayload(
            id: const Uuid().v4(),
            text: text,
            imagePaths: const [],
          ),
        );
  }

  /// Builds unvisited tabs offstage while the app is idle, one at a time, so
  /// the first tap on a tab does not pay for its first build (the calendar's
  /// first frame was ~65ms in a profile build). Idle-priority tasks only run
  /// when no frame is pending, so this never competes with a scroll or an
  /// animation.
  void _warmUpNextTab() {
    if (!mounted || _isDisposing) return;
    int? next;
    for (final index in const [_calendarIndex, _spacesIndex, _profileIndex]) {
      if (!_visitedIndexes.contains(index)) {
        next = index;
        break;
      }
    }
    if (next == null) return;
    final tab = next;
    SchedulerBinding.instance.scheduleTask<void>(() {
      if (!mounted || _isDisposing) return;
      if (!_visitedIndexes.contains(tab)) {
        setState(() => _visitedIndexes.add(tab));
      }
      _tabWarmUpTimer = Timer(AppMotion.tabWarmUpGap, _warmUpNextTab);
    }, Priority.idle);
  }

  @override
  void dispose() {
    _isDisposing = true;
    _tabWarmUpTimer?.cancel();
    WidgetsBinding.instance.removeObserver(this);
    _quickCaptureSpeechController.dispose();
    _quickCaptureController.dispose();
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    _quickCaptureSpeechController.handleAppLifecycleState(state);
    if (state == AppLifecycleState.resumed) _offerClipboardText();
  }

  void _goToTab(int index) {
    if (index == _selectedIndex) return;
    HapticFeedback.selectionClick();
    if (index == _spacesIndex || index == _profileIndex) {
      _quickCaptureSpeechController
          .requestStop('stop inline voice capture when leaving capture tabs');
    }
    setState(() {
      _visitedIndexes.add(index);
      _selectedIndex = index;
      if (index == _spacesIndex || index == _profileIndex) {
        _quickCaptureExpanded = false;
      }
    });
  }

  void _goHome() {
    if (_selectedIndex != _inboxIndex) {
      setState(() => _selectedIndex = _inboxIndex);
    }
  }

  void _openCapture({
    DateTime? initialDueAt,
    String? initialText,
    CapturePanelAction? initialAction,
  }) {
    if (_capturePanelVisible) return;
    if (_quickCaptureSpeechController.isActive) {
      _quickCaptureSpeechController.requestStop(
          'stop inline voice capture before opening capture panel');
    }
    setState(() {
      _capturePanelCreated = true;
      _capturePanelVisible = true;
      _captureInitialDueAt = initialDueAt ?? _captureInitialDueAt;
      _captureInitialText = initialText;
      _captureInitialAction = initialAction;
    });
  }

  void _scheduleSharedCaptureOpen() {
    if (!_canOpenSharedCapture ||
        _sharedCaptureOpenScheduled ||
        _isOpeningSharedCapture) {
      return;
    }
    _sharedCaptureOpenScheduled = true;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _sharedCaptureOpenScheduled = false;
      AppLog.fireAndReport(
        _openNextSharedCapture(),
        module: 'capture',
        operation: 'open shared capture',
      );
    });
  }

  bool get _canOpenSharedCapture =>
      mounted &&
      !_capturePanelVisible &&
      !_quickCaptureExpanded &&
      _quickCaptureController.text.trim().isEmpty;

  Future<void> _openNextSharedCapture() async {
    if (!_canOpenSharedCapture || _isOpeningSharedCapture) return;
    _isOpeningSharedCapture = true;
    try {
      final queue = ref.read(sharedCaptureQueueProvider);
      if (queue.isEmpty) return;
      final payload = queue.first;
      final imageText = await _recognizeSharedImages(payload.imagePaths);
      if (!_canOpenSharedCapture) return;

      ref.read(sharedCaptureQueueProvider.notifier).takeNext();
      final sharedText = [
        if (payload.text?.trim().isNotEmpty ?? false) payload.text!.trim(),
        if (imageText.isNotEmpty) imageText,
      ].join('\n\n');
      if (sharedText.isNotEmpty) {
        _applyQuickCaptureSpeechText(sharedText, finalResult: true);
      } else if (payload.imagePaths.isNotEmpty && mounted) {
        showAppFeedbackSnackBar(context, context.l10n.captureOcrFailed);
      }

      setState(() {
        _selectedIndex = _inboxIndex;
        _visitedIndexes.add(_inboxIndex);
        _quickCaptureExpandRequest++;
      });
      await _removeSharedImageCopies(payload.imagePaths);
    } finally {
      _isOpeningSharedCapture = false;
    }
  }

  Future<String> _recognizeSharedImages(List<String> imagePaths) async {
    if (imagePaths.isEmpty) return '';
    const recognizer = MlKitCaptureImageRecognitionService();
    final recognizedTexts = <String>[];
    for (final path in imagePaths) {
      try {
        final text = await recognizer.recognizeText(path);
        if (text.trim().isNotEmpty) recognizedTexts.add(text.trim());
      } catch (_) {
        // Continue so one unreadable image does not discard the others.
      }
    }
    return recognizedTexts.join('\n\n');
  }

  Future<void> _removeSharedImageCopies(List<String> imagePaths) async {
    for (final path in imagePaths) {
      try {
        final file = File(path);
        if (await file.exists()) await file.delete();
      } catch (_) {
        // Temporary share copies may already have been removed by the OS.
      }
    }
  }

  void _handleQuickCaptureExpandedChanged(bool expanded) {
    if (_quickCaptureExpanded == expanded) return;
    setState(() => _quickCaptureExpanded = expanded);
    if (!expanded) _scheduleSharedCaptureOpen();
  }

  void _handleInboxSelectionModeChanged(bool active) {
    if (_inboxSelectionMode == active) return;
    setState(() => _inboxSelectionMode = active);
  }

  void _markCaptureQuickAddHintSeen() {
    if (_captureQuickAddHintSeen) return;
    setState(() => _captureQuickAddHintSeen = true);
    AppLog.fireAndReport(
      ref
          .read(sharedPreferencesProvider)
          .setBool(_captureQuickAddHintSeenKey, true),
      module: 'navigation',
      operation: 'persist quick add hint seen',
    );
  }

  void _openCaptureWithAction(String text, CapturePanelAction action) {
    _openCapture(
      initialText: text.isEmpty ? null : text,
      initialAction: action,
    );
  }

  void _refreshQuickCaptureDecision(String _) {
    final text = _quickCaptureController.text.trim();
    if (_quickCaptureDueAtSourceText != null &&
        _quickCaptureDueAtSourceText != text) {
      _quickCaptureDueAtOverride = null;
      _quickCaptureDueAtSourceText = null;
    }
    final decision = _quickCaptureSubmission.evaluate(text);
    _quickCaptureController.updateMatchedSpans(
      decision.parseResult.matchedSpans,
    );
    if (!mounted) return;
    setState(() => _quickCaptureDecision = decision);
    if (text.isEmpty) _scheduleSharedCaptureOpen();
  }

  bool _applyQuickCaptureSpeechText(
    String text, {
    required bool finalResult,
  }) {
    if (!mounted || _isDisposing) return false;
    final bounded = boundCaptureInput(
      text,
      maxLength: CaptureTokens.quickAddMaxInputLength,
      onTooLong: finalResult
          ? () => showAppFeedbackSnackBar(
                context,
                context.l10n.captureInputTooLong(
                  CaptureTokens.quickAddMaxInputLength,
                ),
              )
          : null,
    );
    if (bounded.isEmpty) return false;
    _quickCaptureController.text = bounded;
    _quickCaptureController.selection =
        TextSelection.collapsed(offset: bounded.length);
    _refreshQuickCaptureDecision(bounded);
    return true;
  }

  void _setQuickCaptureVoiceState(CaptureVoiceState state) {
    if (!mounted || _isDisposing || _quickCaptureVoiceState == state) return;
    setState(() => _quickCaptureVoiceState = state);
  }

  void _showQuickCaptureSpeechError(String errorMessage) {
    if (!mounted || _isDisposing) return;
    final noSpeechError = errorMessage == 'error_speech_timeout' ||
        errorMessage == 'error_no_match';
    showAppFeedbackSnackBar(
      context,
      noSpeechError
          ? context.l10n.captureVoiceNoSpeech
          : errorMessage == 'initialization_failed'
              ? context.l10n.captureVoiceInitFailed
              : context.l10n.captureVoiceRecognitionFailed,
    );
  }

  void _toggleQuickCaptureVoice() {
    if (_capturePanelVisible) return;
    AppLog.fireAndReport(
      _quickCaptureSpeechController.toggle(),
      module: 'capture',
      operation: 'toggle inline voice capture failed',
    );
  }

  DateTime? get _quickCaptureDueAt {
    final text = _quickCaptureController.text.trim();
    if (_quickCaptureDueAtSourceText == text) {
      return _quickCaptureDueAtOverride;
    }
    return _quickCaptureDecision.parseResult.dueAt;
  }

  Widget? _buildQuickCaptureFooter() {
    final dueAt = _quickCaptureDueAt;
    if (dueAt == null) return null;
    return Align(
      alignment: Alignment.centerLeft,
      child: CaptureRecognizedDueAtChip(
        label: _formatDueAtHint(dueAt),
        backgroundColor: AppColors.of(context).surfaceRaised,
        onPressed: _pickQuickCaptureDueAt,
      ),
    );
  }

  String _formatDueAtHint(DateTime dueAt) {
    return formatCaptureDueAtHint(dueAt);
  }

  Future<void> _pickQuickCaptureDueAt() async {
    final sourceText = _quickCaptureController.text.trim();
    final currentDueAt = _quickCaptureDueAt;
    if (sourceText.isEmpty || currentDueAt == null) return;

    FocusScope.of(context).unfocus();
    final pickedDueAt = await pickCaptureDueAt(
      context: context,
      currentDueAt: currentDueAt,
    );
    if (pickedDueAt == null || !mounted) return;

    setState(() {
      _quickCaptureDueAtOverride = pickedDueAt;
      _quickCaptureDueAtSourceText = sourceText;
    });
  }

  Future<bool> _createQuickCapture(String rawText) async {
    final text = sanitizeCaptureInput(rawText);
    if (text.isEmpty) return false;
    if (_quickCaptureSubmission.prefersAiReview(text)) {
      _openCaptureWithAction(text, CapturePanelAction.submitText);
      return true;
    }

    try {
      final settings = ref.read(settingsProvider);
      final decision = _quickCaptureSubmission.evaluate(text);
      final dueAt = _quickCaptureDueAtSourceText == text
          ? _quickCaptureDueAtOverride
          : decision.parseResult.dueAt;
      final parsedTitle = decision.resolvedTitle.trim();
      final tasks =
          dueAt != null && decision.parseResult.cleanedText.trim().isNotEmpty
              ? [
                  Task(
                    id: const Uuid().v4(),
                    userId: currentUserIdOrLocal(),
                    title: parsedTitle,
                    dueAt: dueAt,
                    status: TaskStatus.pending,
                    sourceText: settings.saveSourceText ? text : null,
                  ),
                ]
              : const CaptureDraftBuilder().buildFromText(
                  text: text,
                  userId: currentUserIdOrLocal(),
                  saveSourceText: settings.saveSourceText,
                  dueAtOverride: dueAt,
                );
      for (final task in tasks) {
        await ref.read(taskActionsProvider.notifier).createTask(task);
      }
      final createdCount = tasks.length;
      if (createdCount == 0) return false;
      if (mounted) {
        showAppFeedbackSnackBar(
          context,
          context.l10n.captureQuickAddTasksCreated(createdCount),
        );
      }
      return true;
    } catch (error, stackTrace) {
      AppLog.error(
        'capture',
        'quick capture create failed',
        error,
        stackTrace,
      );
      if (mounted) {
        showAppFeedbackSnackBar(context, context.l10n.authUnknownError);
      }
      return false;
    }
  }

  void _openCaptureAt(DateTime dueAt) {
    _openCapture(initialDueAt: dueAt);
  }

  void _openCalendarForDate(DateTime date) {
    setState(() {
      _calendarFocusDate = date;
      _calendarFocusRequest++;
      _visitedIndexes.add(_calendarIndex);
      _selectedIndex = _calendarIndex;
    });
  }

  void _closeCapture() {
    if (!_capturePanelVisible) return;
    setState(() {
      _capturePanelVisible = false;
      _captureInitialText = null;
      _captureInitialAction = null;
    });
    _scheduleSharedCaptureOpen();
  }

  void _closeCaptureForDestination() {
    if (!_capturePanelVisible && _captureInitialDueAt == null) return;
    setState(() {
      _capturePanelVisible = false;
      _captureInitialText = null;
      _captureInitialDueAt = null;
      _captureInitialAction = null;
    });
  }

  @override
  Widget build(BuildContext context) {
    ref.listen<List<SharedCapturePayload>>(
      sharedCaptureQueueProvider,
      (previous, next) {
        if (next.isNotEmpty && _canOpenSharedCapture) {
          _scheduleSharedCaptureOpen();
        }
      },
    );
    if (!_capturePanelVisible &&
        !_quickCaptureExpanded &&
        _quickCaptureController.text.trim().isEmpty &&
        ref.read(sharedCaptureQueueProvider).isNotEmpty) {
      _scheduleSharedCaptureOpen();
    }
    final captureProcessing = ref.watch(
      captureDraftsProvider.select((value) => value.isProcessing),
    );
    return MainNavigationShell(
      selectedIndex: _selectedIndex,
      pages: [
        _inboxPage,
        if (_visitedIndexes.contains(_calendarIndex))
          _cachedCalendarPage
        else
          const SizedBox.shrink(),
        if (_visitedIndexes.contains(_spacesIndex))
          const SpacesPage()
        else
          const SizedBox.shrink(),
        if (_visitedIndexes.contains(_profileIndex))
          const ProfilePage()
        else
          const SizedBox.shrink(),
      ],
      onTabSelected: _goToTab,
      onCaptureTap: _openCapture,
      onBackToHome: _goHome,
      hideCaptureFab: _selectedIndex == _inboxIndex && _inboxSelectionMode,
      hideBottomNav: _selectedIndex == _inboxIndex && _inboxSelectionMode,
      showCaptureFirstUseHint: !_captureQuickAddHintSeen,
      onCaptureFirstUseHintSeen: _markCaptureQuickAddHintSeen,
      onQuickCapture: _createQuickCapture,
      voiceState: _quickCaptureVoiceState,
      onVoiceToggle: _toggleQuickCaptureVoice,
      onPhotoCapture: (text) =>
          _openCaptureWithAction(text, CapturePanelAction.camera),
      onGalleryCapture: (text) =>
          _openCaptureWithAction(text, CapturePanelAction.gallery),
      quickCaptureController: _quickCaptureController,
      onQuickCaptureInputChanged: _refreshQuickCaptureDecision,
      captureExpandRequest: _quickCaptureExpandRequest,
      onCaptureExpandedChanged: _handleQuickCaptureExpandedChanged,
      quickCaptureFooter: _buildQuickCaptureFooter(),
      capturePanelVisible: _capturePanelVisible,
      capturePanelDismissEnabled: !captureProcessing,
      onCaptureDismiss: _closeCapture,
      capturePanel: _capturePanelCreated
          ? CapturePanel(
              key: const Key('main-navigation-capture-panel'),
              isActive: _capturePanelVisible,
              initialText: _captureInitialText,
              initialAction: _captureInitialAction,
              initialDueAt: _captureInitialDueAt,
              onDestinationOpening: _closeCaptureForDestination,
            )
          : null,
    );
  }
}
