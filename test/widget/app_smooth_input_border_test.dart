import 'dart:ui' as ui;

import 'package:allflow/core/theme/app_radius.dart';
import 'package:allflow/core/theme/app_shapes.dart';
import 'package:allflow/core/theme/app_spacing.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('smooth input border leaves the floating label gap unpainted', () async {
    final recorder = ui.PictureRecorder();
    final canvas = Canvas(recorder);
    final border = AppShapes.smoothInputBorder(
      AppRadius.input,
      side: const BorderSide(color: Colors.black, width: 2),
    );

    border.paint(
      canvas,
      const Rect.fromLTWH(0, 0, 160, 64),
      gapStart: AppSpacing.xl,
      gapExtent: AppSpacing.xl,
      gapPercentage: 1,
      textDirection: TextDirection.ltr,
    );

    final image = await recorder.endRecording().toImage(160, 64);
    final bytes = await image.toByteData(format: ui.ImageByteFormat.rawRgba);
    final alphaAtLabelGap = bytes!.getUint8((1 * 160 + 48) * 4 + 3);

    expect(alphaAtLabelGap, 0);
  });
}
