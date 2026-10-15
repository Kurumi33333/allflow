import 'dart:async';

import 'package:allflow/core/theme/app_action_tokens.dart';
import 'package:allflow/core/theme/app_colors.dart';
import 'package:allflow/core/theme/app_icons.dart';
import 'package:allflow/core/theme/app_motion.dart';
import 'package:allflow/core/theme/app_radius.dart';
import 'package:allflow/core/theme/app_shapes.dart';
import 'package:allflow/core/theme/app_spacing.dart';
import 'package:allflow/shared/widgets/actions/app_icon_button.dart';
import 'package:allflow/shared/widgets/actions/app_header_round_menu_action.dart';
import 'package:allflow/shared/widgets/actions/app_pressable_surface.dart';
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

    _focusNode.unfocus();
    setState(() => _submitting = true);
    final saved = await widget.onQuickCapture!(text);
    if (!mounted) return;
    setState(() => _submitting = false);
    if (!saved) {
      _focusNode.requestFocus();
      return;
    }

    unawaited(HapticFeedback.selectionClick());
    _clearController();
    setState(() => _showSaved = true);
    _successTimer = Timer(AppMotion.fast, _collapse);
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
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final primary = AppColors.of(context).primary;
    final surface =
        isDark ? AppColors.darkSurfaceRaised : AppColors.surfaceRaised;
    final foreground =
        isDark ? AppColors.darkTextPrimary : AppColors.textPrimary;
    final borderColor = isDark ? AppColors.darkBorder : AppColors.borderSubtle;
    final shape = AppShapes.smoothRect(
      AppActionTokens.captureFabSize / 2 +
          (AppRadius.button - AppActionTokens.captureFabSize / 2) * progress,
      side: BorderSide(
          color: borderColor.withValues(alpha: progress), width: progress),
    );
    final inputWidth = (width - 148).clamp(0.0, double.infinity).toDouble();

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        SizedBox(
          width: width,
          height: AppActionTokens.captureFabSize,
          child: DecoratedBox(
            decoration: ShapeDecoration(
              color: Color.lerp(primary, surface, progress),
              shape: shape,
              shadows: AppMotion.reduceExpensiveEffects(context)
                  ? const []
                  : [
                      BoxShadow(
                        color: primary.withValues(
                          alpha: AppActionTokens.captureFabShadowAlpha *
                              (1 - progress * 0.55),
                        ),
                        blurRadius: AppActionTokens.captureFabShadowBlurRadius,
                        offset: AppActionTokens.captureFabShadowOffset,
                      ),
                    ],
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
                            child: Opacity(
                              opacity: progress,
                              child: AppHeaderRoundMenuAction<
                                  _CaptureAttachmentAction>(
                                icon: AppIcons.plus,
                                tooltip: widget.attachmentTooltip,
                                semanticLabel: widget.attachmentTooltip,
                                requestFocus: false,
                                placement: AppHeaderRoundMenuPlacement.above,
                                triggerBuilder: (context, onPressed) =>
                                    AppPressableSurface(
                                  onPressed: onPressed,
                                  tooltip: widget.attachmentTooltip,
                                  semanticLabel: widget.attachmentTooltip,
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
                                    color: isDark
                                        ? AppColors.darkTextSecondary
                                        : AppColors.textSecondary,
                                  ),
                                ),
                                items: [
                                  AppHeaderRoundMenuActionItem(
                                    value: _CaptureAttachmentAction.photo,
                                    label: widget.photoCaptureLabel,
                                    icon: AppIcons.camera_alt_outlined,
                                  ),
                                  AppHeaderRoundMenuActionItem(
                                    value: _CaptureAttachmentAction.gallery,
                                    label: widget.galleryCaptureLabel,
                                    icon: AppIcons.image_outlined,
                                  ),
                                ],
                                onSelected: _selectAttachment,
                              ),
                            ),
                          )
                        : AppPressableSurface(
                            onPressed: _submitting ? null : _toggleExpanded,
                            tooltip: widget.tooltip,
                            semanticLabel:
                                widget.semanticLabel ?? widget.tooltip,
                            backgroundColor: Colors.transparent,
                            overlayColor: Colors.black.withValues(alpha: 0.08),
                            customBorder: const CircleBorder(),
                            constraints: const BoxConstraints.tightFor(
                              width: 48,
                              height: 48,
                            ),
                            child: Icon(
                              AppIcons.plus,
                              size: AppActionTokens.captureFabIconSize,
                              color: Color.lerp(
                                Colors.white,
                                isDark
                                    ? AppColors.darkTextSecondary
                                    : AppColors.textSecondary,
                                progress,
                              ),
                            ),
                          ),
                  ),
                  if (_expanded && inputWidth > 0)
                    Positioned(
                      left: AppActionTokens.captureFabSize,
                      width: inputWidth,
                      top: 0,
                      bottom: 0,
                      child: Center(
                        child: SizedBox(
                          height: 48,
                          child: TextField(
                            controller: _controller,
                            focusNode: _focusNode,
                            onChanged: widget.onQuickCaptureInputChanged,
                            maxLines: 1,
                            textAlignVertical: const TextAlignVertical(y: -0.8),
                            textInputAction: TextInputAction.done,
                            onSubmitted: (_) => _submitQuickCapture(),
                            style: TextStyle(color: foreground, fontSize: 15),
                            decoration: InputDecoration(
                              hintText: widget.quickCaptureHint ?? '记下一件事…',
                              hintStyle: TextStyle(
                                color: isDark
                                    ? AppColors.darkTextTertiary
                                    : AppColors.textTertiary,
                              ),
                              filled: false,
                              border: InputBorder.none,
                              enabledBorder: InputBorder.none,
                              focusedBorder: InputBorder.none,
                              disabledBorder: InputBorder.none,
                              contentPadding: EdgeInsets.zero,
                            ),
                          ),
                        ),
                      ),
                    ),
                  Positioned(
                    right: 48,
                    top: 8,
                    width: 40,
                    height: 40,
                    child: IgnorePointer(
                      ignoring: !_expanded || _submitting,
                      child: Opacity(
                        opacity: progress,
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
                              ? Colors.white
                              : isDark
                                  ? AppColors.darkTextSecondary
                                  : AppColors.textSecondary,
                          iconWidget: widget.voiceIsStarting
                              ? const SizedBox.square(
                                  dimension: 18,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                    color: Colors.white,
                                  ),
                                )
                              : null,
                          shadowEnabled: false,
                        ),
                      ),
                    ),
                  ),
                  Positioned(
                    right: 4,
                    top: 8,
                    width: 40,
                    height: 40,
                    child: IgnorePointer(
                      ignoring: !_expanded ||
                          _voiceActive ||
                          _controller.text.trim().isEmpty,
                      child: Opacity(
                        opacity: progress,
                        child: AppIconButton(
                          icon: _showSaved ? AppIcons.check : AppIcons.send,
                          tooltip: widget.quickCaptureSubmitTooltip ??
                              widget.tooltip,
                          semanticLabel: widget.quickCaptureSubmitTooltip ??
                              widget.tooltip,
                          onPressed: _expanded &&
                                  !_submitting &&
                                  !_voiceActive &&
                                  _controller.text.trim().isNotEmpty
                              ? _submitQuickCapture
                              : null,
                          variant: AppActionVariant.primary,
                          size: AppActionSize.sm,
                          shape: AppIconButtonShape.roundedRect,
                          buttonSize: 40,
                          iconSize: 20,
                          iconWidget: _submitting
                              ? const SizedBox.square(
                                  dimension: 18,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                    color: Colors.white,
                                  ),
                                )
                              : null,
                          shadowEnabled: false,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
        SingleMotionBuilder(
          motion: AppMotion.inlineSearchMotion(context),
          value: _expanded && widget.quickCaptureFooter != null ? 1 : 0,
          onAnimationStatusChanged: _clearExitedQuickCaptureFooter,
          child: widget.quickCaptureFooter ?? _retainedQuickCaptureFooter,
          builder: (context, footerProgress, child) {
            final reveal = footerProgress
                .clamp(AppMotion.hiddenProgress, AppMotion.visibleProgress)
                .toDouble();
            if (child == null) return const SizedBox.shrink();

            return IgnorePointer(
              ignoring: reveal < 0.98,
              child: SizedBox(
                width: width,
                child: ClipRect(
                  child: Align(
                    alignment: Alignment.topLeft,
                    heightFactor: reveal,
                    child: Opacity(
                      opacity: AppMotion.revealOpacity(reveal),
                      child: Padding(
                        padding: const EdgeInsets.only(
                          left: AppActionTokens.captureFabSize,
                          top: AppSpacing.xs2,
                        ),
                        child: child,
                      ),
                    ),
                  ),
                ),
              ),
            );
          },
        ),
      ],
    );
  }
}

enum _CaptureAttachmentAction { photo, gallery }
