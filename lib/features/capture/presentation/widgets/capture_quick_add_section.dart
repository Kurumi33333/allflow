import 'package:allflow/core/theme/app_colors.dart';
import 'package:allflow/core/theme/app_action_tokens.dart';
import 'package:allflow/core/theme/app_shapes.dart';
import 'package:allflow/core/theme/app_spacing.dart';
import 'package:allflow/core/theme/app_typography.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:allflow/core/theme/app_icons.dart';
import 'package:allflow/l10n/app_localizations.dart';
import 'package:allflow/shared/widgets/app_motion_text_pulse.dart';
import 'package:allflow/features/capture/presentation/services/capture_input_sanitizer.dart';
import 'package:allflow/features/capture/presentation/services/capture_speech_controller.dart';
import 'package:allflow/features/capture/presentation/widgets/capture_round_icon_action.dart';
import 'package:allflow/shared/widgets/actions/app_header_round_menu_action.dart';
import 'package:allflow/shared/widgets/actions/app_pressable_surface.dart';
import 'capture_tokens.dart';

enum _CaptureAttachmentAction { photo, gallery }

class CaptureQuickAddSection extends StatefulWidget {
  const CaptureQuickAddSection({
    super.key,
    required this.isDark,
    required this.hintText,
    required this.submitText,
    required this.emptyMessage,
    required this.controller,
    required this.onInputChanged,
    required this.recognitionHint,
    required this.hasRecognizedDueAt,
    this.recognizedDueAtLabel,
    this.onRecognizedDueAtTap,
    this.voiceState = CaptureVoiceState.idle,
    required this.onVoiceTap,
    required this.onSubmit,
    this.voiceEnabled = true,
    this.voiceUnavailableMessage = '语音输入不可用',
    this.focusNode,
    this.onPhotoTap,
    this.onGalleryTap,
    this.photoText = '拍照',
    this.galleryText = '相册',
  });

  final bool isDark;
  final String hintText;
  final String submitText;
  final String emptyMessage;
  final TextEditingController controller;
  final ValueChanged<String> onInputChanged;
  final String recognitionHint;
  final bool hasRecognizedDueAt;
  final String? recognizedDueAtLabel;
  final VoidCallback? onRecognizedDueAtTap;
  final CaptureVoiceState voiceState;
  final VoidCallback onVoiceTap;
  final VoidCallback onSubmit;
  final bool voiceEnabled;
  final String voiceUnavailableMessage;
  final FocusNode? focusNode;
  final VoidCallback? onPhotoTap;
  final VoidCallback? onGalleryTap;
  final String photoText;
  final String galleryText;

  @override
  State<CaptureQuickAddSection> createState() => _CaptureQuickAddSectionState();
}

class _CaptureQuickAddSectionState extends State<CaptureQuickAddSection> {
  bool get _canSubmit => widget.controller.text.trim().isNotEmpty;

  @override
  void initState() {
    super.initState();
    widget.controller.addListener(_handleControllerChanged);
  }

