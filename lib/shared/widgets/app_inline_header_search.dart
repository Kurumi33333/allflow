import 'dart:async';

import 'package:allflow/core/theme/app_action_tokens.dart';
import 'package:allflow/core/theme/app_colors.dart';
import 'package:allflow/core/theme/app_icons.dart';
import 'package:allflow/core/theme/app_motion.dart';
import 'package:allflow/core/theme/app_shapes.dart';
import 'package:allflow/core/theme/app_spacing.dart';
import 'package:allflow/core/theme/app_typography.dart';
import 'package:allflow/shared/widgets/actions/app_icon_button.dart';
import 'package:allflow/shared/widgets/actions/app_pressable_surface.dart';
import 'package:flutter/material.dart';
import 'package:motor/motor.dart';

class AppInlineHeaderSearch extends StatefulWidget {
  const AppInlineHeaderSearch({
    super.key,
    required this.query,
    required this.hintText,
    required this.tooltip,
    required this.onQueryChanged,
    this.semanticLabel,
    this.onActiveChanged,
  });

  static const motionKey = Key('app-inline-header-search-motion');
  static const fieldShellKey = Key('app-inline-header-search-field-shell');
  static const hintKey = Key('app-inline-header-search-hint');
  static const clearKey = Key('app-inline-header-search-clear');

  final String query;
  final String hintText;
  final String tooltip;
  final ValueChanged<String> onQueryChanged;
  final String? semanticLabel;
  final ValueChanged<bool>? onActiveChanged;

  @override
  State<AppInlineHeaderSearch> createState() => _AppInlineHeaderSearchState();
}

