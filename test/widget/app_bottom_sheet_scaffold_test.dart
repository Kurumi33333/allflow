import 'package:allflow/shared/widgets/actions/app_button.dart';
import 'package:allflow/shared/widgets/app_bottom_sheet_scaffold.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('modal sheet does not drive previous page secondary transition', (
    tester,
  ) async {
    await tester.pumpWidget(const MaterialApp(home: _RouteHarness()));

    await tester.tap(find.text('打开页面'));
    await tester.pumpAndSettle();
    expect(tester.getTopLeft(find.byKey(_ShiftedPage.pageKey)).dx, 0);

    await tester.tap(find.text('打开弹窗'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 120));
    expect(tester.getTopLeft(find.byKey(_ShiftedPage.pageKey)).dx, 0);

    await tester.pumpAndSettle();
    expect(tester.getTopLeft(find.byKey(_ShiftedPage.pageKey)).dx, 0);
    expect(find.byKey(const Key('test-bottom-sheet')), findsOneWidget);
  });
}

class _RouteHarness extends StatelessWidget {
  const _RouteHarness();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: AppButton(
          label: '打开页面',
          onPressed: () {
            Navigator.of(context).push(
              PageRouteBuilder<void>(
                pageBuilder: (context, animation, secondaryAnimation) {
                  return const _ShiftedPage();
                },
                transitionsBuilder: (
                  context,
                  animation,
                  secondaryAnimation,
                  child,
                ) {
                  return Transform.translate(
                    offset: Offset(
                      -_ShiftedPage.secondaryShiftDistance *
                          secondaryAnimation.value,
                      0,
                    ),
                    child: child,
                  );
                },
              ),
            );
          },
        ),
      ),
    );
  }
}

class _ShiftedPage extends StatelessWidget {
  const _ShiftedPage();

  static const pageKey = Key('secondary-shift-page');
  static const secondaryShiftDistance = 120.0;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      key: pageKey,
      body: Center(
        child: AppButton(
          label: '打开弹窗',
          onPressed: () {
            showAppBottomSheet<void>(
              context: context,
              builder: (context) {
                return const AppBottomSheetScaffold(
                  height: 220,
                  child: Center(
                    child: Text(
                      '重复任务',
                      key: Key('test-bottom-sheet'),
                    ),
                  ),
                );
              },
            );
          },
        ),
      ),
    );
  }
}
