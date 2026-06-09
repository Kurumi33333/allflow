import 'package:allflow/core/theme/app_action_tokens.dart';
import 'package:allflow/core/theme/app_colors.dart';
import 'package:allflow/core/theme/app_icons.dart';
import 'package:allflow/core/theme/app_motion.dart';
import 'package:allflow/core/theme/app_shapes.dart';
import 'package:allflow/core/theme/app_spacing.dart';
import 'package:allflow/core/theme/app_typography.dart';
import 'package:allflow/shared/widgets/actions/app_icon_button.dart';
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
        if (value) _renderField = true;
      });
      widget.onActiveChanged?.call(value);
    }
    if (!value || !focus) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      _focusNode.requestFocus();
    });
  }

  void _handleChanged(String value) {
    widget.onQueryChanged(value);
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
      value: _active ? AppMotion.visibleProgress : AppMotion.hiddenProgress,
      builder: (context, progress, child) {
        final clamped = progress
            .clamp(AppMotion.hiddenProgress, AppMotion.visibleProgress)
            .toDouble();
        final maxFieldWidth =
            expandedWidth - AppActionTokens.inlineSearchCollapsedWidth;
        final gap = AppActionTokens.inlineSearchFieldGap * clamped;
        final fieldWidth =
            (maxFieldWidth - AppActionTokens.inlineSearchFieldGap) * clamped;
        final width =
            AppActionTokens.inlineSearchCollapsedWidth + gap + fieldWidth;

        if (!_active && _renderField && clamped <= AppMotion.hiddenProgress) {
          WidgetsBinding.instance.addPostFrameCallback((_) {
            if (!mounted || _active || !_renderField) return;
            setState(() => _renderField = false);
          });
        }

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
                    child: Opacity(
                      opacity: clamped,
                      child: _renderField
                          ? _InlineSearchField(
                              controller: _controller,
                              focusNode: _focusNode,
                              hintText: widget.hintText,
                              textColor: textColor,
                              hintColor: hintColor,
                              fieldColor: fieldColor,
                              lineColor: lineColor,
                              onChanged: _handleChanged,
                            )
                          : const SizedBox.shrink(),
                    ),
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

class _InlineSearchField extends StatelessWidget {
  const _InlineSearchField({
    required this.controller,
    required this.focusNode,
    required this.hintText,
    required this.textColor,
    required this.hintColor,
    required this.fieldColor,
    required this.lineColor,
    required this.onChanged,
  });

  final TextEditingController controller;
  final FocusNode focusNode;
  final String hintText;
  final Color textColor;
  final Color hintColor;
  final Color fieldColor;
  final Color lineColor;
  final ValueChanged<String> onChanged;

  @override
  Widget build(BuildContext context) {
    return ConstrainedBox(
      constraints: const BoxConstraints(
        minWidth: AppActionTokens.inlineSearchFieldMinWidth,
        minHeight: AppActionTokens.inlineSearchHeight,
      ),
      child: Material(
        key: AppInlineHeaderSearch.fieldShellKey,
        color: fieldColor,
        shape: AppShapes.smoothRect(
          AppActionTokens.inlineSearchFieldRadius,
          side: BorderSide(color: lineColor),
        ),
        clipBehavior: Clip.antiAlias,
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
            isDense: true,
            hintText: hintText,
            hintStyle: AppTypography.bodyMedium.copyWith(color: hintColor),
            contentPadding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.sm,
              vertical: AppSpacing.md3,
            ),
          ),
        ),
      ),
    );
  }
}
