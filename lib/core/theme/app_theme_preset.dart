import 'package:flutter/material.dart';

enum AppThemePreset {
  blue(
    id: 'blue',
    label: '默认蓝',
    seedColor: Color(0xFF007AFF),
    lightPrimary: Color(0xFF007AFF),
    lightPrimaryLight: Color(0xFFE8F2FF),
    darkPrimary: Color(0xFF64B5F6),
    darkPrimaryLight: Color(0xFF1D2D4A),
  ),
  pink(
    id: 'pink',
    label: '粉色',
    seedColor: Color(0xFFFF4F9A),
    lightPrimary: Color(0xFFE83E8C),
    lightPrimaryLight: Color(0xFFFFE8F3),
    darkPrimary: Color(0xFFFF8FC2),
    darkPrimaryLight: Color(0xFF472235),
  ),
  cyan(
    id: 'cyan',
    label: '青色',
    seedColor: Color(0xFF00A7C8),
    lightPrimary: Color(0xFF0097B2),
    lightPrimaryLight: Color(0xFFE2F8FC),
    darkPrimary: Color(0xFF63D6EA),
    darkPrimaryLight: Color(0xFF163842),
  ),
  lavender(
    id: 'lavender',
    label: '淡紫色',
    seedColor: Color(0xFF8D7CF6),
    lightPrimary: Color(0xFF7867E8),
    lightPrimaryLight: Color(0xFFF0EDFF),
    darkPrimary: Color(0xFFB8AEFF),
    darkPrimaryLight: Color(0xFF302B56),
  ),
  purple(
    id: 'purple',
    label: '紫色',
    seedColor: Color(0xFF9C27B0),
    lightPrimary: Color(0xFF8E24AA),
    lightPrimaryLight: Color(0xFFF6E7FA),
    darkPrimary: Color(0xFFD68BEA),
    darkPrimaryLight: Color(0xFF3B2144),
  ),
  mint(
    id: 'mint',
    label: '薄荷',
    seedColor: Color(0xFF00BFA5),
    lightPrimary: Color(0xFF00A88F),
    lightPrimaryLight: Color(0xFFE1F8F4),
    darkPrimary: Color(0xFF66E0D0),
    darkPrimaryLight: Color(0xFF173D38),
  ),
  green(
    id: 'green',
    label: '绿色',
    seedColor: Color(0xFF34C759),
    lightPrimary: Color(0xFF2EAD4F),
    lightPrimaryLight: Color(0xFFEAF8EF),
    darkPrimary: Color(0xFF7DDE93),
    darkPrimaryLight: Color(0xFF173726),
  ),
  orange(
    id: 'orange',
    label: '橙色',
    seedColor: Color(0xFFFF9500),
    lightPrimary: Color(0xFFE57E00),
    lightPrimaryLight: Color(0xFFFFF1DC),
    darkPrimary: Color(0xFFFFB65C),
    darkPrimaryLight: Color(0xFF3B2B14),
  ),
  rose(
    id: 'rose',
    label: '玫瑰',
    seedColor: Color(0xFFFF5A5F),
    lightPrimary: Color(0xFFE64B50),
    lightPrimaryLight: Color(0xFFFFE8EA),
    darkPrimary: Color(0xFFFF9A9D),
    darkPrimaryLight: Color(0xFF4A2427),
  ),
  indigo(
    id: 'indigo',
    label: '靛蓝',
    seedColor: Color(0xFF4F63D9),
    lightPrimary: Color(0xFF4657C8),
    lightPrimaryLight: Color(0xFFE9ECFF),
    darkPrimary: Color(0xFF98A6FF),
    darkPrimaryLight: Color(0xFF252B55),
  ),
  shadcn(
    id: 'shadcn',
    label: 'Shadcn 黑白',
    seedColor: Color(0xFF18181B),
    lightPrimary: Color(0xFF18181B),
    lightPrimaryLight: Color(0xFFF4F4F5),
    darkPrimary: Color(0xFFFAFAFA),
    darkPrimaryLight: Color(0xFF27272A),
  );

  const AppThemePreset({
    required this.id,
    required this.label,
    required this.seedColor,
    required this.lightPrimary,
    required this.lightPrimaryLight,
    required this.darkPrimary,
    required this.darkPrimaryLight,
  });

  final String id;
  final String label;
  final Color seedColor;
  final Color lightPrimary;
  final Color lightPrimaryLight;
  final Color darkPrimary;
  final Color darkPrimaryLight;

  Color primaryFor(Brightness brightness) {
    return brightness == Brightness.dark ? darkPrimary : lightPrimary;
  }

  Color primaryLightFor(Brightness brightness) {
    return brightness == Brightness.dark ? darkPrimaryLight : lightPrimaryLight;
  }

  bool get isShadcn => this == AppThemePreset.shadcn;

  static AppThemePreset byId(String? id) {
    for (final preset in values) {
      if (preset.id == id) return preset;
    }
    return AppThemePreset.blue;
  }
}
