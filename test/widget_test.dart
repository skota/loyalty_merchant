import 'package:flutter_test/flutter_test.dart';
import 'package:loyaltytruck/main.dart';
import 'package:loyaltytruck/router/app_router.dart';
import 'package:flutter/material.dart';

void main() {
  testWidgets('merchant scaffold loads shell navigation', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(MerchantApp(router: createRouter()));
    await tester.pumpAndSettle();

    expect(find.text('Merchant Home'), findsOneWidget);
    expect(find.byType(BottomNavigationBar), findsOneWidget);
    expect(find.byType(FloatingActionButton), findsOneWidget);
  });
}
