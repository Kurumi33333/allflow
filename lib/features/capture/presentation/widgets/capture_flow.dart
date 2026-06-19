import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:allflow/core/l10n/context_l10n.dart';
import 'package:allflow/core/providers/database_provider.dart';
import 'package:allflow/core/theme/app_colors.dart';
import 'package:allflow/core/theme/app_icons.dart';
import 'package:allflow/core/theme/app_shapes.dart';
import 'package:allflow/core/theme/app_spacing.dart';
import 'package:allflow/data/remote/supabase_task_client.dart';
import 'package:allflow/features/capture/presentation/providers/capture_drafts_provider.dart';
import 'package:allflow/features/capture/presentation/services/capture_draft_builder.dart';
import 'package:allflow/features/capture/presentation/services/capture_image_recognition_service.dart';
import 'package:allflow/features/capture/presentation/services/ocr_text_cache_repository.dart';
import 'package:allflow/features/capture/presentation/services/capture_input_sanitizer.dart';
import 'package:allflow/features/capture/presentation/services/capture_submission_service.dart';
import 'package:allflow/features/capture/presentation/services/capture_time_rule_parser.dart';
import 'package:allflow/features/capture/presentation/widgets/capture_page_body.dart';
import 'package:allflow/features/capture/presentation/widgets/capture_highlight_text_controller.dart';
import 'package:allflow/features/capture/presentation/widgets/capture_quick_add_section.dart';
import 'package:allflow/features/capture/presentation/widgets/capture_square_option.dart';
import 'package:allflow/features/capture/presentation/widgets/capture_tokens.dart';
import 'package:allflow/features/settings/presentation/providers/settings_provider.dart';
import 'package:allflow/features/spaces/presentation/pages/shared_task_edit_page.dart';
import 'package:allflow/features/tasks/presentation/pages/edit_task_page.dart';
import 'package:allflow/features/tasks/presentation/pages/review_drafts_page.dart';
import 'package:allflow/models/space.dart';
import 'package:allflow/models/task.dart';
import 'package:allflow/services/ai/ai_parsing_service.dart';
import 'package:allflow/services/ai/ai_parse_cache_repository.dart';
import 'package:allflow/services/speech/speech_service.dart';
import 'package:allflow/shared/navigation/app_page_route.dart';
import 'package:allflow/shared/widgets/actions/app_header_round_icon_action.dart';
import 'package:allflow/shared/widgets/app_feedback_snack_bar.dart';
import 'package:allflow/shared/widgets/app_large_title_page_scaffold.dart';
import 'package:allflow/shared/widgets/app_motion_blurred_transition.dart';
import 'package:allflow/shared/widgets/app_motion_text_pulse.dart';
import 'package:flutter/foundation.dart' show ValueListenable, ValueNotifier;
import 'package:flutter/services.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:uuid/uuid.dart';

enum CaptureFlowPresentation { page, panel }

