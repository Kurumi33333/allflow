import 'package:flutter/material.dart';

abstract final class AppTypography {
  const AppTypography._();

  static const TextStyle headlineLarge = TextStyle(
    fontSize: 32,
    fontWeight: FontWeight.bold,
    letterSpacing: -1,
  );

  static const TextStyle headlineMedium = TextStyle(
    fontSize: 24,
    fontWeight: FontWeight.bold,
    letterSpacing: -0.5,
  );

  static const TextStyle titleLarge = TextStyle(
    fontSize: 18,
    fontWeight: FontWeight.bold,
  );

  static const TextStyle titleMedium = TextStyle(
    fontSize: 16,
    fontWeight: FontWeight.bold,
  );

  static const TextStyle bodyLarge = TextStyle(
    fontSize: 16,
    letterSpacing: 0.5,
  );

  static const TextStyle bodyMedium = TextStyle(
    fontSize: 14,
    letterSpacing: 0.25,
  );

  static const TextStyle bodySmall = TextStyle(
    fontSize: 13,
    height: 1.3,
  );

  static const TextStyle caption = TextStyle(fontSize: 11);

  static const TextStyle button = TextStyle(
    fontSize: 16,
    fontWeight: FontWeight.bold,
  );

  // Component semantic
  static const TextStyle pageTitle = headlineMedium;
  static const TextStyle sectionTitle = titleLarge;
  static const TextStyle cardTitle = titleMedium;
  static const TextStyle meta = bodySmall;
  static const TextStyle chipText = TextStyle(
    fontSize: 11,
    fontWeight: FontWeight.bold,
  );
  static const TextStyle helperText = caption;
}
