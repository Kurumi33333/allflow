part of 'capture_flow.dart';

// ignore_for_file: invalid_use_of_protected_member
extension _CaptureFlowSubmissionMethods on _CaptureFlowState {
  Future<void> _submitSmartCreate(
    String text, {
    required CaptureInputSource source,
  }) async {
    final boundedText = _boundedCaptureInput(text);
    if (boundedText.isEmpty) return;
    if (ref.read(captureDraftsProvider).isProcessing) return;
    final dueAtOverride = _manualDueAtForText(boundedText);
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
          dueAt: dueAtOverride ?? decision.parseResult.dueAt!,
          source: source,
        );
        return;
      } catch (_) {
        if (mounted && !_isDisposing) {
          showAppFeedbackSnackBar(context, context.l10n.captureRuleFallback);
        }
      }
    }

    await _captureTextWithAi(
      boundedText,
      dueAtOverride: dueAtOverride,
    );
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
    final saveSourceText = ref.read(settingsProvider).saveSourceText;
    notifier.setProcessing(true);
    try {
      final userId = currentUserIdOrLocal();
      final draft = Task(
        id: const Uuid().v4(),
        userId: userId,
        title: resolvedTitle.trim().isEmpty
            ? originalText.trim()
            : resolvedTitle.trim(),
        dueAt: dueAt,
        status: TaskStatus.pending,
        sourceText: saveSourceText ? originalText : null,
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

  Future<void> _captureTextWithAi(
    String text, {
    DateTime? dueAtOverride,
  }) async {
    if (text.trim().isEmpty) return;
    if (ref.read(captureDraftsProvider).isProcessing) return;

    _acceptSpeechResults = false;
    await _stopListening();
    if (!mounted || _isDisposing) return;

    if (ref.read(captureDraftsProvider).drafts.isNotEmpty) {
      await Navigator.of(context).push<bool>(
        appSecondaryPageRoute(
          builder: (_) => const ReviewDraftsPage(),
        ),
      );
      if (!mounted || _isDisposing) return;
      if (ref.read(captureDraftsProvider).drafts.isNotEmpty) {
        showAppFeedbackSnackBar(
          context,
          context.l10n.capturePendingDraftsReviewFirst,
        );
        return;
      }
    }

    final notifier = ref.read(captureDraftsProvider.notifier);
    final saveSourceText = ref.read(settingsProvider).saveSourceText;
    final cancelSignal = Completer<void>();
    _aiParseCancelSignal = cancelSignal;
    notifier.setProcessing(true);
    try {
      final userId = currentUserIdOrLocal();
      List<Task> drafts;
      String? aiRawResponse;
      try {
        final parseRequest = widget.aiParseRequest?.call(text) ??
            AiParsingService(
              SupabaseRemoteClient(Supabase.instance.client),
              cacheRepository:
                  AiParseCacheRepository(ref.read(appDatabaseProvider)),
            ).parseDetailed(text);
        final envelope = await Future.any<AiParseEnvelope?>([
          parseRequest,
          cancelSignal.future.then<AiParseEnvelope?>((_) => null),
        ]);
        if (envelope == null ||
            !identical(_aiParseCancelSignal, cancelSignal)) {
          return;
        }
        aiRawResponse = jsonEncode(envelope.rawResponse);
        drafts = _draftBuilder.buildFromAiResult(
          envelope.result,
          originalText: text,
          userId: userId,
          saveSourceText: saveSourceText,
          dueAtOverride: dueAtOverride,
          defaultDueAt: widget.initialDueAt,
        );
        if (drafts.isEmpty) {
          drafts = _draftBuilder.buildFromText(
            text: text,
            userId: userId,
            saveSourceText: saveSourceText,
            dueAtOverride: dueAtOverride,
            defaultDueAt: widget.initialDueAt,
          );
          if (mounted && !_isDisposing) {
            showAppFeedbackSnackBar(
              context,
              context.l10n.captureAiNoTaskFallback,
            );
          }
        }
      } catch (error) {
        if (!identical(_aiParseCancelSignal, cancelSignal)) return;
        aiRawResponse = formatAiParseFailureRawResponse(error);
        drafts = _draftBuilder.buildFromText(
          text: text,
          userId: userId,
          saveSourceText: saveSourceText,
          dueAtOverride: dueAtOverride,
          defaultDueAt: widget.initialDueAt,
        );
        if (mounted && !_isDisposing) {
          showAppFeedbackSnackBar(context, context.l10n.captureAiParseFallback);
        }
      }

      _freezeProcessingOverlay();
      final storedForActiveUser = notifier.setDrafts(
        drafts,
        sourceText: saveSourceText ? text : null,
        aiRawResponse: aiRawResponse,
        userId: userId,
      );
      if (!storedForActiveUser) return;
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
      if (identical(_aiParseCancelSignal, cancelSignal)) {
        _aiParseCancelSignal = null;
        if (ref.read(captureDraftsProvider).isProcessing) {
          notifier.setProcessing(false);
        }
      }
    }
  }

  void _cancelAiParsing() {
    final cancelSignal = _aiParseCancelSignal;
    if (cancelSignal == null) return;

    _aiParseCancelSignal = null;
    if (!cancelSignal.isCompleted) cancelSignal.complete();
    _freezeProcessingOverlay();
    ref.read(captureDraftsProvider.notifier).setProcessing(false);
    if (mounted && !_isDisposing) _inputFocusNode.requestFocus();
  }
}
