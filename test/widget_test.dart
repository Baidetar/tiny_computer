import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:tiny_computer/ui/widgets/layout_widgets.dart';

void main() {
  testWidgets('FakeLoadingStatus renders progress indicator', (WidgetTester tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: FakeLoadingStatus(),
        ),
      ),
    );

    expect(find.byType(LinearProgressIndicator), findsOneWidget);
  });

  testWidgets('FakeLoadingStatus progress increases over time', (WidgetTester tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: FakeLoadingStatus(),
        ),
      ),
    );

    final LinearProgressIndicator before = tester.widget(find.byType(LinearProgressIndicator));
    final double beforeValue = before.value ?? 0;

    await tester.pump(const Duration(milliseconds: 600));

    final LinearProgressIndicator after = tester.widget(find.byType(LinearProgressIndicator));
    final double afterValue = after.value ?? 0;

    expect(afterValue, greaterThan(beforeValue));
  });

  testWidgets('AspectRatioMax1To1 keeps child visible', (WidgetTester tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: SizedBox(
            width: 300,
            height: 200,
            child: AspectRatioMax1To1(
              child: Text('content'),
            ),
          ),
        ),
      ),
    );

    expect(find.text('content'), findsOneWidget);
  });
}
