import 'package:allflow/shared/widgets/app_stacked_task_list.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('stacked task row rebuilds when the app theme changes',
      (tester) async {
    const rowSurfaceKey = ValueKey('stacked-task-row-surface');
    const lightSurface = Color(0xFFFAF9F6);

    Widget buildApp({required bool dark}) {
      return MaterialApp(
        theme: ThemeData(
          brightness: dark ? Brightness.dark : Brightness.light,
          scaffoldBackgroundColor: dark ? Colors.black : lightSurface,
        ),
        home: Scaffold(
          body: CustomScrollView(
            slivers: [
              AppStackedTaskSliver<String>(
                key: const ValueKey('theme-switch-stack'),
                items: const ['stacked-task'],
                itemKey: (item) => item,
                builder: (context, item) => ColoredBox(
                  key: rowSurfaceKey,
                  color: Theme.of(context).scaffoldBackgroundColor,
                  child: SizedBox(height: 64, child: Text(item)),
                ),
              ),
            ],
          ),
        ),
      );
    }

    await tester.pumpWidget(buildApp(dark: true));
    await tester.pumpAndSettle();
    expect(tester.widget<ColoredBox>(find.byKey(rowSurfaceKey)).color,
        Colors.black);

    await tester.pumpWidget(buildApp(dark: false));
    await tester.pumpAndSettle();
    expect(tester.widget<ColoredBox>(find.byKey(rowSurfaceKey)).color,
        lightSurface);
  });
}