class _AppInlineHeaderSearchState extends State<AppInlineHeaderSearch> {
  late final TextEditingController _controller;
  late final FocusNode _focusNode;
  Timer? _debounceTimer;
  var _active = false;
  var _renderField = false;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(text: widget.query);
    _focusNode = FocusNode()..addListener(_handleFocusChanged);
    _active = widget.query.trim().isNotEmpty;
    _renderField = _active;
  }

  @override
  void didUpdateWidget(covariant AppInlineHeaderSearch oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.query != _controller.text) {
      _controller.value = TextEditingValue(
        text: widget.query,
        selection: TextSelection.collapsed(offset: widget.query.length),
      );
    }
    if (widget.query.trim().isNotEmpty && !_active) {
      _setActive(true, focus: false);
    }
  }

  @override
  void dispose() {
    _debounceTimer?.cancel();
    _focusNode
      ..removeListener(_handleFocusChanged)
      ..dispose();
    _controller.dispose();
    super.dispose();
  }

  void _handleFocusChanged() {
    if (_focusNode.hasFocus || _controller.text.trim().isNotEmpty) return;
    _setActive(false, focus: false);
  }

  void _handleTapOutside() {
    _focusNode.unfocus();
    if (_controller.text.trim().isEmpty) {
      _setActive(false, focus: false);
    }
  }

  void _activate() {
    _setActive(true);
  }

  void _setActive(bool value, {bool focus = true}) {
    if (_active != value) {
      setState(() {
        _active = value;
        if (value) {
          _renderField = true;
        }
      });
      widget.onActiveChanged?.call(value);
    }
    if (!value || !focus) return;
    _requestFocusAfterFrame();
  }

  void _requestFocusAfterFrame() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || !_active) return;
      _focusNode.requestFocus();
    });
  }

  void _handleMotionStatus(AnimationStatus status) {
    final settled = status == AnimationStatus.completed ||
        status == AnimationStatus.dismissed;
    if (!settled || !mounted) return;

    if (_active) return;

    if (_renderField) {
      setState(() => _renderField = false);
    }
  }

  void _handleCleared() {
    _debounceTimer?.cancel();
    _controller.clear();
    widget.onQueryChanged('');
  }

  void _handleChanged(String value) {
    _debounceTimer?.cancel();
    _debounceTimer = Timer(AppActionTokens.inlineSearchDebounce, () {
      if (!mounted) return;
      widget.onQueryChanged(value);
    });
  }

  @override
  Widget build(BuildContext context) {
    final availableWidth =
        MediaQuery.sizeOf(context).width - (AppSpacing.pageHorizontal * 2);
    final maxWidth = availableWidth < AppActionTokens.inlineSearchCollapsedWidth
        ? AppActionTokens.inlineSearchCollapsedWidth
        : availableWidth;
    final expandedWidth = AppActionTokens.inlineSearchExpandedWidth
        .clamp(AppActionTokens.inlineSearchCollapsedWidth, maxWidth)
        .toDouble();
    final expandedFieldWidth = (expandedWidth -
            AppActionTokens.inlineSearchCollapsedWidth -
            AppActionTokens.inlineSearchFieldGap)
        .clamp(AppMotion.hiddenProgress, double.infinity)
        .toDouble();
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final textColor =
        isDark ? AppColors.darkTextPrimary : AppColors.textPrimary;
    final lineColor = isDark ? AppColors.darkBorder : AppColors.border;
    final fieldColor =
        isDark ? AppColors.darkSurfaceSecondary : AppColors.surfaceSecondary;
    final hintColor =
        isDark ? AppColors.darkTextTertiary : AppColors.textTertiary;

    return SingleMotionBuilder(
      key: AppInlineHeaderSearch.motionKey,
      motion: AppMotion.inlineSearchMotion(context),
      value:
          _active ? expandedWidth : AppActionTokens.inlineSearchCollapsedWidth,
      onAnimationStatusChanged: _handleMotionStatus,
      child: _active
          ? _InlineSearchEditable(
              width: expandedFieldWidth,
              controller: _controller,
              focusNode: _focusNode,
              hintText: widget.hintText,
              textColor: textColor,
              clearColor: hintColor,
              onChanged: _handleChanged,
              onCleared: _handleCleared,
            )
          : const SizedBox.shrink(),
      builder: (context, animatedWidth, child) {
        final width = animatedWidth
            .clamp(AppActionTokens.inlineSearchCollapsedWidth, maxWidth)
            .toDouble();
        final span = expandedWidth - AppActionTokens.inlineSearchCollapsedWidth;
        final progress = span <= AppMotion.hiddenProgress
            ? AppMotion.hiddenProgress
            : (width - AppActionTokens.inlineSearchCollapsedWidth) / span;
        final clamped = progress
            .clamp(AppMotion.hiddenProgress, AppMotion.visibleProgress)
            .toDouble();
        final gap = AppActionTokens.inlineSearchFieldGap * clamped;
        final fieldWidth =
            (width - AppActionTokens.inlineSearchCollapsedWidth - gap)
                .clamp(AppMotion.hiddenProgress, double.infinity)
                .toDouble();

        return TapRegion(
          onTapOutside: (_) => _handleTapOutside(),
          child: SizedBox(
            width: width,
            height: AppActionTokens.inlineSearchHeight,
            child: Stack(
              clipBehavior: Clip.none,
              children: [
                Positioned(
                  right: AppSpacing.none,
                  top: AppSpacing.none,
                  bottom: AppSpacing.none,
                  width: fieldWidth,
                  child: ClipRect(
                    child: _renderField
                        ? _InlineSearchFieldShell(
                            contentWidth: expandedFieldWidth,
                            controller: _controller,
                            hintText: widget.hintText,
                            hintColor: hintColor,
                            fieldColor: fieldColor,
                            lineColor: lineColor,
                            progress: clamped,
                            editable: _active ? child : null,
                          )
                        : const SizedBox.shrink(),
                  ),
                ),
                Positioned(
                  right: fieldWidth + gap,
                  top: AppSpacing.none,
                  bottom: AppSpacing.none,
                  width: AppActionTokens.iconBtnSizeMd,
                  child: AppIconButton(
                    icon: AppIcons.search_outlined,
                    tooltip: widget.tooltip,
                    semanticLabel: widget.semanticLabel,
                    onPressed: _activate,
                    variant: AppActionVariant.secondary,
                    size: AppActionSize.md,
                    shape: AppIconButtonShape.circle,
                    buttonSize: AppActionTokens.iconBtnSizeMd,
                    iconSize: AppActionTokens.iconBtnIconSizeMd,
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _InlineSearchFieldShell extends StatelessWidget {
  const _InlineSearchFieldShell({
    required this.contentWidth,
    required this.controller,
    required this.hintText,
    required this.hintColor,
    required this.fieldColor,
    required this.lineColor,
    required this.progress,
    required this.editable,
  });

  final double contentWidth;
  final TextEditingController controller;
  final String hintText;
  final Color hintColor;
  final Color fieldColor;
  final Color lineColor;
  final double progress;
  final Widget? editable;

  @override
  Widget build(BuildContext context) {
    return Material(
      key: AppInlineHeaderSearch.fieldShellKey,
      color: fieldColor.withValues(alpha: fieldColor.a * progress),
      shape: AppShapes.smoothRect(
        AppActionTokens.inlineSearchFieldRadius,
        side: BorderSide(
          color: lineColor.withValues(alpha: lineColor.a * progress),
        ),
      ),
      clipBehavior: Clip.antiAlias,
      child: OverflowBox(
        alignment: Alignment.centerLeft,
        minWidth: contentWidth,
        maxWidth: contentWidth,
        minHeight: AppActionTokens.inlineSearchHeight,
        maxHeight: AppActionTokens.inlineSearchHeight,
        child: SizedBox(
          width: contentWidth,
          height: AppActionTokens.inlineSearchHeight,
          child: Stack(
            fit: StackFit.expand,
            children: [
              ValueListenableBuilder<TextEditingValue>(
                valueListenable: controller,
                builder: (context, value, child) {
                  if (value.text.isNotEmpty) return const SizedBox.shrink();
                  return child!;
                },
                child: Align(
                  alignment: Alignment.centerLeft,
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.sm,
                    ),
                    child: ExcludeSemantics(
                      child: Text(
                        key: AppInlineHeaderSearch.hintKey,
                        hintText,
                        maxLines: 1,
                        overflow: TextOverflow.clip,
                        style: AppTypography.bodyMedium.copyWith(
                          color: hintColor.withValues(
                            alpha: hintColor.a * progress,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
              if (editable != null) editable!,
            ],
          ),
        ),
      ),
    );
  }
}

class _InlineSearchEditable extends StatelessWidget {
  const _InlineSearchEditable({
    required this.width,
    required this.controller,
    required this.focusNode,
    required this.hintText,
    required this.textColor,
    required this.clearColor,
    required this.onChanged,
    required this.onCleared,
  });

  final double width;
  final TextEditingController controller;
  final FocusNode focusNode;
  final String hintText;
  final Color textColor;
  final Color clearColor;
  final ValueChanged<String> onChanged;
  final VoidCallback onCleared;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: width,
      height: AppActionTokens.inlineSearchHeight,
      child: TextField(
        controller: controller,
        focusNode: focusNode,
        onChanged: onChanged,
        maxLines: 1,
        textInputAction: TextInputAction.search,
        onSubmitted: (_) => focusNode.unfocus(),
        style: AppTypography.bodyMedium.copyWith(color: textColor),
        decoration: InputDecoration(
          border: InputBorder.none,
          enabledBorder: InputBorder.none,
          focusedBorder: InputBorder.none,
          filled: false,
          isDense: true,
          hintText: hintText,
          hintStyle: AppTypography.bodyMedium.copyWith(
            color: Colors.transparent,
          ),
          contentPadding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.sm,
            vertical: AppSpacing.md3,
          ),
          suffixIconConstraints: const BoxConstraints.tightFor(
            width: AppActionTokens.inlineSearchHeight,
            height: AppActionTokens.inlineSearchHeight,
          ),
          suffixIcon: ValueListenableBuilder<TextEditingValue>(
            valueListenable: controller,
            builder: (context, value, _) {
              if (value.text.isEmpty) return const SizedBox.shrink();
              return AppPressableSurface(
                key: AppInlineHeaderSearch.clearKey,
                onPressed: onCleared,
                semanticLabel:
                    MaterialLocalizations.of(context).deleteButtonTooltip,
                customBorder: const CircleBorder(),
                child: Icon(
                  AppIcons.close,
                  size: AppSpacing.md2,
                  color: clearColor,
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}
