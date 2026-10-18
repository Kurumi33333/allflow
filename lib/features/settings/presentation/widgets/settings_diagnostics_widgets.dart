import 'package:allflow/core/theme/app_action_tokens.dart';
import 'package:allflow/core/formatters/date_formatters.dart';
import 'package:allflow/core/l10n/context_l10n.dart';
import 'package:allflow/core/theme/app_colors.dart';
import 'package:allflow/core/theme/app_radius.dart';
import 'package:allflow/core/theme/app_shapes.dart';
import 'package:allflow/core/theme/app_spacing.dart';
import 'package:allflow/core/theme/app_typography.dart';
import 'package:allflow/shared/widgets/actions/app_button.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

String formatSettingsDiagnosticsTime(BuildContext context, DateTime value) {
  final locale = Localizations.localeOf(context);
  if (locale.languageCode == 'zh') return formatTaskListTime(value);
  return DateFormat.yMMMd(locale.toString()).add_jm().format(value);
}

class SettingsDiagnosticsRow extends StatelessWidget {
  const SettingsDiagnosticsRow({
    super.key,
    required this.label,
    required this.value,
    required this.healthy,
    this.grouped = false,
    this.expandedValue = false,
  });

  final String label;
  final String value;
  final bool healthy;
  final bool grouped;
  final bool expandedValue;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final valueColor = healthy
        ? grouped
            ? (isDark ? AppColors.darkTextSecondary : AppColors.textSecondary)
            : AppColors.of(context).primary
        : (isDark ? AppColors.darkError : AppColors.error);

    return Container(
      constraints: const BoxConstraints(
        minHeight: AppActionTokens.settingsRowHeight,
      ),
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.cardPadding,
        vertical: AppSpacing.sm,
      ),
      decoration: grouped
          ? null
          : ShapeDecoration(
              color:
                  isDark ? AppColors.darkSurfaceSecondary : AppColors.surface,
              shape: AppShapes.smoothRect(AppRadius.sm),
            ),
      child: expandedValue
          ? Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: AppTypography.cardTitle.copyWith(
                    color: isDark
                        ? AppColors.darkTextPrimary
                        : AppColors.textPrimary,
                  ),
                ),
                const SizedBox(height: AppSpacing.xs),
                SelectableText(
                  value,
                  style: AppTypography.label.copyWith(
                    color: valueColor,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            )
          : Row(
              children: [
                Expanded(
                  child: Text(
                    label,
                    style: AppTypography.cardTitle.copyWith(
                      color: isDark
                          ? AppColors.darkTextPrimary
                          : AppColors.textPrimary,
                    ),
                  ),
                ),
                const SizedBox(width: AppSpacing.sm),
                Flexible(
                  child: Text(
                    value,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    textAlign: TextAlign.end,
                    style: AppTypography.meta.copyWith(
                      color: valueColor,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
    );
  }
}

class SettingsDiagnosticsLoading extends StatelessWidget {
  const SettingsDiagnosticsLoading({super.key});

  @override
  Widget build(BuildContext context) {
    return const SizedBox(
      height: AppActionTokens.settingsRowHeight,
      child: Center(child: CupertinoActivityIndicator()),
    );
  }
}

class SettingsDiagnosticsGuidance extends StatelessWidget {
  const SettingsDiagnosticsGuidance({
    super.key,
    required this.title,
    required this.message,
  });

  final String title;
  final String message;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final titleColor =
        isDark ? AppColors.darkTextPrimary : AppColors.textPrimary;
    final messageColor =
        isDark ? AppColors.darkTextSecondary : AppColors.textSecondary;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.cardPadding),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: AppTypography.cardTitle.copyWith(color: titleColor),
          ),
          const SizedBox(height: AppSpacing.xs),
          Text(
            message,
            style: AppTypography.bodyMedium.copyWith(color: messageColor),
          ),
        ],
      ),
    );
  }
}

class SettingsDiagnosticsError extends StatelessWidget {
  const SettingsDiagnosticsError({
    super.key,
    required this.message,
    required this.onRefresh,
  });

  final String message;
  final VoidCallback onRefresh;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          message,
          style: AppTypography.bodyMedium.copyWith(color: AppColors.error),
        ),
        const SizedBox(height: AppSpacing.sm),
        AppButton(
          label: context.l10n.settingsDiagnosticsReadAgain,
          variant: AppActionVariant.secondary,
          size: AppActionSize.md,
          onPressed: onRefresh,
        ),
      ],
    );
  }
}