  @override
  void didUpdateWidget(covariant CaptureQuickAddSection oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.controller != widget.controller) {
      oldWidget.controller.removeListener(_handleControllerChanged);
      widget.controller.addListener(_handleControllerChanged);
    }
  }

  @override
  void dispose() {
    widget.controller.removeListener(_handleControllerChanged);
    super.dispose();
  }

  void _handleControllerChanged() {
    if (!mounted) return;
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final isDark = widget.isDark;
    final isVoiceActive = widget.voiceState != CaptureVoiceState.idle;
    final isVoiceStarting = widget.voiceState == CaptureVoiceState.starting;
    final l10n = AppLocalizations.of(context);
    final backgroundColor =
        isDark ? AppColors.darkSurfaceRaised : AppColors.surfaceRaised;
    final voiceTooltip = !widget.voiceEnabled
        ? widget.voiceUnavailableMessage
        : switch (widget.voiceState) {
            CaptureVoiceState.idle => l10n?.captureVoiceStartTooltip ?? '语音输入',
            CaptureVoiceState.starting =>
              l10n?.captureVoiceCancelTooltip ?? '取消启动',
            CaptureVoiceState.listening =>
              l10n?.captureVoiceStopTooltip ?? '停止语音输入',
          };
    final inputText = widget.controller.text.trim();
    final useExpandedInput = inputText.contains('\n') ||
        inputText.length > CaptureTokens.quickAddExpandedInputThreshold;
    final textField = _CaptureQuickAddTextField(
      controller: widget.controller,
      focusNode: widget.focusNode,
      hintText: widget.hintText,
      isDark: isDark,
      onInputChanged: widget.onInputChanged,
    );
    final voiceButton = CaptureRoundIconAction(
      key: const Key('captureQuickAddVoiceButton'),
      tooltip: voiceTooltip,
      icon: widget.voiceState == CaptureVoiceState.listening
          ? AppIcons.stop_circle
          : AppIcons.mic_none_outlined,
      iconWidget: isVoiceStarting
          ? CupertinoActivityIndicator(
              radius: 9,
              color: Theme.of(context).colorScheme.onPrimary,
            )
          : null,
      semanticLabel: isVoiceActive ? voiceTooltip : null,
      selected: isVoiceActive,
      onPressed: widget.voiceEnabled ? widget.onVoiceTap : null,
    );
    final submitButton = CaptureRoundIconAction(
      key: const Key('captureQuickAddSubmitButton'),
      tooltip: '提交任务',
      icon: AppIcons.send,
      selected: _canSubmit,
      onPressed: _canSubmit ? widget.onSubmit : null,
    );
    final attachmentButton = AppHeaderRoundMenuAction<_CaptureAttachmentAction>(
      key: const Key('captureQuickAddAttachmentButton'),
      icon: AppIcons.plus,
      tooltip: '添加附件',
      requestFocus: false,
      placement: AppHeaderRoundMenuPlacement.above,
      items: [
        AppHeaderRoundMenuActionItem(
          value: _CaptureAttachmentAction.photo,
          label: widget.photoText,
          icon: AppIcons.camera_alt_outlined,
        ),
        AppHeaderRoundMenuActionItem(
          value: _CaptureAttachmentAction.gallery,
          label: widget.galleryText,
          icon: AppIcons.image_outlined,
        ),
      ],
      onSelected: (action) {
        switch (action) {
          case _CaptureAttachmentAction.photo:
            widget.onPhotoTap?.call();
            break;
          case _CaptureAttachmentAction.gallery:
            widget.onGalleryTap?.call();
            break;
        }
      },
    );
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Container(
          constraints: const BoxConstraints(
            minHeight: CaptureTokens.quickAddHeight,
            maxHeight: CaptureTokens.quickAddMaxHeight,
          ),
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md3),
          decoration: ShapeDecoration(
            color: backgroundColor,
            shape: AppShapes.smoothRect(
              CaptureTokens.quickAddRadius,
            ),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              SizedBox(
                height: useExpandedInput ? null : CaptureTokens.quickAddHeight,
                child: Row(
                  crossAxisAlignment: useExpandedInput
                      ? CrossAxisAlignment.start
                      : CrossAxisAlignment.center,
                  children: [
                    Padding(
                      padding: EdgeInsets.only(
                        top: useExpandedInput ? AppSpacing.xs2 : 0,
                      ),
                      child: attachmentButton,
                    ),
                    const SizedBox(width: AppSpacing.sm),
                    Expanded(
                      child: ConstrainedBox(
                        constraints: BoxConstraints(
                          maxHeight: useExpandedInput
                              ? CaptureTokens.quickAddExpandedTextMaxHeight
                              : CaptureTokens.quickAddCompactTextMaxHeight,
                        ),
                        child: textField,
                      ),
                    ),
                    if (!useExpandedInput) ...[
                      const SizedBox(width: AppSpacing.sm),
                      voiceButton,
                      const SizedBox(
                        width: CaptureTokens.quickAddActionGapCompact,
                      ),
                      submitButton,
                    ],
                  ],
                ),
              ),
              if (useExpandedInput) ...[
                const SizedBox(height: AppSpacing.xs),
                Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    voiceButton,
                    const SizedBox(
                      width: CaptureTokens.quickAddActionGapCompact,
                    ),
                    submitButton,
                  ],
                ),
              ],
            ],
          ),
        ),
        if (widget.recognizedDueAtLabel != null) ...[
          const SizedBox(height: AppSpacing.xs2),
          Padding(
            padding: const EdgeInsets.only(
              left: AppSpacing.md3 +
                  AppActionTokens.iconBtnSizeMd +
                  AppSpacing.sm,
            ),
            child: Align(
              alignment: Alignment.centerLeft,
              child: CaptureRecognizedDueAtChip(
                key: const Key('captureRecognizedTimeButton'),
                label: widget.recognizedDueAtLabel!,
                onPressed: widget.onRecognizedDueAtTap,
              ),
            ),
          ),
        ] else if (widget.recognitionHint.trim().isNotEmpty) ...[
          const SizedBox(height: AppSpacing.xs2),
          Padding(
            padding: const EdgeInsets.only(
              left: AppSpacing.md3 +
                  AppActionTokens.iconBtnSizeMd +
                  AppSpacing.sm,
            ),
            child: isVoiceActive
                ? AppMotionTextPulse(
                    pulseKey: widget.voiceState,
                    child: Semantics(
                      liveRegion: true,
                      child: DecoratedBox(
                        decoration: BoxDecoration(
                          color: Theme.of(context)
                              .colorScheme
                              .primary
                              .withValues(alpha: 0.08),
                          borderRadius: AppShapes.smoothBorderRadius(
                            AppActionTokens.buttonRadius(AppActionSize.sm),
                          ),
                        ),
                        child: Padding(
                          padding: const EdgeInsets.symmetric(
                            horizontal: AppSpacing.sm,
                            vertical: AppSpacing.xs2,
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              DecoratedBox(
                                decoration: BoxDecoration(
                                  color: Theme.of(context).colorScheme.primary,
                                  shape: BoxShape.circle,
                                ),
                                child: const SizedBox.square(dimension: 6),
                              ),
                              const SizedBox(width: AppSpacing.xs),
                              Flexible(
                                child: Text(
                                  widget.recognitionHint,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: AppTypography.caption.copyWith(
                                    color:
                                        Theme.of(context).colorScheme.primary,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  )
                : Text(
                    widget.recognitionHint,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppTypography.caption.copyWith(
                      color: widget.hasRecognizedDueAt
                          ? AppColors.of(context).primary
                          : (isDark
                              ? AppColors.darkTextTertiary
                              : AppColors.textTertiary),
                    ),
                  ),
          ),
        ],
      ],
    );
  }
}

class CaptureRecognizedDueAtChip extends StatelessWidget {
  const CaptureRecognizedDueAtChip({
    super.key,
    required this.label,
    this.onPressed,
    this.backgroundColor,
  });

  final String label;
  final VoidCallback? onPressed;

  /// Give the chip its own surface where it floats over page content
  /// (nothing pads the list away from it without a soft keyboard).
  final Color? backgroundColor;

  @override
  Widget build(BuildContext context) {
    return AppPressableSurface(
      onPressed: onPressed,
      tooltip: '修改提醒时间',
      semanticLabel: '提醒时间 $label',
      constraints: const BoxConstraints(minHeight: 40),
      widthFactor: 1,
      backgroundColor: backgroundColor ?? Colors.transparent,
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.xs,
        vertical: AppSpacing.xs2,
      ),
      borderRadius: AppShapes.smoothBorderRadius(
        AppActionTokens.buttonRadius(AppActionSize.sm),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            AppIcons.calendar_today_outlined,
            size: 16,
            color: Theme.of(context).colorScheme.onSurfaceVariant,
          ),
          const SizedBox(width: AppSpacing.xs),
          Text(
            label,
            style: AppTypography.caption.copyWith(
              color: Theme.of(context).colorScheme.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }
}

class _CaptureQuickAddTextField extends StatelessWidget {
  const _CaptureQuickAddTextField({
    required this.controller,
    required this.focusNode,
    required this.hintText,
    required this.isDark,
    required this.onInputChanged,
  });

  final TextEditingController controller;
  final FocusNode? focusNode;
  final String hintText;
  final bool isDark;
  final ValueChanged<String> onInputChanged;

  @override
  Widget build(BuildContext context) {
    return TextField(
      key: const Key('captureQuickAddTextField'),
      controller: controller,
      focusNode: focusNode,
      autofocus: false,
      onChanged: onInputChanged,
      keyboardType: TextInputType.multiline,
      textInputAction: TextInputAction.newline,
      textAlignVertical: TextAlignVertical.center,
      minLines: 1,
      maxLines: null,
      maxLength: CaptureTokens.quickAddMaxInputLength,
      inputFormatters: [
        captureInputSanitizingFormatter(),
        LengthLimitingTextInputFormatter(
          CaptureTokens.quickAddMaxInputLength,
        ),
      ],
      decoration: InputDecoration(
        hintText: hintText,
        counterText: '',
        hintStyle: AppTypography.bodyLarge.copyWith(
          color: isDark ? AppColors.darkTextTertiary : AppColors.textTertiary,
        ),
        border: InputBorder.none,
        enabledBorder: InputBorder.none,
        focusedBorder: InputBorder.none,
        filled: false,
        contentPadding: EdgeInsets.zero,
        isDense: true,
      ),
      style: AppTypography.bodyLarge.copyWith(
        color: isDark ? AppColors.darkTextPrimary : AppColors.textPrimary,
      ),
    );
  }
}
