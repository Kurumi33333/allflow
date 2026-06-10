import 'package:allflow/core/theme/app_colors.dart';
import 'package:allflow/core/theme/app_shapes.dart';
import 'package:allflow/core/theme/app_spacing.dart';
import 'package:allflow/core/theme/app_typography.dart';
import 'package:flutter/material.dart';
import 'package:allflow/core/theme/app_icon_tokens.dart';
import 'package:allflow/core/theme/app_icons.dart';
import 'package:allflow/features/capture/presentation/widgets/capture_round_icon_action.dart';
import 'capture_tokens.dart';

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
    required this.onVoiceTap,
    required this.onSubmit,
    this.voiceEnabled = true,
    this.voiceUnavailableMessage = '语音输入不可用',
    this.focusNode,
  });

  final bool isDark;
  final String hintText;
  final String submitText;
  final String emptyMessage;
  final TextEditingController controller;
  final ValueChanged<String> onInputChanged;
  final String recognitionHint;
  final bool hasRecognizedDueAt;
  final VoidCallback onVoiceTap;
  final VoidCallback onSubmit;
  final bool voiceEnabled;
  final String voiceUnavailableMessage;
  final FocusNode? focusNode;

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
    final backgroundColor =
        isDark ? AppColors.darkSurfaceRaised : AppColors.surfaceRaised;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Container(
          height: CaptureTokens.quickAddHeight,
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md3),
          decoration: ShapeDecoration(
            color: backgroundColor,
            shape: AppShapes.smoothRect(
              CaptureTokens.quickAddRadius,
            ),
          ),
          child: Row(
            children: [
              Icon(
                AppIcons.bolt_outlined,
                color: isDark
                    ? AppColors.darkTextTertiary
                    : AppColors.textTertiary,
                size: AppIconTokens.smPlus,
              ),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: TextField(
                  key: const Key('captureQuickAddTextField'),
                  controller: widget.controller,
                  focusNode: widget.focusNode,
                  autofocus: true,
                  onChanged: widget.onInputChanged,
                  decoration: InputDecoration(
                    hintText: widget.hintText,
                    hintStyle: AppTypography.bodyLarge.copyWith(
                      color: isDark
                          ? AppColors.darkTextTertiary
                          : AppColors.textTertiary,
                    ),
                    border: InputBorder.none,
                    enabledBorder: InputBorder.none,
                    focusedBorder: InputBorder.none,
                    filled: false,
                    contentPadding: EdgeInsets.zero,
                    isDense: true,
                  ),
                  style: AppTypography.bodyLarge.copyWith(
                    color: isDark
                        ? AppColors.darkTextPrimary
                        : AppColors.textPrimary,
                  ),
                ),
              ),
              const SizedBox(width: AppSpacing.sm),
              CaptureRoundIconAction(
                key: const Key('captureQuickAddVoiceButton'),
                tooltip: widget.voiceEnabled
                    ? '语音输入'
                    : widget.voiceUnavailableMessage,
                icon: AppIcons.mic_none_outlined,
                onPressed: widget.voiceEnabled ? widget.onVoiceTap : null,
              ),
              const SizedBox(width: CaptureTokens.quickAddActionGapCompact),
              CaptureRoundIconAction(
                key: const Key('captureQuickAddSubmitButton'),
                tooltip: '提交任务',
                icon: AppIcons.arrow_upward,
                onPressed: _canSubmit ? widget.onSubmit : null,
              ),
            ],
          ),
        ),
        if (widget.recognitionHint.trim().isNotEmpty) ...[
          const SizedBox(height: AppSpacing.xs2),
          Text(
            widget.recognitionHint,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: AppTypography.caption.copyWith(
              color: widget.hasRecognizedDueAt
                  ? AppColors.primary
                  : (isDark
                      ? AppColors.darkTextTertiary
                      : AppColors.textTertiary),
            ),
          ),
        ],
      ],
    );
  }
}
