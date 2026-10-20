import 'package:allflow/shared/widgets/app_dialog.dart';
import 'dart:async';
import 'package:allflow/core/logging/app_log.dart';

import 'package:allflow/core/theme/app_action_tokens.dart';
import 'package:allflow/core/theme/app_colors.dart';
import 'package:allflow/core/theme/app_icons.dart';
import 'package:allflow/core/theme/app_motion.dart';
import 'package:allflow/core/theme/app_shadows.dart';
import 'package:allflow/core/theme/app_shapes.dart';
import 'package:allflow/core/theme/app_spacing.dart';
import 'package:allflow/core/theme/app_typography.dart';
import 'package:allflow/features/capture/presentation/widgets/capture_tokens.dart';
import 'package:allflow/shared/widgets/actions/app_icon_button.dart';
import 'package:allflow/shared/widgets/actions/app_header_round_menu_action.dart';
import 'package:allflow/shared/widgets/actions/app_pressable_surface.dart';
import 'package:allflow/shared/widgets/app_motion_opacity.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:motor/motor.dart';

class AppCaptureFab extends StatefulWidget {
  const AppCaptureFab({
    super.key,
    required this.onPressed,
    required this.tooltip,
    this.semanticLabel,
    this.buttonKey,
    this.onCaptureUsed,
    this.onQuickCapture,
    this.onExpandedChanged,
    this.onVoiceTap,
    this.voiceIsStarting = false,
    this.voiceIsListening = false,
    this.onPhotoCapture,
    this.onGalleryCapture,
    this.quickCaptureController,
    this.onQuickCaptureInputChanged,
    this.expandRequest = 0,
    this.quickCaptureFooter,
    this.quickCaptureHint,
    this.quickCaptureSubmitTooltip,
    this.quickCaptureExpandTooltip = '展开编辑',
    this.quickCaptureEditorTitle = '编辑识别内容',
    this.quickCaptureEditorCloseTooltip = '完成编辑',
    this.attachmentTooltip = '添加附件',
    this.voiceCaptureTooltip = '语音输入',
    this.voiceCaptureCancelTooltip = '取消启动',
    this.voiceCaptureStopTooltip = '停止语音输入',
    this.photoCaptureLabel = '拍照',
    this.galleryCaptureLabel = '相册',
  });

  final VoidCallback onPressed;
  final String tooltip;
  final String? semanticLabel;
  final Key? buttonKey;
  final VoidCallback? onCaptureUsed;
  final Future<bool> Function(String text)? onQuickCapture;
  final ValueChanged<bool>? onExpandedChanged;
  final VoidCallback? onVoiceTap;
  final bool voiceIsStarting;
  final bool voiceIsListening;
  final ValueChanged<String>? onPhotoCapture;
  final ValueChanged<String>? onGalleryCapture;
  final TextEditingController? quickCaptureController;
  final ValueChanged<String>? onQuickCaptureInputChanged;
  final int expandRequest;
  final Widget? quickCaptureFooter;
  final String? quickCaptureHint;
  final String? quickCaptureSubmitTooltip;
  final String quickCaptureExpandTooltip;
  final String quickCaptureEditorTitle;
  final String quickCaptureEditorCloseTooltip;
  final String attachmentTooltip;
  final String voiceCaptureTooltip;
  final String voiceCaptureCancelTooltip;
  final String voiceCaptureStopTooltip;
  final String photoCaptureLabel;
  final String galleryCaptureLabel;

  @override
  State<AppCaptureFab> createState() => _AppCaptureFabState();
}

class _AppCaptureFabState extends State<AppCaptureFab> {
  late TextEditingController _controller;
  TextEditingController? _ownedController;
  Widget? _retainedQuickCaptureFooter;
  static const _quickCaptureFooterHeight = 44.0;
  final _focusNode = FocusNode();
  Timer? _successTimer;
  var _expanded = false;
  var _submitting = false;
  var _showSaved = false;
  double? _previousKeyboardInset;

