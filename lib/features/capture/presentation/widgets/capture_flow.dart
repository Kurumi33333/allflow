import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:allflow/core/auth/current_user.dart';
import 'package:allflow/core/l10n/context_l10n.dart';
import 'package:allflow/core/logging/app_log.dart';
import 'package:allflow/core/providers/database_provider.dart';
import 'package:allflow/core/theme/app_icons.dart';
import 'package:allflow/core/theme/app_bottom_panel_tokens.dart';
import 'package:allflow/core/theme/app_spacing.dart';
import 'package:allflow/data/remote/supabase_task_client.dart';
import 'package:allflow/features/capture/presentation/providers/capture_drafts_provider.dart';
import 'package:allflow/features/capture/presentation/services/capture_draft_builder.dart';
import 'package:allflow/features/capture/presentation/services/capture_due_at_picker.dart';
import 'package:allflow/features/capture/presentation/services/capture_image_recognition_service.dart';
import 'package:allflow/features/capture/presentation/services/ocr_text_cache_repository.dart';
import 'package:allflow/features/capture/presentation/services/capture_input_sanitizer.dart';
import 'package:allflow/features/capture/presentation/services/capture_submission_service.dart';
import 'package:allflow/features/capture/presentation/services/capture_time_rule_parser.dart';
import 'package:allflow/features/capture/presentation/services/capture_speech_controller.dart';
import 'package:allflow/features/capture/presentation/widgets/capture_blocking_overlay.dart';
import 'package:allflow/features/capture/presentation/widgets/capture_page_body.dart';
import 'package:allflow/features/capture/presentation/widgets/capture_highlight_text_controller.dart';
import 'package:allflow/features/capture/presentation/widgets/capture_panel_action.dart';
import 'package:allflow/features/capture/presentation/widgets/capture_quick_add_section.dart';
import 'package:allflow/features/capture/presentation/widgets/capture_tokens.dart';
import 'package:allflow/features/settings/presentation/providers/settings_provider.dart';
import 'package:allflow/features/spaces/presentation/pages/shared_task_edit_page.dart';
import 'package:allflow/features/tasks/presentation/pages/edit_task_page.dart';
import 'package:allflow/features/tasks/presentation/pages/review_drafts_page.dart';
import 'package:allflow/models/space.dart';
import 'package:allflow/models/task.dart';
import 'package:allflow/services/ai/ai_parsing_service.dart';
import 'package:allflow/services/ai/ai_parse_cache_repository.dart';
import 'package:allflow/services/speech/speech_service.dart' if (dart.library.js_interop) 'package:allflow/services/speech/speech_service_web.dart';
import 'package:allflow/shared/navigation/app_page_route.dart';
import 'package:allflow/shared/widgets/actions/app_header_round_icon_action.dart';
import 'package:allflow/shared/widgets/app_feedback_snack_bar.dart';
import 'package:allflow/shared/widgets/app_large_title_page_scaffold.dart';
import 'package:flutter/services.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:uuid/uuid.dart';

part '_capture_flow_speech.dart';
part '_capture_flow_image.dart';
part '_capture_flow_submission.dart';

enum CaptureFlowPresentation { page, panel }

class CaptureFlow extends ConsumerStatefulWidget {
  const CaptureFlow({
    super.key,
    this.onBackToHome,
    this.isActive = true,
    CaptureImagePicker? imagePicker,
    CaptureImageRecognitionService? imageRecognitionService,
    this.recognizedImageTextSubmitter,
    this.aiParseRequest,
    this.targetSpace,
    this.speech,
    this.initialDueAt,
    this.initialText,
    this.initialImagePaths = const [],
    this.initialShareId,
    this.initialAction,
    this.presentation = CaptureFlowPresentation.page,
    this.onDestinationOpening,
  })  : imagePicker = imagePicker ?? const _DefaultCaptureImagePicker(),
        imageRecognitionService = imageRecognitionService ??
            const MlKitCaptureImageRecognitionService();

