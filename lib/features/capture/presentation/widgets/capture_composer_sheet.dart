import 'package:allflow/core/theme/app_action_tokens.dart';
import 'package:allflow/core/theme/app_radius.dart';
import 'package:allflow/core/theme/app_colors.dart';
import 'package:allflow/core/theme/app_spacing.dart';
import 'package:allflow/core/theme/app_typography.dart';
import 'package:allflow/shared/widgets/actions/app_button.dart';
import 'package:flutter/material.dart';

class CaptureComposerSheet extends StatefulWidget {
  const CaptureComposerSheet({
    super.key,
    required this.title,
    required this.hint,
    required this.isDark,
    required this.confirmLabel,
  });

  final String title;
  final String hint;
  final bool isDark;
  final String confirmLabel;

  @override
  State<CaptureComposerSheet> createState() => _CaptureComposerSheetState();
}

class _CaptureComposerSheetState extends State<CaptureComposerSheet> {
  late final TextEditingController _controller;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(
        bottom: MediaQuery.of(context).viewInsets.bottom,
        left: AppSpacing.lg,
        right: AppSpacing.lg,
        top: AppSpacing.lg,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 40,
            height: 4,
            decoration: BoxDecoration(
              color: widget.isDark ? AppColors.darkBorder : AppColors.border,
              borderRadius: BorderRadius.circular(AppRadius.sm),
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          Text(
            widget.title,
            style: AppTypography.sectionTitle.copyWith(
              color: widget.isDark
                  ? AppColors.darkTextPrimary
                  : AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          TextField(
            controller: _controller,
            autofocus: true,
            maxLines: 6,
            minLines: 3,
            decoration: InputDecoration(hintText: widget.hint),
          ),
          const SizedBox(height: AppSpacing.md),
          AppButton(
            label: widget.confirmLabel,
            size: AppActionSize.lg,
            onPressed: () {
              Navigator.of(context).maybePop(_controller.text.trim());
            },
          ),
          const SizedBox(height: AppSpacing.lg),
        ],
      ),
    );
  }
}
