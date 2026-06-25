import 'package:allflow/core/theme/app_bottom_panel_tokens.dart';
import 'package:allflow/core/theme/app_radius.dart';
import 'package:allflow/shared/widgets/app_modal_bottom_panel.dart';
import 'package:figma_squircle/figma_squircle.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('barrier and fast downward swipe dismiss panel', (tester) async {
    await tester.pumpWidget(const MaterialApp(home: _PanelHarness()));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));

    await tester.drag(
      find.byKey(AppModalBottomPanel.dragHandleKey),
      const Offset(0, 20),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.text('dismissed:0'), findsOneWidget);

    await tester.fling(
      find.byKey(AppModalBottomPanel.dragHandleKey),
      const Offset(0, 80),
      AppBottomPanelTokens.dismissVelocity + 100,
    );
    await tester.pump();
    expect(find.text('dismissed:1'), findsOneWidget);
  });

  testWidgets('disabled dismissal ignores barrier tap', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: _PanelHarness(dismissEnabled: false),
      ),
    );
    await tester.pump(const Duration(milliseconds: 300));

    await tester.tapAt(const Offset(8, 8));
    await tester.pump();

    expect(find.text('dismissed:0'), findsOneWidget);
    expect(find.byKey(AppModalBottomPanel.surfaceKey), findsOneWidget);
  });

  testWidgets('system back dismisses visible panel', (tester) async {
    await tester.pumpWidget(const MaterialApp(home: _PanelHarness()));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));

    await tester.binding.handlePopRoute();
    await tester.pump();

    expect(find.text('dismissed:1'), findsOneWidget);
  });

  testWidgets('reduced motion shows panel at final position immediately', (
    tester,
  ) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: MediaQuery(
          data: MediaQueryData(disableAnimations: true),
          child: _PanelHarness(),
        ),
      ),
    );
    await tester.pump();

    final surface = find.byKey(AppModalBottomPanel.surfaceKey);
    final screenHeight = tester.getSize(find.byType(_PanelHarness)).height;
    final bottom = tester.getBottomRight(surface).dy;

    expect(bottom, screenHeight);
  });

  testWidgets('panel keeps only top corners rounded', (tester) async {
    await tester.pumpWidget(const MaterialApp(home: _PanelHarness()));
    await tester.pump(const Duration(milliseconds: 300));

    final surface = tester.widget<Container>(
      find.byKey(AppModalBottomPanel.surfaceKey),
    );
    final shape =
        (surface.decoration! as ShapeDecoration).shape as SmoothRectangleBorder;

    expect(shape.borderRadius.topLeft.x, AppRadius.sheet);
    expect(shape.borderRadius.topRight.x, AppRadius.sheet);
    expect(shape.borderRadius.bottomLeft.x, 0);
    expect(shape.borderRadius.bottomRight.x, 0);
  });

  testWidgets('panel consumes keyboard inset without passing it to child', (
    tester,
  ) async {
    const keyboardInset = 300.0;
    await tester.pumpWidget(
      const MaterialApp(
        home: MediaQuery(
          data: MediaQueryData(
            viewInsets: EdgeInsets.only(bottom: keyboardInset),
            disableAnimations: true,
          ),
          child: _PanelHarness(child: _InsetProbe()),
        ),
      ),
    );
    await tester.pump();

    expect(find.text('child inset:0'), findsOneWidget);
    final rootHeight = tester.getSize(find.byType(_PanelHarness)).height;
    expect(
      tester.getBottomRight(find.byKey(AppModalBottomPanel.surfaceKey)).dy,
      closeTo(rootHeight - keyboardInset, 0.1),
    );
  });
}

class _PanelHarness extends StatefulWidget {
  const _PanelHarness({
    this.dismissEnabled = true,
    this.child = const SizedBox(height: 200),
  });

  final bool dismissEnabled;
  final Widget child;

  @override
  State<_PanelHarness> createState() => _PanelHarnessState();
}

class _PanelHarnessState extends State<_PanelHarness> {
  var _visible = true;
  var _dismissed = 0;

  void _dismiss() {
    setState(() {
      _visible = false;
      _dismissed += 1;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        fit: StackFit.expand,
        children: [
          Text('dismissed:$_dismissed'),
          AppModalBottomPanel(
            visible: _visible,
            dismissEnabled: widget.dismissEnabled,
            onDismiss: _dismiss,
            child: widget.child,
          ),
        ],
      ),
    );
  }
}

class _InsetProbe extends StatelessWidget {
  const _InsetProbe();

  @override
  Widget build(BuildContext context) {
    final bottom = MediaQuery.viewInsetsOf(context).bottom.toInt();
    return Text('child inset:$bottom');
  }
}