  @override
  void initState() {
    super.initState();
    _bindController(widget.quickCaptureController);
    if (widget.expandRequest > 0) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _expand();
      });
    }
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final keyboardInset = MediaQuery.viewInsetsOf(context).bottom;
    final previousKeyboardInset = _previousKeyboardInset;
    _previousKeyboardInset = keyboardInset;
    if (previousKeyboardInset == null ||
        keyboardInset >= previousKeyboardInset) {
      return;
    }

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || !_expanded || _submitting) return;
      if (_voiceActive) _toggleVoiceCapture();
      _collapse(force: true);
    });
  }

  void _bindController(TextEditingController? controller) {
    _ownedController = controller == null ? TextEditingController() : null;
    _controller = controller ?? _ownedController!;
    _controller.addListener(_handleInputChanged);
  }

  @override
  void didUpdateWidget(covariant AppCaptureFab oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.expandRequest != widget.expandRequest) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _expand();
      });
    }
    if (widget.quickCaptureFooter != null) {
      _retainedQuickCaptureFooter = widget.quickCaptureFooter;
    } else if (_expanded) {
      _retainedQuickCaptureFooter = oldWidget.quickCaptureFooter;
    } else {
      _retainedQuickCaptureFooter = null;
    }
    if (oldWidget.quickCaptureController != widget.quickCaptureController) {
      _controller.removeListener(_handleInputChanged);
      _ownedController?.dispose();
      _bindController(widget.quickCaptureController);
    }
  }

  void _clearExitedQuickCaptureFooter(AnimationStatus status) {
    if (status != AnimationStatus.dismissed ||
        widget.quickCaptureFooter != null ||
        _retainedQuickCaptureFooter == null) {
      return;
    }

    setState(() => _retainedQuickCaptureFooter = null);
  }

  @override
  void dispose() {
    _successTimer?.cancel();
    _controller.removeListener(_handleInputChanged);
    _ownedController?.dispose();
    _focusNode.dispose();
    super.dispose();
  }

  void _handleInputChanged() {
    if (mounted) setState(() {});
  }

  void _expand() {
    if (_expanded || _submitting) return;
    setState(() => _expanded = true);
    widget.onExpandedChanged?.call(true);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted && _expanded) _focusNode.requestFocus();
    });
  }

  void _toggleExpanded() {
    if (_expanded) {
      _collapse();
    } else {
      widget.onCaptureUsed?.call();
      _expand();
    }
  }

  bool get _voiceActive => widget.voiceIsStarting || widget.voiceIsListening;

  void _collapse({bool force = false}) {
    if (_voiceActive && !force) return;
    _successTimer?.cancel();
    _focusNode.unfocus();
    final wasExpanded = _expanded;
    setState(() {
      _expanded = false;
      _showSaved = false;
    });
    if (wasExpanded) widget.onExpandedChanged?.call(false);
  }

  void _selectAttachment(_CaptureAttachmentAction action) {
    widget.onCaptureUsed?.call();
    final text = _controller.text.trim();
    if (_voiceActive) _toggleVoiceCapture();
    _clearController();
    _collapse(force: true);
    final callback = switch (action) {
      _CaptureAttachmentAction.photo => widget.onPhotoCapture,
      _CaptureAttachmentAction.gallery => widget.onGalleryCapture,
    };
    if (callback != null) {
      callback(text);
    } else {
      widget.onPressed();
    }
  }

  void _toggleVoiceCapture() {
    if (_submitting || !_expanded || widget.onVoiceTap == null) return;
    widget.onCaptureUsed?.call();
    widget.onVoiceTap!.call();
  }

  void _clearController() {
    _controller.clear();
    widget.onQuickCaptureInputChanged?.call('');
  }

  void _handleTapOutside() {
    if (!_expanded || _voiceActive) return;
    _focusNode.unfocus();
    if (_controller.text.trim().isEmpty && !_submitting) _collapse();
  }

  Future<void> _submitQuickCapture() async {
    final text = _controller.text.trim();
    if (text.isEmpty ||
        _submitting ||
        _voiceActive ||
        widget.onQuickCapture == null) {
      _focusNode.requestFocus();
      return;
    }

    widget.onCaptureUsed?.call();
    _focusNode.unfocus();
    setState(() => _submitting = true);
    final saved = await widget.onQuickCapture!(text);
    if (!mounted) return;
    setState(() => _submitting = false);
    if (!saved) {
      _focusNode.requestFocus();
      return;
    }

    AppLog.fireAndReport(
      HapticFeedback.selectionClick(),
      module: 'capture',
      operation: 'haptic feedback',
    );
    _clearController();
    setState(() => _showSaved = true);
    _successTimer = Timer(AppMotion.fast, _collapse);
  }

  Future<void> _openExpandedEditor() async {
    if (!_expanded || _submitting) return;
    _focusNode.unfocus();
    await showAppDialog<void>(
      context: context,
      useSafeArea: false,
      barrierDismissible: false,
      builder: (dialogContext) {
        final colors = AppColors.of(dialogContext);
        return Dialog.fullscreen(
          backgroundColor: colors.surface,
          child: Scaffold(
            backgroundColor: colors.surface,
            appBar: AppBar(
              backgroundColor: colors.surface,
              surfaceTintColor: Colors.transparent,
              leadingWidth: 56,
              leading: AppIconButton(
                icon: AppIcons.close,
                tooltip: widget.quickCaptureEditorCloseTooltip,
                semanticLabel: widget.quickCaptureEditorCloseTooltip,
                onPressed: () => Navigator.of(dialogContext).pop(),
                variant: AppActionVariant.tertiary,
                size: AppActionSize.sm,
                buttonSize: 40,
                iconSize: 20,
                shadowEnabled: false,
              ),
              title: Text(
                widget.quickCaptureEditorTitle,
                style: AppTypography.titleLarge.copyWith(
                  color: colors.textPrimary,
                ),
              ),
            ),
            body: SafeArea(
              top: false,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(
                  AppSpacing.pageHorizontal,
                  AppSpacing.md,
                  AppSpacing.pageHorizontal,
                  AppSpacing.md,
                ),
                child: DecoratedBox(
                  decoration: ShapeDecoration(
                    color: colors.surfaceRaised,
                    shape: AppShapes.smoothRect(AppSpacing.lg),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(AppSpacing.md),
                    child: TextField(
                      controller: _controller,
                      autofocus: true,
                      keyboardType: TextInputType.multiline,
                      textInputAction: TextInputAction.newline,
                      textAlignVertical: TextAlignVertical.top,
                      expands: true,
                      maxLines: null,
                      style: AppTypography.bodyLarge.copyWith(
                        color: colors.textPrimary,
                      ),
                      decoration: InputDecoration(
                        hintText: widget.quickCaptureHint ?? '记下一件事…',
                        hintStyle: AppTypography.bodyLarge.copyWith(
                          color: colors.textTertiary,
                        ),
                        border: InputBorder.none,
                        enabledBorder: InputBorder.none,
                        focusedBorder: InputBorder.none,
                        disabledBorder: InputBorder.none,
                        filled: false,
                        contentPadding: EdgeInsets.zero,
                      ),
                      onChanged: (value) {
                        widget.onCaptureUsed?.call();
                        widget.onQuickCaptureInputChanged?.call(value);
                      },
                    ),
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
    if (!mounted) return;
    if (_expanded) _focusNode.requestFocus();
  }

  @override
  Widget build(BuildContext context) {
    if (widget.onQuickCapture == null) return _buildDefaultButton(context);

    final collapsedWidth = AppActionTokens.captureFabSize;
    final availableWidth =
        MediaQuery.sizeOf(context).width - AppSpacing.pageHorizontal * 2;
    final expandedWidth = availableWidth
        .clamp(collapsedWidth, AppActionTokens.captureFabExpandedMaxWidth)
        .toDouble();

    return KeyedSubtree(
      key: widget.buttonKey,
      child: PopScope(
        canPop: !_expanded,
        onPopInvokedWithResult: (didPop, result) {
          if (!didPop && _expanded && !_submitting) {
            if (_voiceActive) {
              _toggleVoiceCapture();
            } else {
              _collapse();
            }
          }
        },
        child: TapRegion(
          onTapOutside: (_) => _handleTapOutside(),
          child: SingleMotionBuilder(
            motion: AppMotion.inlineSearchMotion(context),
            value: _expanded ? expandedWidth : collapsedWidth,
            builder: (context, animatedWidth, _) {
              final width =
                  animatedWidth.clamp(collapsedWidth, expandedWidth).toDouble();
              final span = expandedWidth - collapsedWidth;
              final progress = span == 0
                  ? 0.0
                  : ((width - collapsedWidth) / span)
                      .clamp(0.0, 1.0)
                      .toDouble();
              return _buildComposer(context, width, progress);
            },
          ),
        ),
      ),
    );
  }

  Widget _buildDefaultButton(BuildContext context) {
    return AppIconButton(
      key: widget.buttonKey,
      onPressed: widget.onPressed,
      tooltip: widget.tooltip,
      icon: AppIcons.plus,
      variant: AppActionVariant.primary,
      size: AppActionSize.lg,
      buttonSize: AppActionTokens.captureFabSize,
      iconSize: AppActionTokens.captureFabIconSize,
      semanticLabel: widget.semanticLabel ?? widget.tooltip,
      shadow: AppMotion.reduceExpensiveEffects(context)
          ? null
          : [
              BoxShadow(
                color: AppColors.of(context).primary.withValues(
                      alpha: AppActionTokens.captureFabShadowAlpha,
                    ),
                blurRadius: AppActionTokens.captureFabShadowBlurRadius,
                offset: AppActionTokens.captureFabShadowOffset,
              ),
            ],
    );
  }

  Widget _buildComposer(BuildContext context, double width, double progress) {
    final colors = AppColors.of(context);
    final primary = colors.primary;
    final surface = colors.surfaceRaised;
    final foreground = colors.textPrimary;
    final borderColor = colors.borderSubtle;
    final hasLongInput = _controller.text.contains('\n') ||
        _controller.text.length > CaptureTokens.quickAddExpandedInputThreshold;
    final shape = AppShapes.smoothRect(
      AppActionTokens.captureFabSize / 2 +
          ((hasLongInput ? AppSpacing.lg : AppActionTokens.captureFabSize / 2) -
                  AppActionTokens.captureFabSize / 2) *
              progress,
      side: BorderSide(
          color: borderColor.withValues(alpha: progress), width: progress),
    );
    final inputWidth = (width - 148).clamp(0.0, double.infinity).toDouble();

    // The recognised-due-date footer lives inside the capsule: the capsule grows
    // by the footer's height and the footer sits in the extra room at the bottom.
    return SingleMotionBuilder(
      motion: AppMotion.inlineSearchMotion(context),
      value: _expanded && widget.quickCaptureFooter != null ? 1 : 0,
      onAnimationStatusChanged: _clearExitedQuickCaptureFooter,
      child: widget.quickCaptureFooter ?? _retainedQuickCaptureFooter,
      builder: (context, footerProgress, footer) {
        final footerReveal = footer == null
            ? 0.0
            : footerProgress
                .clamp(AppMotion.hiddenProgress, AppMotion.visibleProgress)
                .toDouble();
        final footerExtra = _quickCaptureFooterHeight * footerReveal;
        return Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            SingleMotionBuilder(
              motion: AppMotion.inlineSearchMotion(context),
              value: _expanded && hasLongInput
                  ? CaptureTokens.quickAddMaxHeight
                  : AppActionTokens.captureFabSize.toDouble(),
              builder: (context, animatedHeight, _) => SizedBox(
                width: width,
                height: animatedHeight + footerExtra,
                child: DecoratedBox(
                  decoration: ShapeDecoration(
                    color: Color.lerp(primary, surface, progress),
                    shape: shape,
                    shadows: AppMotion.reduceExpensiveEffects(context)
                        ? const []
                        : BoxShadow.lerpList(
                            [
                              BoxShadow(
                                color: primary.withValues(
                                  alpha: AppActionTokens.captureFabShadowAlpha,
                                ),
                                blurRadius:
                                    AppActionTokens.captureFabShadowBlurRadius,
                                offset: AppActionTokens.captureFabShadowOffset,
                              ),
                            ],
                            AppShadows.surfaceCard(
                              Theme.of(context).brightness == Brightness.dark,
                            ),
                            progress,
                          ),
                  ),
                  child: Material(
                    color: Colors.transparent,
                    shape: shape,
                    clipBehavior: Clip.antiAlias,
                    child: Stack(
                      children: [
                        Positioned(
                          left: 4,
                          top: 4,
                          width: 48,
                          height: 48,
                          child: _expanded
                              ? IgnorePointer(
                                  ignoring: _submitting,
                                  child: AppMotionOpacityValue(
                                    value: progress,
                                    child: AppHeaderRoundMenuAction<
                                        _CaptureAttachmentAction>(
                                      icon: AppIcons.plus,
                                      tooltip: widget.attachmentTooltip,
                                      semanticLabel: widget.attachmentTooltip,
                                      requestFocus: false,
                                      placement:
                                          AppHeaderRoundMenuPlacement.above,
                                      sourceColor: colors.surface,
                                      sourceInset: 6,
                                      triggerBuilder: (context, onPressed) =>
                                          AppPressableSurface(
                                        onPressed: onPressed,
                                        tooltip: widget.attachmentTooltip,
                                        semanticLabel: widget.attachmentTooltip,
                                        backgroundColor: Colors.transparent,
                                        overlayColor: Colors.black
                                            .withValues(alpha: 0.08),
                                        customBorder: const CircleBorder(),
                                        constraints:
                                            const BoxConstraints.tightFor(
                                          width: 48,
                                          height: 48,
                                        ),
                                        child: Center(
                                          child: DecoratedBox(
                                            decoration: BoxDecoration(
                                              color: colors.surface,
                                              shape: BoxShape.circle,
                                            ),
                                            child: SizedBox.square(
                                              dimension: 36,
                                              child: Icon(
                                                AppIcons.plus,
                                                size: 22,
                                                color: colors.textSecondary,
                                              ),
                                            ),
                                          ),
                                        ),
                                      ),
                                      items: [
                                        AppHeaderRoundMenuActionItem(
                                          value: _CaptureAttachmentAction.photo,
                                          label: widget.photoCaptureLabel,
                                          icon: AppIcons.camera_alt_outlined,
                                        ),
                                        AppHeaderRoundMenuActionItem(
                                          value:
                                              _CaptureAttachmentAction.gallery,
                                          label: widget.galleryCaptureLabel,
                                          icon: AppIcons.image_outlined,
                                        ),
                                      ],
                                      onSelected: _selectAttachment,
                                    ),
                                  ),
                                )
                              : AppPressableSurface(
                                  onPressed:
                                      _submitting ? null : _toggleExpanded,
                                  tooltip: widget.tooltip,
                                  semanticLabel:
                                      widget.semanticLabel ?? widget.tooltip,
                                  backgroundColor: Colors.transparent,
                                  overlayColor:
                                      Colors.black.withValues(alpha: 0.08),
                                  customBorder: const CircleBorder(),
                                  constraints: const BoxConstraints.tightFor(
                                    width: 48,
                                    height: 48,
                                  ),
                                  child: Icon(
                                    AppIcons.plus,
                                    size: AppActionTokens.captureFabIconSize,
                                    color: Color.lerp(
                                      colors.primaryForeground,
                                      colors.textSecondary,
                                      progress,
                                    ),
                                  ),
                                ),
                        ),
                        if (_expanded && inputWidth > 0)
                          Positioned(
                            left: AppActionTokens.captureFabSize,
                            width: hasLongInput
                                ? (width - AppActionTokens.captureFabSize - 8)
                                    .clamp(0.0, double.infinity)
                                    .toDouble()
                                : inputWidth,
                            top: hasLongInput ? AppSpacing.sm : 0,
                            bottom: footerExtra +
                                (hasLongInput
                                    ? AppActionTokens.iconBtnSizeSm +
                                        AppSpacing.md
                                    : 0),
                            child: Align(
                              alignment: hasLongInput
                                  ? Alignment.topLeft
                                  : Alignment.centerLeft,
                              child: TextField(
                                controller: _controller,
                                focusNode: _focusNode,
                                onChanged: (value) {
                                  widget.onCaptureUsed?.call();
                                  widget.onQuickCaptureInputChanged
                                      ?.call(value);
                                },
                                minLines: hasLongInput ? 1 : null,
                                maxLines: hasLongInput
                                    ? CaptureTokens.quickAddTextMaxLines
                                    : 1,
                                keyboardType: hasLongInput
                                    ? TextInputType.multiline
                                    : TextInputType.text,
                                textAlignVertical: hasLongInput
                                    ? TextAlignVertical.top
                                    : TextAlignVertical.center,
                                textInputAction: hasLongInput
                                    ? TextInputAction.newline
                                    : TextInputAction.done,
                                onSubmitted: hasLongInput
                                    ? null
                                    : (_) => _submitQuickCapture(),
                                style: AppTypography.bodyLarge.copyWith(
                                  color: foreground,
                                ),
                                decoration: InputDecoration(
                                  hintText: widget.quickCaptureHint ?? '记下一件事…',
                                  hintStyle: AppTypography.bodyLarge.copyWith(
                                    color: colors.textTertiary,
                                  ),
                                  filled: false,
                                  border: InputBorder.none,
                                  enabledBorder: InputBorder.none,
                                  focusedBorder: InputBorder.none,
                                  disabledBorder: InputBorder.none,
                                  contentPadding: EdgeInsets.zero,
                                  isDense: true,
                                ),
                              ),
                            ),
                          ),
                        if (_expanded && hasLongInput)
                          Positioned(
                            right: 92,
                            bottom: AppSpacing.sm + footerExtra,
                            width: 40,
                            height: 40,
                            child: AppMotionOpacityValue(
                              value: progress,
                              child: AppIconButton(
                                icon: AppIcons.maximize,
                                tooltip: widget.quickCaptureExpandTooltip,
                                semanticLabel: widget.quickCaptureExpandTooltip,
                                onPressed: _submitting
                                    ? null
                                    : () => AppLog.fireAndReport(
                                          _openExpandedEditor(),
                                          module: 'capture',
                                          operation: 'open expanded editor',
                                        ),
                                variant: AppActionVariant.tertiary,
                                size: AppActionSize.sm,
                                shape: AppIconButtonShape.circle,
                                buttonSize: 40,
                                iconSize: 18,
                                iconColor: colors.textSecondary,
                                shadowEnabled: false,
                              ),
                            ),
                          ),
                        Positioned(
                          right: 48,
                          top: hasLongInput ? null : 8,
                          bottom:
                              hasLongInput ? AppSpacing.sm + footerExtra : null,
                          width: 40,
                          height: 40,
                          child: IgnorePointer(
                            ignoring: !_expanded || _submitting,
                            child: AppMotionOpacityValue(
                              value: progress,
                              child: AppIconButton(
                                icon: widget.voiceIsListening
                                    ? AppIcons.stop_circle
                                    : AppIcons.mic_none_outlined,
                                tooltip: widget.voiceIsStarting
                                    ? widget.voiceCaptureCancelTooltip
                                    : widget.voiceIsListening
                                        ? widget.voiceCaptureStopTooltip
                                        : widget.voiceCaptureTooltip,
                                semanticLabel: widget.voiceIsStarting
                                    ? widget.voiceCaptureCancelTooltip
                                    : widget.voiceIsListening
                                        ? widget.voiceCaptureStopTooltip
                                        : widget.voiceCaptureTooltip,
                                onPressed: _expanded &&
                                        !_submitting &&
                                        widget.onVoiceTap != null
                                    ? _toggleVoiceCapture
                                    : null,
                                variant: _voiceActive
                                    ? AppActionVariant.primary
                                    : AppActionVariant.tertiary,
                                size: AppActionSize.sm,
                                shape: AppIconButtonShape.circle,
                                buttonSize: 40,
                                iconSize: 20,
                                iconColor: _voiceActive
                                    ? colors.primaryForeground
                                    : colors.textSecondary,
                                iconWidget: widget.voiceIsStarting
                                    ? CupertinoActivityIndicator(
                                        radius: 9,
                                        color: colors.primaryForeground,
                                      )
                                    : null,
                                shadowEnabled: false,
                              ),
                            ),
                          ),
                        ),
                        Positioned(
                          right: 4,
                          top: hasLongInput ? null : 8,
                          bottom:
                              hasLongInput ? AppSpacing.sm + footerExtra : null,
                          width: 40,
                          height: 40,
                          child: IgnorePointer(
                            ignoring: !_expanded ||
                                _voiceActive ||
                                _controller.text.trim().isEmpty,
                            child: AppMotionOpacityValue(
                              value: progress,
                              child: AppIconButton(
                                icon:
                                    _showSaved ? AppIcons.check : AppIcons.send,
                                tooltip: widget.quickCaptureSubmitTooltip ??
                                    widget.tooltip,
                                semanticLabel:
                                    widget.quickCaptureSubmitTooltip ??
                                        widget.tooltip,
                                onPressed: _expanded &&
                                        !_submitting &&
                                        !_voiceActive &&
                                        _controller.text.trim().isNotEmpty
                                    ? _submitQuickCapture
                                    : null,
                                variant: AppActionVariant.primary,
                                size: AppActionSize.sm,
                                shape: AppIconButtonShape.circle,
                                buttonSize: 40,
                                iconSize: 20,
                                iconWidget: _submitting
                                    ? CupertinoActivityIndicator(
                                        radius: 9,
                                        color: colors.primaryForeground,
                                      )
                                    : null,
                                shadowEnabled: false,
                              ),
                            ),
                          ),
                        ),
                        if (footer != null)
                          Positioned(
                            left: AppActionTokens.captureFabSize,
                            right: 8,
                            bottom: 2,
                            height: _quickCaptureFooterHeight - 4,
                            child: IgnorePointer(
                              ignoring: footerReveal < 0.98,
                              child: AppMotionOpacityValue(
                                value: AppMotion.revealOpacity(footerReveal),
                                child: footer,
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}

enum _CaptureAttachmentAction { photo, gallery }