class CaptureFlow extends ConsumerStatefulWidget {
  const CaptureFlow({
    super.key,
    this.onBackToHome,
    this.isActive = true,
    CaptureImagePicker? imagePicker,
    CaptureImageRecognitionService? imageRecognitionService,
    this.recognizedImageTextSubmitter,
    this.targetSpace,
    this.speech,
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
  final Space? targetSpace;
  final CaptureSpeechService? speech;
  final CaptureFlowPresentation presentation;
  final VoidCallback? onDestinationOpening;

  @override
  ConsumerState<CaptureFlow> createState() => _CaptureFlowState();
}

class _CaptureFlowState extends ConsumerState<CaptureFlow> {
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
  bool _isStartingVoiceCapture = false;
  bool _acceptSpeechResults = true;
  bool? _speechAvailable;
  Future<void>? _stopListeningFuture;
  Timer? _highlightEntryTimer;
  final FocusNode _inputFocusNode = FocusNode();
  final ValueNotifier<int> _processingOverlayFreezeSignal =
      ValueNotifier<int>(0);
  Animation<double>? _routeAnimation;

  @override
  void initState() {
    super.initState();
    _quickAddController.setHighlightOpacity(1);
    _refreshSmartDecision(rebuild: false);
    if (widget.isActive) {
      WidgetsBinding.instance
          .addPostFrameCallback((_) => _focusAfterRouteEntry());
      WidgetsBinding.instance.addPostFrameCallback(
        (_) => unawaited(_precheckSpeechAvailability()),
      );
    }
  }

  @override
  void didUpdateWidget(covariant CaptureFlow oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!oldWidget.isActive && widget.isActive) {
      _acceptSpeechResults = true;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        _focusAfterRouteEntry();
        if (_speechAvailable == null) {
          unawaited(_precheckSpeechAvailability());
        }
      });
    } else if (oldWidget.isActive && !widget.isActive) {
      _acceptSpeechResults = false;
      _inputFocusNode.unfocus();
      unawaited(_stopListening());
    }
  }

  @override
  void dispose() {
    _isDisposing = true;
    _acceptSpeechResults = false;
    unawaited(_stopListening());
    _routeAnimation?.removeStatusListener(_handleRouteAnimationStatus);
    _highlightEntryTimer?.cancel();
    _inputFocusNode.dispose();
    _quickAddController.dispose();
    _processingOverlayFreezeSignal.dispose();
    super.dispose();
  }

  void _focusAfterRouteEntry() {
    if (!mounted || _isDisposing || !widget.isActive) return;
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
        ? l10n.captureTimeRecognized(_formatDueAtHint(dueAt))
        : l10n.captureNoTimeHint;

    if (widget.presentation == CaptureFlowPresentation.panel) {
      return _buildPanel(
        isDark: isDark,
        isProcessing: isProcessing,
        recognitionHint: recognitionHint,
        hasRecognizedDueAt: hasRecognizedDueAt,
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
                      voiceEnabled: _speechAvailable != false,
                      voiceUnavailableMessage: l10n.captureVoiceInitFailed,
                      onInputChanged: (_) => _refreshSmartDecision(),
                      onQuickAddSubmit: () => unawaited(
                        _submitSmartCreate(
                          _quickAddController.text.trim(),
                          source: CaptureInputSource.typed,
                        ),
                      ),
                      onVoiceInputTap: () => unawaited(_startVoiceCapture()),
                      onPhotoTap: () => unawaited(_captureImageFromCamera()),
                      onGalleryTap: () => unawaited(_captureImageFromGallery()),
                    ),
                  ),
                ),
              ),
            ],
          ),
          if (isProcessing)
            Positioned.fill(
              child: _CaptureBlockingOverlay(
                isDark: isDark,
                freezeSignal: _processingOverlayFreezeSignal,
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
  }) {
    final l10n = context.l10n;
    final colorScheme = Theme.of(context).colorScheme;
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
                voiceEnabled: _speechAvailable != false,
                voiceUnavailableMessage: l10n.captureVoiceInitFailed,
                onVoiceTap: () => unawaited(_startVoiceCapture()),
                onSubmit: () => unawaited(
                  _submitSmartCreate(
                    _quickAddController.text.trim(),
                    source: CaptureInputSource.typed,
                  ),
                ),
              ),
              const SizedBox(height: AppSpacing.sectionGap),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  CaptureSquareOption(
                    icon: AppIcons.camera_alt_outlined,
                    iconColor: colorScheme.error,
                    bgColor: colorScheme.errorContainer,
                    title: l10n.capturePhoto,
                    showLabel: false,
                    isCircular: true,
                    semanticsLabel: l10n.capturePhoto,
                    tooltip: l10n.capturePhoto,
                    onTap: () => unawaited(_captureImageFromCamera()),
                  ),
                  const SizedBox(width: AppSpacing.md),
                  CaptureSquareOption(
                    icon: AppIcons.image_outlined,
                    iconColor: colorScheme.primary,
                    bgColor: colorScheme.primaryContainer,
                    title: l10n.captureGallery,
                    showLabel: false,
                    isCircular: true,
                    semanticsLabel: l10n.captureGallery,
                    tooltip: l10n.captureGallery,
                    onTap: () => unawaited(_captureImageFromGallery()),
                  ),
                ],
              ),
            ],
          ),
        ),
        if (isProcessing)
          Positioned.fill(
            child: _CaptureBlockingOverlay(
              isDark: isDark,
              freezeSignal: _processingOverlayFreezeSignal,
              compact: true,
            ),
          ),
      ],
    );
  }

  void _freezeProcessingOverlay() {
    _processingOverlayFreezeSignal.value += 1;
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

  Future<void> _stopListening() {
    final existing = _stopListeningFuture;
    if (existing != null) return existing;
    final future = _speech.stopListening();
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

  Future<void> _captureImageFromCamera() async {
    if (!widget.imagePicker.supportsCamera()) {
      showAppFeedbackSnackBar(context, context.l10n.captureCameraUnsupported);
      return;
    }
    await _captureImage(widget.imagePicker.pickFromCamera);
  }

  Future<void> _captureImageFromGallery() async {
    if (!widget.imagePicker.supportsGallery()) {
      showAppFeedbackSnackBar(context, context.l10n.captureGalleryUnsupported);
      return;
    }
    await _captureImage(widget.imagePicker.pickFromGallery);
  }

  Future<void> _captureImage(Future<String?> Function() pickImage) async {
    if (!widget.isActive) return;
    if (ref.read(captureDraftsProvider).isProcessing) return;
    _acceptSpeechResults = false;
    await _stopListening();
    if (!mounted || _isDisposing) return;

    String? imagePath;
    try {
      imagePath = await pickImage();
    } on MissingPluginException {
      if (mounted && !_isDisposing) {
        showAppFeedbackSnackBar(
            context, context.l10n.captureImagePluginMissing);
      }
      _refocusAfterImagePicker();
      return;
    } catch (_) {
      if (mounted && !_isDisposing) {
        showAppFeedbackSnackBar(context, context.l10n.captureImagePickFailed);
      }
      _refocusAfterImagePicker();
      return;
    }
    if (imagePath == null || imagePath.trim().isEmpty) {
      _refocusAfterImagePicker();
      return;
    }
    final selectedImagePath = imagePath.trim();
    if (!mounted || _isDisposing) return;

    final notifier = ref.read(captureDraftsProvider.notifier);
    notifier.setProcessing(true);
    String recognizedText;
    try {
      final cacheRepository = OcrTextCacheRepository(
        ref.read(appDatabaseProvider),
      );
      String? imageHash;
      try {
        final imageFile = File(selectedImagePath);
        if (!imageFile.existsSync()) {
          recognizedText = await widget.imageRecognitionService
              .recognizeText(selectedImagePath);
        } else {
          imageHash = OcrTextCacheRepository.cacheKey(
            await imageFile.readAsBytes(),
          );
          final cached = await cacheRepository.get(imageHash);
          if (cached != null) {
            recognizedText = cached.recognizedText;
          } else {
            recognizedText = await widget.imageRecognitionService
                .recognizeText(selectedImagePath);
            await cacheRepository.put(
              imageHash: imageHash,
              recognizedText: recognizedText,
            );
          }
        }
      } catch (_) {
        recognizedText = await widget.imageRecognitionService
            .recognizeText(selectedImagePath);
      }
    } catch (_) {
      if (mounted && !_isDisposing) {
        showAppFeedbackSnackBar(context, context.l10n.captureOcrFailed);
      }
      _refocusAfterImagePicker();
      return;
    } finally {
      final current = ref.read(captureDraftsProvider).isProcessing;
      if (current) {
        notifier.setProcessing(false);
      }
    }
    if (!mounted || _isDisposing) return;
    if (recognizedText.trim().isEmpty) {
      showAppFeedbackSnackBar(context, context.l10n.captureOcrEmpty);
      _refocusAfterImagePicker();
      return;
    }

    final resolvedText = _boundedCaptureInput(recognizedText);
    final submitter = widget.recognizedImageTextSubmitter;
    if (submitter != null) {
      await submitter(resolvedText);
      _refocusAfterImagePicker();
      return;
    }
    await _submitSmartCreate(resolvedText, source: CaptureInputSource.typed);
  }

  Future<void> _startVoiceCapture() async {
    if (!widget.isActive) return;
    if (ref.read(captureDraftsProvider).isProcessing) return;
    if (_speechAvailable == false) return;
    if (_isStartingVoiceCapture) return;
    final service = _speech;
    if (service.isListening) return;
    _isStartingVoiceCapture = true;
    try {
      _acceptSpeechResults = false;
      final ok =
          _speechAvailable == true ? true : await _initializeSpeech(service);
      if (!mounted || _isDisposing) return;
      if (!ok) {
        setState(() => _speechAvailable = false);
        showAppFeedbackSnackBar(context, context.l10n.captureVoiceInitFailed);
        return;
      }
      if (_speechAvailable != true) {
        setState(() => _speechAvailable = true);
      }
      _acceptSpeechResults = true;
      showAppFeedbackSnackBar(context, context.l10n.captureVoiceListening);
      final started = await _startSpeechListening(service);
      if (!mounted || _isDisposing) return;
      if (!started) {
        _acceptSpeechResults = false;
        setState(() => _speechAvailable = false);
        showAppFeedbackSnackBar(context, context.l10n.captureVoiceInitFailed);
      }
    } finally {
      _isStartingVoiceCapture = false;
    }
  }

  Future<bool> _initializeSpeech(CaptureSpeechService service) async {
    try {
      return await service.initialize();
    } on PlatformException {
      return false;
    } on MissingPluginException {
      return false;
    }
  }

  Future<void> _precheckSpeechAvailability() async {
    if (!mounted || _isDisposing || !widget.isActive) return;
    if (ref.read(captureDraftsProvider).isProcessing) return;
    final ok = await _initializeSpeech(_speech);
    if (!mounted || _isDisposing || !widget.isActive) return;
    setState(() => _speechAvailable = ok);
  }

  Future<bool> _startSpeechListening(CaptureSpeechService service) async {
    try {
      await service.startListening(
        onPartial: (text) {
          _handleSpeechText(text, finalResult: false);
        },
        onResult: (text) {
          _handleSpeechText(text, finalResult: true);
        },
      );
      return true;
    } on PlatformException {
      return false;
    } on MissingPluginException {
      return false;
    }
  }

  CaptureSpeechService get _speech => widget.speech ?? SpeechService.instance;

  void _handleSpeechText(String text, {required bool finalResult}) {
    if (!mounted || _isDisposing || !widget.isActive || !_acceptSpeechResults) {
      return;
    }
    final trimmed = _boundedCaptureInput(text, notify: finalResult);
    if (trimmed.isEmpty) return;
    _quickAddController.text = trimmed;
    _quickAddController.selection =
        TextSelection.collapsed(offset: trimmed.length);
    _refreshSmartDecision();
    if (!finalResult) return;
    _acceptSpeechResults = false;
    unawaited(_stopListening());
  }

  Future<void> _submitSmartCreate(
    String text, {
    required CaptureInputSource source,
  }) async {
    final boundedText = _boundedCaptureInput(text);
    if (boundedText.isEmpty) return;
    if (ref.read(captureDraftsProvider).isProcessing) return;
    final decision = _submissionService.evaluate(boundedText);
    final changed = _quickAddController.updateMatchedSpans(
      decision.parseResult.matchedSpans,
    );
    if (changed && decision.parseResult.matchedSpans.isNotEmpty) {
      _highlightEntryTimer?.cancel();
      _quickAddController.setHighlightOpacity(1);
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
          originalText: boundedText,
          resolvedTitle: decision.resolvedTitle,
          dueAt: decision.parseResult.dueAt!,
          source: source,
        );
        return;
      } catch (_) {
        if (mounted && !_isDisposing) {
          showAppFeedbackSnackBar(context, context.l10n.captureRuleFallback);
        }
      }
    }

    await _captureTextWithAi(boundedText);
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
      final userId = _currentUserId();
      // 仅作为编辑页预填草稿，不入库；用户点保存才 createTask。
      final draft = Task(
        id: const Uuid().v4(),
        userId: userId,
        title: resolvedTitle.trim().isEmpty
            ? originalText.trim()
            : resolvedTitle.trim(),
        dueAt: dueAt,
        status: TaskStatus.pending,
        sourceText: originalText,
      );
      if (!mounted || _isDisposing) return;
      _freezeProcessingOverlay();
      widget.onDestinationOpening?.call();
      _quickAddController.clear();
      _refreshSmartDecision();
      notifier.setProcessing(false);
      await WidgetsBinding.instance.endOfFrame;
      if (!mounted || _isDisposing) return;
      final navigator = Navigator.of(context);
      final saved = await navigator.push<bool>(
        appSecondaryPageRoute(
          builder: (_) => widget.targetSpace == null
              ? EditTaskPage(initialDraft: draft)
              : SharedTaskEditPage(
                  space: widget.targetSpace!,
                  initialDraft: draft,
                ),
        ),
      );
      if (saved == true && widget.targetSpace != null && mounted) {
        notifier.setProcessing(false);
        navigator.pop(true);
        return;
      }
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
      final userId = _currentUserId();
      List<Task> drafts;
      String? aiRawResponse;
      try {
        final aiService = AiParsingService(
          SupabaseRemoteClient(Supabase.instance.client),
          cacheRepository:
              AiParseCacheRepository(ref.read(appDatabaseProvider)),
        );
        final envelope = await aiService.parseDetailed(text);
        aiRawResponse = jsonEncode(envelope.rawResponse);
        drafts = _draftBuilder.buildFromAiResult(
          envelope.result,
          originalText: text,
          userId: userId,
        );
        if (drafts.isEmpty) {
          drafts = _draftBuilder.buildFromText(text: text, userId: userId);
          if (mounted && !_isDisposing) {
            showAppFeedbackSnackBar(
              context,
              context.l10n.captureAiNoTaskFallback,
            );
          }
        }
      } catch (error) {
        aiRawResponse = formatAiParseFailureRawResponse(error);
        drafts = _draftBuilder.buildFromText(text: text, userId: userId);
        if (mounted && !_isDisposing) {
          showAppFeedbackSnackBar(context, context.l10n.captureAiParseFallback);
        }
      }

      _freezeProcessingOverlay();
      notifier.setDrafts(
        drafts,
        sourceText: saveSourceText ? text : null,
        aiRawResponse: aiRawResponse,
      );
      if (!mounted || _isDisposing) return;
      notifier.setProcessing(false);
      widget.onDestinationOpening?.call();
      _quickAddController.clear();
      _refreshSmartDecision();
      await WidgetsBinding.instance.endOfFrame;
      if (!mounted || _isDisposing) return;
      final navigator = Navigator.of(context);
      final posted = await navigator.push<bool>(
        appSecondaryPageRoute(
          builder: (_) => ReviewDraftsPage(targetSpace: widget.targetSpace),
        ),
      );
      if (posted == true && widget.targetSpace != null && mounted) {
        notifier.setProcessing(false);
        navigator.pop(true);
        return;
      }
    } finally {
      final current = ref.read(captureDraftsProvider).isProcessing;
      if (current) {
        notifier.setProcessing(false);
      }
    }
  }

  String _boundedCaptureInput(String text, {bool notify = true}) {
    final trimmed = sanitizeCaptureInput(text);
    final characters = trimmed.characters;
    if (characters.length <= CaptureTokens.quickAddMaxInputLength) {
      return trimmed;
    }
    if (notify && mounted && !_isDisposing) {
      showAppFeedbackSnackBar(
        context,
        context.l10n.captureInputTooLong(
          CaptureTokens.quickAddMaxInputLength,
        ),
      );
    }
    return characters.take(CaptureTokens.quickAddMaxInputLength).toString();
  }

  void _refocusAfterImagePicker() {
    if (!mounted || _isDisposing || !widget.isActive) return;
    WidgetsBinding.instance.addPostFrameCallback((_) => _ensureInputFocus());
  }

  String _formatDueAtHint(DateTime dueAt) {
    final month = dueAt.month.toString().padLeft(2, '0');
    final day = dueAt.day.toString().padLeft(2, '0');
    final hour = dueAt.hour.toString().padLeft(2, '0');
    final minute = dueAt.minute.toString().padLeft(2, '0');
    return '$month-$day $hour:$minute';
  }

  String _currentUserId() {
    try {
      return Supabase.instance.client.auth.currentUser?.id ?? 'local_user';
    } catch (_) {
      return 'local_user';
    }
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

class _CaptureBlockingOverlay extends StatefulWidget {
  const _CaptureBlockingOverlay({
    required this.isDark,
    required this.freezeSignal,
    this.compact = false,
  });

  final bool isDark;
  final ValueListenable<int> freezeSignal;
  final bool compact;

  @override
  State<_CaptureBlockingOverlay> createState() =>
      _CaptureBlockingOverlayState();
}

class _CaptureBlockingOverlayState extends State<_CaptureBlockingOverlay> {
  static const double _cardWidth = 300;
  static const double _cardRadius = 24;
  static const int _stageOneEndSeconds = 3;
  static const int _stageTwoEndSeconds = 6;
  static const int _stageThreeEndSeconds = 9;
  static const Duration _tickInterval = Duration(milliseconds: 200);

  late final DateTime _startedAt;
  Timer? _timer;
  Duration _elapsed = Duration.zero;

  @override
  void initState() {
    super.initState();
    widget.freezeSignal.addListener(_handleFreezeSignal);
    _startedAt = DateTime.now();
    _timer = Timer.periodic(_tickInterval, (timer) {
      if (!mounted) return;
      setState(() {
        final tickElapsed = _tickInterval * timer.tick;
        final wallElapsed = DateTime.now().difference(_startedAt);
        _elapsed = wallElapsed > tickElapsed ? wallElapsed : tickElapsed;
      });
    });
  }

  @override
  void didUpdateWidget(covariant _CaptureBlockingOverlay oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (identical(widget.freezeSignal, oldWidget.freezeSignal)) return;
    oldWidget.freezeSignal.removeListener(_handleFreezeSignal);
    widget.freezeSignal.addListener(_handleFreezeSignal);
  }

  @override
  void dispose() {
    widget.freezeSignal.removeListener(_handleFreezeSignal);
    _timer?.cancel();
    super.dispose();
  }

  void _handleFreezeSignal() {
    _timer?.cancel();
    _timer = null;
  }

  int get _stageIndex {
    final seconds = _elapsed.inSeconds;
    if (seconds < _stageOneEndSeconds) return 0;
    if (seconds < _stageTwoEndSeconds) return 1;
    if (seconds < _stageThreeEndSeconds) return 2;
    return 3;
  }

  String get _statusText {
    return switch (_stageIndex) {
      0 => '正在识别任务信息',
      1 => '正在拆分多项任务',
      2 => '正在提取截止事项',
      _ => '解析时间较长，请稍候',
    };
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final titleStyle = Theme.of(context).textTheme.titleMedium?.copyWith(
          fontWeight: FontWeight.w700,
          color: colorScheme.onSurface,
        );
    if (widget.compact) {
      return ColoredBox(
        color: widget.isDark
            ? AppColors.darkSurfaceRaised
            : AppColors.surfaceRaised,
        child: Center(
          child: _CaptureProcessingCopySwitcher(
            stageIndex: _stageIndex,
            statusText: _statusText,
            textStyle: titleStyle,
            blurred: false,
          ),
        ),
      );
    }
    return Stack(
      children: [
        ModalBarrier(
          dismissible: false,
          color: Colors.black.withValues(alpha: 0.36),
        ),
        Center(
          child: Container(
            width: _cardWidth,
            padding: const EdgeInsets.all(AppSpacing.cardPadding),
            decoration: ShapeDecoration(
              color: widget.isDark
                  ? colorScheme.surfaceContainerHigh
                  : AppColors.surfaceRaised,
              shape: AppShapes.smoothRect(_cardRadius),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                _CaptureProcessingCopySwitcher(
                  stageIndex: _stageIndex,
                  statusText: _statusText,
                  textStyle: titleStyle,
                  blurred: true,
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _CaptureProcessingCopySwitcher extends StatelessWidget {
  const _CaptureProcessingCopySwitcher({
    required this.stageIndex,
    required this.statusText,
    required this.textStyle,
    required this.blurred,
  });

  final int stageIndex;
  final String statusText;
  final TextStyle? textStyle;
  final bool blurred;

  @override
  Widget build(BuildContext context) {
    final text = Text(
      key: ValueKey<int>(stageIndex),
      statusText,
      style: textStyle,
      textAlign: TextAlign.center,
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
      softWrap: false,
    );
    return AppMotionTextPulse(
      pulseKey: stageIndex,
      child: blurred
          ? AppMotionBlurredTransition(
              transitionKey: stageIndex,
              alignment: AlignmentDirectional.center,
              forceBlur: true,
              child: text,
            )
          : text,
    );
  }
}
