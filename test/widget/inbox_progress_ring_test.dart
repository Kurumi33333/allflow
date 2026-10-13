import 'package:allflow/core/theme/app_colors.dart';
import 'package:allflow/core/theme/app_theme.dart';
import 'package:allflow/features/home/presentation/widgets/inbox_progress_ring.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('progress ring track repaints with the active theme',
      (tester) async {
    final lightPainter = await _readRingPainter(tester, AppTheme.light);
    await tester.pumpWidget(_ringPainterPreview(AppTheme.light, lightPainter));
    await expectLater(
      find.byKey(const ValueKey('progress-ring-track-preview')),
      matchesGoldenFile('goldens/inbox_progress_ring_light.png'),
    );

    await tester.pumpWidget(_progressRingApp(AppTheme.dark));
    await tester.pumpAndSettle();

    final darkContext = tester.element(find.byType(InboxProgressRing));
    final caption = tester.widget<Text>(find.text('2/4 已完成'));
    final darkPainter = tester
        .widget<CustomPaint>(
          find.descendant(
            of: find.byType(InboxProgressRing),
            matching: find.byType(CustomPaint),
          ),
        )
        .painter!;

    expect(caption.style?.color, AppColors.of(darkContext).textSecondary);
    expect(caption.style?.color, AppColors.darkTextSecondary);
    expect(darkPainter.shouldRepaint(lightPainter), isTrue);

    await tester.pumpWidget(_ringPainterPreview(AppTheme.dark, darkPainter));
    await expectLater(
      find.byKey(const ValueKey('progress-ring-track-preview')),
      matchesGoldenFile('goldens/inbox_progress_ring_dark.png'),
    );
  });
}

Future<CustomPainter> _readRingPainter(
  WidgetTester tester,
  ThemeData theme,
) async {
  await tester.pumpWidget(_progressRingApp(theme));
  await tester.pumpAndSettle();
  return tester
      .widget<CustomPaint>(
        find.descendant(
          of: find.byType(InboxProgressRing),
          matching: find.byType(CustomPaint),
        ),
      )
      .painter!;
}

Widget _progressRingApp(ThemeData theme) {
  return MaterialApp(
    theme: theme,
    home: const Scaffold(
      body: Center(
        child: InboxProgressRing(
          done: 2,
          total: 4,
          progress: 0,
          size: 144,
        ),
      ),
    ),
  );
}

Widget _ringPainterPreview(ThemeData theme, CustomPainter painter) {
  return MaterialApp(
    theme: theme,
    home: Scaffold(
      body: Center(
        child: RepaintBoundary(
          key: const ValueKey('progress-ring-track-preview'),
          child: CustomPaint(
            size: const Size.square(144),
            painter: painter,
          ),
        ),
      ),
    ),
  );
}
