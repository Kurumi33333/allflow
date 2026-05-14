import 'package:flutter_test/flutter_test.dart';
import 'package:allflow/main.dart';

void main() {
  testWidgets('App launches and shows onboarding', (WidgetTester tester) async {
    await tester.pumpWidget(const MyApp());
    await tester.pumpAndSettle();

    expect(find.text('Master Your Campus Life'), findsOneWidget);
    expect(find.text('Get Started'), findsOneWidget);
  });
}
