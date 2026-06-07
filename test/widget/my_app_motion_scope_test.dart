import 'package:allflow/core/providers/shared_preferences_provider.dart';
import 'package:allflow/core/providers/sync_provider.dart';
import 'package:allflow/core/theme/app_motion.dart';
import 'package:allflow/features/settings/presentation/providers/settings_provider.dart';
import 'package:allflow/main.dart' as app;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  testWidgets('reduce motion setting updates UI before global motion scope',
      (tester) async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    final router = GoRouter(
      routes: [
        GoRoute(
          path: '/',
          builder: (context, state) => const _MotionScopeHarness(),
        ),
      ],
    );

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          sharedPreferencesProvider.overrideWithValue(prefs),
          syncBootstrapProvider.overrideWithValue(null),
        ],
        child: app.MyApp(routerConfig: router),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('setting:false'), findsOneWidget);
    expect(find.text('scope:false'), findsOneWidget);

    await tester.tap(find.text('toggle'));
    await tester.pump();

    expect(find.text('setting:true'), findsOneWidget);
    expect(find.text('scope:false'), findsOneWidget);

    await tester.pump(AppMotion.fast);

    expect(find.text('setting:true'), findsOneWidget);
    expect(find.text('scope:true'), findsOneWidget);
  });
}

class _MotionScopeHarness extends ConsumerWidget {
  const _MotionScopeHarness();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final setting =
        ref.watch(settingsProvider.select((state) => state.reduceMotion));
    final scope = AppMotionScope.maybeOf(context)?.reduceMotion ?? false;

    return Column(
      children: [
        Text('setting:$setting'),
        Text('scope:$scope'),
        TextButton(
          onPressed: () =>
              ref.read(settingsProvider.notifier).setReduceMotion(!setting),
          child: const Text('toggle'),
        ),
      ],
    );
  }
}