  final VoidCallback? onBackToHome;
  final bool isActive;
  final CaptureImagePicker imagePicker;
  final CaptureImageRecognitionService imageRecognitionService;
  final Future<void> Function(String text)? recognizedImageTextSubmitter;
  final Future<AiParseEnvelope> Function(String text)? aiParseRequest;
  final Space? targetSpace;
  final CaptureSpeechService? speech;
  final DateTime? initialDueAt;
  final String? initialText;
  final List<String> initialImagePaths;
  final String? initialShareId;
  final CapturePanelAction? initialAction;
  final CaptureFlowPresentation presentation;
  final VoidCallback? onDestinationOpening;

  @override
  ConsumerState<CaptureFlow> createState() => _CaptureFlowState();
}

class _CaptureFlowState extends ConsumerState<CaptureFlow>
    with WidgetsBindingObserver {
  final CaptureHighlightTextController _quickAddController =
      CaptureHighlightTextController();
  final CaptureSubmissionService _submissionService =
      const CaptureSubmissionService();
  final CaptureDraftBuilder _draftBuilder = const CaptureDraftBuilder();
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
  CaptureVoiceState _voiceState = CaptureVoiceState.idle;
  late final CaptureSpeechController _voiceController;
  Completer<void>? _aiParseCancelSignal;
  DateTime? _manualDueAtOverride;
  String? _manualDueAtSourceText;
  Timer? _highlightEntryTimer;
  Timer? _panelFocusTimer;
  Timer? _initialActionTimer;
  String? _processedSharedImageShareId;
  final FocusNode _inputFocusNode = FocusNode();
  final ValueNotifier<int> _processingOverlayFreezeSignal =
      ValueNotifier<int>(0);
  Animation<double>? _routeAnimation;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _voiceController = CaptureSpeechController(
      speech: widget.speech,
      isActive: () => widget.isActive,
      isDisposing: () => _isDisposing,
      isProcessing: () => ref.read(captureDraftsProvider).isProcessing,
      onStateChanged: _setVoiceState,
      onText: (text, {required finalResult}) =>
          _handleSpeechText(text, finalResult: finalResult),
      onError: _handleSpeechError,
    );
    _quickAddController.setHighlightOpacity(1);
    final initialText = widget.initialText;
    if (initialText != null) {
      final boundedText = _boundedCaptureInput(
        initialText,
        notify: false,
      );
      _quickAddController.text = boundedText;
      _quickAddController.selection =
          TextSelection.collapsed(offset: boundedText.length);
    }
    _refreshSmartDecision(rebuild: false);
    if (widget.isActive) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (widget.initialAction == null) _focusAfterRouteEntry();
        _prewarmSpeech();
        _scheduleInitialAction();
        _scheduleSharedImages();
      });
    }
  }

  @override
  void didUpdateWidget(covariant CaptureFlow oldWidget) {
    super.didUpdateWidget(oldWidget);
    final initialText = widget.initialText;
    final isNewSharedCapture = widget.initialShareId != null &&
        widget.initialShareId != oldWidget.initialShareId;
    if (isNewSharedCapture ||
        (initialText != oldWidget.initialText && initialText != null)) {
      final boundedText = _boundedCaptureInput(
        initialText ?? '',
        notify: false,
      );
      _quickAddController.text = boundedText;
      _quickAddController.selection =
          TextSelection.collapsed(offset: boundedText.length);
      _manualDueAtOverride = null;
      _manualDueAtSourceText = null;
      _refreshSmartDecision(rebuild: false);
    }
    if (!oldWidget.isActive && widget.isActive) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (widget.initialAction == null) _focusAfterRouteEntry();
        _prewarmSpeech();
        _scheduleInitialAction();
        _scheduleSharedImages();
      });
    } else if (widget.initialShareId != oldWidget.initialShareId &&
        widget.isActive) {
      _scheduleSharedImages();
    } else if (oldWidget.isActive && !widget.isActive) {
      _panelFocusTimer?.cancel();
      _initialActionTimer?.cancel();
      _inputFocusNode.unfocus();
      _voiceController.requestStop('stop listening on inactive failed');
    }
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    _voiceController.handleAppLifecycleState(state);
  }

  @override
  void dispose() {
    _isDisposing = true;
    WidgetsBinding.instance.removeObserver(this);
    _voiceController.dispose();
    _routeAnimation?.removeStatusListener(_handleRouteAnimationStatus);
    _highlightEntryTimer?.cancel();
    _panelFocusTimer?.cancel();
    _initialActionTimer?.cancel();
    _inputFocusNode.dispose();
    _quickAddController.dispose();
    _processingOverlayFreezeSignal.dispose();
    super.dispose();
  }

  void _focusAfterRouteEntry() {
    if (!mounted || _isDisposing || !widget.isActive) return;
    if (widget.presentation == CaptureFlowPresentation.panel) {
      _panelFocusTimer?.cancel();
      _panelFocusTimer = Timer(
        AppBottomPanelTokens.motionDuration,
        _ensureInputFocus,
      );
      return;
    }
    final animation = ModalRoute.of(context)?.animation;
    if (animation == null || animation.status == AnimationStatus.completed) {
      _ensureInputFocus();
      return;
    }

    _routeAnimation?.removeStatusListener(_handleRouteAnimationStatus);
    _routeAnimation = animation;
    animation.addStatusListener(_handleRouteAnimationStatus);
  }

  void _handleRouteAnimationStatus(AnimationStatus status) {
    if (status != AnimationStatus.completed) return;
    _routeAnimation?.removeStatusListener(_handleRouteAnimationStatus);
    _routeAnimation = null;
    _ensureInputFocus();
  }

  void _ensureInputFocus() {
    _panelFocusTimer = null;
    if (!mounted || _isDisposing || !widget.isActive) return;
    if (!_inputFocusNode.hasFocus) {
      _inputFocusNode.requestFocus();
    }
  }

  void _scheduleInitialAction() {
    _initialActionTimer?.cancel();
    final action = widget.initialAction;
    if (action == null) return;
    _initialActionTimer = Timer(AppBottomPanelTokens.motionDuration, () {
      _initialActionTimer = null;
      if (!mounted || _isDisposing || !widget.isActive) return;
      switch (action) {
        case CapturePanelAction.camera:
          _fireAndReport(
            _captureImageFromCamera(),
            'capture image from camera quick action failed',
          );
        case CapturePanelAction.gallery:
          _fireAndReport(
            _captureImageFromGallery(),
            'capture image from gallery quick action failed',
          );
        case CapturePanelAction.submitText:
          _fireAndReport(
            _submitSmartCreate(
              _quickAddController.text,
              source: CaptureInputSource.typed,
            ),
            'submit pre-filled capture text failed',
          );
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final l10n = context.l10n;
    final isProcessing =
        ref.watch(captureDraftsProvider.select((value) => value.isProcessing));
    final inputText = _quickAddController.text.trim();
    final dueAt =
        _manualDueAtForText(inputText) ?? _latestDecision.parseResult.dueAt;
    final hasRecognizedDueAt = dueAt != null;
    final recognizedDueAtLabel =
        _voiceState == CaptureVoiceState.idle && dueAt != null
            ? _formatDueAtHint(dueAt)
            : null;
    final calendarDateHint = widget.initialDueAt == null
        ? null
        : l10n.captureCalendarDefaultDate(
            DateFormat.MMMd(Localizations.localeOf(context).toLanguageTag())
                .format(widget.initialDueAt!),
          );
    final recognitionHint =
        _voiceState == CaptureVoiceState.idle ? calendarDateHint ?? '' : '';
    if (widget.presentation == CaptureFlowPresentation.panel) {
      return _buildPanel(
        isDark: isDark,
        isProcessing: isProcessing,
        recognitionHint: recognitionHint,
        hasRecognizedDueAt: hasRecognizedDueAt,
        recognizedDueAtLabel: recognizedDueAtLabel,
        voiceState: _voiceState,
      );
    }

    return PopScope(
      canPop: !isProcessing,
      child: Stack(
        children: [
          AppLargeTitlePageScaffold(
            title: l10n.captureTitle,
            subtitle: l10n.captureSubtitle,
            leading: AppHeaderRoundIconAction(
              icon: AppIcons.arrow_back_ios_new,
              tooltip: '返回',
              onPressed: isProcessing ? null : _handleBack,
            ),
            slivers: [
              SliverFillRemaining(
                hasScrollBody: false,
                child: Padding(
                  padding: const EdgeInsets.only(
                    left: AppSpacing.pageHorizontal,
                    right: AppSpacing.pageHorizontal,
                    top: AppSpacing.sm,
                    bottom: 100,
                  ),
                  child: AbsorbPointer(
                    absorbing: isProcessing,
                    child: CapturePageBody(
                      isDark: isDark,
                      controller: _quickAddController,
                      inputFocusNode: _inputFocusNode,
                      quickAddSubmitText: l10n.captureSmartCreate,
                      recognitionHint: recognitionHint,
                      hasRecognizedDueAt: hasRecognizedDueAt,
                      recognizedDueAtLabel: recognizedDueAtLabel,
                      voiceState: _voiceState,
                      voiceEnabled: true,
                      voiceUnavailableMessage: l10n.captureVoiceInitFailed,
                      onInputChanged: (_) => _refreshSmartDecision(),
                      onQuickAddSubmit: () => _fireAndReport(
                        _submitSmartCreate(
                          _quickAddController.text.trim(),
                          source: CaptureInputSource.typed,
                        ),
                        'submit smart create failed',
                      ),
                      onRecognizedDueAtTap: _pickRecognizedDueAt,
                      onVoiceInputTap: () => _fireAndReport(
                        _voiceController.toggle(),
                        'toggle voice capture failed',
                      ),
                      onPhotoTap: () => _fireAndReport(
                        _captureImageFromCamera(),
                        'capture image from camera failed',
                      ),
                      onGalleryTap: () => _fireAndReport(
                        _captureImageFromGallery(),
                        'capture image from gallery failed',
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
          if (isProcessing)
            Positioned.fill(
              child: CaptureBlockingOverlay(
                isDark: isDark,
                freezeSignal: _processingOverlayFreezeSignal,
                onCancel:
                    _aiParseCancelSignal == null ? null : _cancelAiParsing,
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildPanel({
    required bool isDark,
    required bool isProcessing,
    required String recognitionHint,
    required bool hasRecognizedDueAt,
    required String? recognizedDueAtLabel,
    required CaptureVoiceState voiceState,
  }) {
    final l10n = context.l10n;
    return Stack(
      key: const Key('capture-panel-content'),
      children: [
        AbsorbPointer(
          absorbing: isProcessing,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              CaptureQuickAddSection(
                isDark: isDark,
                hintText: l10n.captureQuickAddHint,
                submitText: l10n.captureSmartCreate,
                emptyMessage: l10n.captureEmptyQuickAdd,
                controller: _quickAddController,
                focusNode: _inputFocusNode,
                onInputChanged: (_) => _refreshSmartDecision(),
                recognitionHint: recognitionHint,
                hasRecognizedDueAt: hasRecognizedDueAt,
                recognizedDueAtLabel: recognizedDueAtLabel,
                onRecognizedDueAtTap: _pickRecognizedDueAt,
                voiceState: voiceState,
                voiceEnabled: true,
                voiceUnavailableMessage: l10n.captureVoiceInitFailed,
                onVoiceTap: () => _fireAndReport(
                  _voiceController.toggle(),
                  'toggle voice capture failed',
                ),
                onSubmit: () => _fireAndReport(
                  _submitSmartCreate(
                    _quickAddController.text.trim(),
                    source: CaptureInputSource.typed,
                  ),
                  'submit smart create failed',
                ),
                photoText: l10n.capturePhoto,
                galleryText: l10n.captureGallery,
                onPhotoTap: () => _fireAndReport(
                  _captureImageFromCamera(),
                  'capture image from camera failed',
                ),
                onGalleryTap: () => _fireAndReport(
                  _captureImageFromGallery(),
                  'capture image from gallery failed',
                ),
              ),
            ],
          ),
        ),
        if (isProcessing)
          Positioned.fill(
            child: CaptureBlockingOverlay(
              isDark: isDark,
              freezeSignal: _processingOverlayFreezeSignal,
              compact: true,
              onCancel: _aiParseCancelSignal == null ? null : _cancelAiParsing,
            ),
          ),
      ],
    );
  }

  void _freezeProcessingOverlay() {
    _processingOverlayFreezeSignal.value += 1;
  }

  void _setVoiceState(CaptureVoiceState state) {
    if (_voiceState == state) return;
    _voiceState = state;
    if (mounted && !_isDisposing) {
      setState(() {});
    }
  }

  void _refreshSmartDecision({bool rebuild = true}) {
    if (_isDisposing) return;
    final text = _quickAddController.text.trim();
    if (_manualDueAtSourceText != null && _manualDueAtSourceText != text) {
      _manualDueAtOverride = null;
      _manualDueAtSourceText = null;
    }
    final decision = _submissionService.evaluate(text);
    final changed = _quickAddController.updateMatchedSpans(
      decision.parseResult.matchedSpans,
    );
    if (changed && decision.parseResult.matchedSpans.isNotEmpty) {
      _highlightEntryTimer?.cancel();
      _quickAddController.setHighlightOpacity(1);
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

  DateTime? _manualDueAtForText(String text) {
    if (_manualDueAtSourceText != text) return null;
    return _manualDueAtOverride;
  }

  Future<void> _pickRecognizedDueAt() async {
    final sourceText = _quickAddController.text.trim();
    final currentDueAt =
        _manualDueAtForText(sourceText) ?? _latestDecision.parseResult.dueAt;
    if (currentDueAt == null || !widget.isActive) return;

    _inputFocusNode.unfocus();
    final pickedDueAt = await pickCaptureDueAt(
      context: context,
      currentDueAt: currentDueAt,
    );
    if (pickedDueAt == null || !mounted || !widget.isActive) return;

    _manualDueAtOverride = pickedDueAt;
    _manualDueAtSourceText = sourceText;
    setState(() {});
  }

  void _fireAndReport(Future<void> future, String operation) {
    AppLog.fireAndReport(
      future,
      module: 'capture',
      operation: operation,
    );
  }

  Future<void> _handleBack() async {
    await _voiceController.stopListening();
    if (!mounted) return;
    final navigator = Navigator.of(context);
    if (navigator.canPop()) {
      navigator.maybePop();
      return;
    }
    widget.onBackToHome?.call();
  }

  String _boundedCaptureInput(String text, {bool notify = true}) {
    return boundCaptureInput(
      text,
      maxLength: CaptureTokens.quickAddMaxInputLength,
      onTooLong: notify && mounted && !_isDisposing
          ? () => showAppFeedbackSnackBar(
                context,
                context.l10n.captureInputTooLong(
                  CaptureTokens.quickAddMaxInputLength,
                ),
              )
          : null,
    );
  }

  void _refocusAfterImagePicker() {
    if (!mounted || _isDisposing || !widget.isActive) return;
    WidgetsBinding.instance.addPostFrameCallback((_) => _ensureInputFocus());
  }

  String _formatDueAtHint(DateTime dueAt) {
    return formatCaptureDueAtHint(dueAt);
  }
}

class _DefaultCaptureImagePicker implements CaptureImagePicker {
  const _DefaultCaptureImagePicker();

  @override
  bool supportsCamera() {
    return ImagePickerCaptureImagePicker().supportsCamera();
  }

  @override
  bool supportsGallery() {
    return ImagePickerCaptureImagePicker().supportsGallery();
  }

  @override
  Future<String?> pickFromCamera() {
    return ImagePickerCaptureImagePicker().pickFromCamera();
  }

  @override
  Future<String?> pickFromGallery() {
    return ImagePickerCaptureImagePicker().pickFromGallery();
  }
}
