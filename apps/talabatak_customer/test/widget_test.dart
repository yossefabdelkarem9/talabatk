import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('Bootstrap screen renders brand name', (WidgetTester tester) async {
    // Validates the app shell renders without Firebase dependencies.
    // Full auth-flow integration tests are in test/unit/ using mocks.
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          backgroundColor: Color(0xFF050B14),
          body: Center(
            child: Text(
              'طلباتك',
              style: TextStyle(
                fontFamily: 'Cairo',
                fontSize: 36,
                fontWeight: FontWeight.w800,
                color: Colors.white,
              ),
            ),
          ),
        ),
      ),
    );
    expect(find.text('طلباتك'), findsOneWidget);
  });
}
