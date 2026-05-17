import 'dart:io';
import 'package:flutter/material.dart';
import 'package:allflow/core/theme/app_colors.dart';
import 'package:allflow/core/theme/app_radius.dart';
import 'package:allflow/core/theme/app_spacing.dart';
import 'package:allflow/core/theme/app_typography.dart';

class OcrPreviewPage extends StatefulWidget {
  const OcrPreviewPage(
      {super.key, required this.imagePath, required this.ocrText});

  final String imagePath;
  final String ocrText;

  @override
  State<OcrPreviewPage> createState() => _OcrPreviewPageState();
}

class _OcrPreviewPageState extends State<OcrPreviewPage> {
  late final TextEditingController _textController;

  @override
  void initState() {
    super.initState();
    _textController = TextEditingController(text: widget.ocrText);
  }

  @override
  void dispose() {
    _textController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Scaffold(
      backgroundColor:
          isDark ? AppColors.darkSurface : AppColors.surface,
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.pageHorizontal),
          children: [
            const SizedBox(height: AppSpacing.pageTop),
            Row(
              children: [
                IconButton(
                  icon: Icon(Icons.arrow_back_ios_new,
                      size: 20,
                      color: isDark
                          ? AppColors.darkTextPrimary
                          : AppColors.textPrimary),
                  onPressed: () => Navigator.of(context).pop(),
                ),
                const Spacer(),
                Text('OCR 文本预览',
                    style: AppTypography.navTitle.copyWith(
                      color: isDark
                          ? AppColors.darkTextPrimary
                          : AppColors.textPrimary,
                    )),
                const Spacer(),
                TextButton(
                  onPressed: () {
                    Navigator.of(context)
                        .pop(_textController.text);
                  },
                  child: Text(
                    '使用文本',
                    style: TextStyle(
                      color: isDark
                          ? AppColors.darkPrimary
                          : AppColors.primary,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.sectionGap),
            ClipRRect(
              borderRadius: BorderRadius.circular(AppRadius.card),
              child: Image.file(
                File(widget.imagePath),
                height: 200,
                width: double.infinity,
                fit: BoxFit.cover,
                errorBuilder: (_, __, ___) => Container(
                  height: 200,
                  decoration: BoxDecoration(
                    color: isDark
                        ? AppColors.darkSurfaceSecondary
                        : AppColors.surfaceSecondary,
                    borderRadius:
                        BorderRadius.circular(AppRadius.card),
                  ),
                  child: Center(
                    child: Icon(Icons.image_not_supported_outlined,
                        size: 48,
                        color: isDark
                            ? AppColors.darkTextTertiary
                            : AppColors.textTertiary),
                  ),
                ),
              ),
            ),
            const SizedBox(height: AppSpacing.sectionGap),
            Text('识别结果',
                style: AppTypography.sectionTitle.copyWith(
                  color: isDark
                      ? AppColors.darkTextPrimary
                      : AppColors.textPrimary,
                )),
            const SizedBox(height: AppSpacing.sm),
            Text('你可以编辑以下文本，然后发送给 AI 解析。',
                style: AppTypography.meta.copyWith(
                  color: isDark
                      ? AppColors.darkTextTertiary
                      : AppColors.textTertiary,
                )),
            const SizedBox(height: AppSpacing.md),
            Container(
              decoration: BoxDecoration(
                color: isDark
                    ? AppColors.darkSurfaceRaised
                    : Colors.white,
                borderRadius: BorderRadius.circular(AppRadius.card),
                border: Border.all(
                  color: isDark
                      ? AppColors.darkBorder
                      : AppColors.border.withValues(alpha: 0.7),
                ),
                boxShadow: isDark
                    ? null
                    : [
                        BoxShadow(
                          color: const Color(0xFF1F1F26)
                              .withValues(alpha: 0.06),
                          blurRadius: 24,
                          offset: const Offset(0, 8),
                        ),
                      ],
              ),
              child: TextField(
                controller: _textController,
                maxLines: 12,
                style: AppTypography.bodyLarge.copyWith(
                  height: 1.6,
                  color: isDark
                      ? AppColors.darkTextPrimary
                      : AppColors.textPrimary,
                ),
                decoration: InputDecoration(
                  contentPadding: const EdgeInsets.all(AppSpacing.md),
                  border: InputBorder.none,
                  enabledBorder: InputBorder.none,
                  focusedBorder: InputBorder.none,
                  filled: false,
                  hintText: 'OCR 识别的文本将显示在这里...',
                  hintStyle: AppTypography.bodyLarge.copyWith(
                    color: isDark
                        ? AppColors.darkTextTertiary
                        : AppColors.textTertiary,
                  ),
                ),
              ),
            ),
            const SizedBox(height: AppSpacing.sectionGap),
            SizedBox(
              width: double.infinity,
              height: 52,
              child: ElevatedButton.icon(
                onPressed: () {
                  Navigator.of(context)
                      .pop(_textController.text);
                },
                icon: const Icon(Icons.auto_awesome, size: 20),
                label: Text('发送给 AI 解析',
                    style: AppTypography.button
                        .copyWith(color: Colors.white)),
                style: ElevatedButton.styleFrom(
                  backgroundColor:
                      isDark ? AppColors.darkPrimary : AppColors.primary,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                      borderRadius:
                          BorderRadius.circular(AppRadius.pill)),
                  elevation: 0,
                ),
              ),
            ),
            const SizedBox(height: 40),
          ],
        ),
      ),
    );
  }
}
