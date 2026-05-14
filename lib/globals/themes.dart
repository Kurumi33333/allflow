import 'package:flutter/material.dart';
import 'package:nowa_runtime/nowa_runtime.dart';

@NowaGenerated()
final ThemeData lightTheme = ThemeData(
  useMaterial3: true,
  colorScheme: ColorScheme.fromSeed(
    seedColor: const Color(0xFF5D5FEF),
    brightness: Brightness.light,
    primary: const Color(0xFF5D5FEF),
    onPrimary: Colors.white,
    primaryContainer: const Color(0xFFF0EFFF),
    onPrimaryContainer: const Color(0xFF5D5FEF),
    secondary: const Color(0xFFCCC2DC),
    onSecondary: Colors.white,
    surface: Colors.white,
    onSurface: const Color(0xFF1C1B1F),
    error: const Color(0xFFB3261E),
  ),
  textTheme: const TextTheme(
    headlineLarge: TextStyle(
      fontSize: 32,
      fontWeight: FontWeight.bold,
      letterSpacing: -0.5,
      color: Color(0xFF1C1B1F),
    ),
    headlineMedium: TextStyle(
      fontSize: 24,
      fontWeight: FontWeight.bold,
      color: Color(0xFF1C1B1F),
    ),
    titleLarge: TextStyle(
      fontSize: 18,
      fontWeight: FontWeight.bold,
      color: Color(0xFF1C1B1F),
    ),
    bodyLarge: TextStyle(fontSize: 16, letterSpacing: 0.5),
    bodyMedium: TextStyle(fontSize: 14, letterSpacing: 0.25),
  ),
  cardTheme: CardThemeData(
    elevation: 0,
    color: Colors.white,
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(20),
      side: const BorderSide(color: Color(0xFFF0F0F0)),
    ),
  ),
  appBarTheme: const AppBarTheme(
    centerTitle: false,
    scrolledUnderElevation: 0,
    backgroundColor: Colors.white,
    elevation: 0,
    titleTextStyle: TextStyle(
      color: Color(0xFF1C1B1F),
      fontSize: 20,
      fontWeight: FontWeight.bold,
    ),
  ),
  navigationBarTheme: NavigationBarThemeData(
    backgroundColor: Colors.white,
    indicatorColor: const Color(0xFFF0EFFF),
    labelTextStyle: WidgetStateProperty.all(
      const TextStyle(fontSize: 12, fontWeight: FontWeight.w500),
    ),
  ),
);

@NowaGenerated()
final ThemeData darkTheme = ThemeData(
  useMaterial3: true,
  colorScheme: ColorScheme.fromSeed(
    seedColor: const Color(0xFF5D5FEF),
    brightness: Brightness.dark,
  ),
);
