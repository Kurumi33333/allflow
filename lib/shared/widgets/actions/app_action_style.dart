import 'package:flutter/material.dart';

class AppActionStyle {
  const AppActionStyle({
    required this.backgroundColor,
    required this.foregroundColor,
    this.borderSide,
    this.boxShadow,
    this.overlayColor,
  });

  final Color backgroundColor;
  final Color foregroundColor;
  final BorderSide? borderSide;
  final List<BoxShadow>? boxShadow;
  final Color? overlayColor;
}
