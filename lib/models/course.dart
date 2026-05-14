import 'package:flutter/material.dart';

class Course {
  Course({
    required this.id,
    required this.name,
    required this.color,
    required this.activeTaskCount,
  });

  final String id;
  final String name;
  final Color color;
  final int activeTaskCount;
}
