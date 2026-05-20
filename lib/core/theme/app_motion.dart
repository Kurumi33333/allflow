import 'package:flutter/material.dart';

abstract final class AppMotion {
  const AppMotion._();

  static const Duration fast = Duration(milliseconds: 200);
  static const Duration normal = Duration(milliseconds: 250);
  static const Duration checkComplete = Duration(milliseconds: 500);
  static const Duration taskEnter = Duration(milliseconds: 450);
  static const Duration taskExit = Duration(milliseconds: 400);

  static const Curve enter = Curves.easeOutCubic;
  static const Curve emphasized = Curves.easeOutBack;
  static const Curve standard = Curves.easeInOut;
}
