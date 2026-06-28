import 'package:allflow/core/theme/app_icons.dart';
import 'package:allflow/core/theme/app_action_tokens.dart';
import 'package:allflow/core/theme/app_colors.dart';
import 'package:allflow/core/theme/app_icon_tokens.dart';
import 'package:allflow/core/theme/app_spacing.dart';
import 'package:flutter/material.dart';

abstract final class AppTaskCategoryTokens {
  static const badgeBgAlphaLight = 0.12;
  static const badgeBgAlphaDark = 0.2;
  static const pickerIconBgAlphaLight = 0.1;
  static const pickerIconBgAlphaDark = 0.22;
  static const pickerIconSelectedBgAlphaLight = 0.16;
  static const pickerIconSelectedBgAlphaDark = 0.28;
  static const pickerIconBorderAlphaLight = 0.18;
  static const pickerIconBorderAlphaDark = 0.36;
  static const pickerIconSelectedBorderAlpha = 0.62;
  static const pickerColumnCount = 4;
  static const pickerIconSize = AppActionTokens.iconBtnSizeLg;
  static const pickerIconGlyphSize = AppIconTokens.iconSizeMd;
  static const pickerSelectedBorderWidth = AppSpacing.micro;

  static const _fallbackKey = 'other';

  static const _colors = <String, int>{
    'study': 0xFF3B82F6,
    'work': 0xFF14B8A6,
    'life': 0xFFF97316,
    'health': 0xFF22C55E,
    'shopping': 0xFFEC4899,
    'travel': 0xFF06B6D4,
    'finance': 0xFFEAB308,
    _fallbackKey: 0xFF64748B,
  };

  static Color color(String? categoryKey) {
    return Color(_colors[_normalize(categoryKey)] ?? _colors[_fallbackKey]!);
  }

  static String colorHex(String? categoryKey) {
    final value = _colors[_normalize(categoryKey)] ?? _colors[_fallbackKey]!;
    return '#${value.toRadixString(16).padLeft(8, '0').substring(2).toUpperCase()}';
  }

  static IconData icon(String? categoryKey) {
    return switch (_normalize(categoryKey)) {
      'study' => AppIcons.school_outlined,
      'work' => AppIcons.category_work,
      'life' => AppIcons.category_life,
      'health' => AppIcons.category_health,
      'shopping' => AppIcons.category_shopping,
      'travel' => AppIcons.category_travel,
      'finance' => AppIcons.category_finance,
      _ => AppIcons.crop_square_rounded,
    };
  }

  static (Color, Color) badgeColors(BuildContext context, String? categoryKey) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final foreground = color(categoryKey);
    return (
      foreground.withValues(
        alpha: isDark ? badgeBgAlphaDark : badgeBgAlphaLight,
      ),
      foreground,
    );
  }

  static Color pickerIconBackground(
    BuildContext context,
    String? categoryKey, {
    required bool selected,
  }) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final foreground = color(categoryKey);
    if (selected) {
      return foreground.withValues(
        alpha: isDark
            ? pickerIconSelectedBgAlphaDark
            : pickerIconSelectedBgAlphaLight,
      );
    }
    if (isDark) {
      return foreground.withValues(alpha: pickerIconBgAlphaDark);
    }
    return AppColors.card;
  }

  static Color pickerIconForeground(String? categoryKey) {
    return color(categoryKey);
  }

  static Color pickerIconBorder(
    BuildContext context,
    String? categoryKey, {
    required bool selected,
  }) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final foreground = color(categoryKey);
    return foreground.withValues(
      alpha: selected
          ? pickerIconSelectedBorderAlpha
          : (isDark ? pickerIconBorderAlphaDark : pickerIconBorderAlphaLight),
    );
  }

  static double pickerOptionWidthFor(double maxWidth) {
    final totalSpacing = AppSpacing.md3 * (pickerColumnCount - 1);
    return (maxWidth - totalSpacing) / pickerColumnCount;
  }

  static String _normalize(String? categoryKey) {
    final value = categoryKey?.trim().toLowerCase();
    if (value == null || value.isEmpty) return _fallbackKey;
    return value;
  }
}
