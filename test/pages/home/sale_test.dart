import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:loyaltytruck/models/loyalty_program.dart';
import 'package:loyaltytruck/pages/home/sale.dart';
import 'package:loyaltytruck/services/sale_service.dart';
import 'package:loyaltytruck/theme/app_theme.dart';

void main() {
  group('SalePage', () {
    testWidgets('amount and items fields are usable while programs load', (
      tester,
    ) async {
      final completer = Completer<List<LoyaltyProgram>>();
      final service = _FakeSaleService(
        loyaltyProgramsLoader: (_) => completer.future,
      );

      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.light(),
          home: SalePage(deviceId: 'device-1', saleService: service),
        ),
      );
      await tester.pump();

      expect(find.byKey(const Key('sale-amount-field')), findsOneWidget);
      expect(find.byKey(const Key('sale-items-field')), findsOneWidget);
      expect(find.text('Loading loyalty programs...'), findsWidgets);

      await tester.enterText(
        find.byKey(const Key('sale-amount-field')),
        '1500',
      );
      await tester.enterText(
        find.byKey(const Key('sale-items-field')),
        'chips and salsa',
      );
      await tester.pump();

      final amountField = tester.widget<TextField>(
        find.byKey(const Key('sale-amount-field')),
      );
      final itemsField = tester.widget<TextField>(
        find.byKey(const Key('sale-items-field')),
      );

      expect(amountField.controller?.text, '\$15.00');
      expect(itemsField.controller?.text, 'chips and salsa');

      completer.complete(const [
        LoyaltyProgram(
          id: 1,
          customerLoyaltyProgramId: 17,
          name: 'Coffee Club',
          description: 'Rewards for coffee regulars',
          pointsPerDollar: 1,
        ),
      ]);
      await tester.pumpAndSettle();

      expect(find.text('Loading loyalty programs...'), findsNothing);
      expect(find.text('Coffee Club'), findsNothing);
    });

    testWidgets('button stays disabled until amount and program are set', (
      tester,
    ) async {
      final service = _FakeSaleService(
        loyaltyProgramsLoader: (_) async => const [
          LoyaltyProgram(
            id: 1,
            customerLoyaltyProgramId: 17,
            name: 'Coffee Club',
            description: 'Rewards for coffee regulars',
            pointsPerDollar: 1,
          ),
        ],
      );

      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.light(),
          home: SalePage(deviceId: 'device-1', saleService: service),
        ),
      );
      await tester.pumpAndSettle();

      ElevatedButton button = tester.widget(
        find.byKey(const Key('add-sale-submit-button')),
      );
      expect(button.onPressed, isNull);

      await tester.enterText(
        find.byKey(const Key('sale-amount-field')),
        '1000',
      );
      await tester.pump();
      final amountField = tester.widget<TextField>(
        find.byKey(const Key('sale-amount-field')),
      );
      expect(amountField.controller?.text, '\$10.00');
      expect(find.text('Display value: \$10.00'), findsOneWidget);

      button = tester.widget(find.byKey(const Key('add-sale-submit-button')));
      expect(button.onPressed, isNull);

      await tester.tap(find.byKey(const Key('sale-program-field')));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Coffee Club').last);
      await tester.pumpAndSettle();

      button = tester.widget(find.byKey(const Key('add-sale-submit-button')));
      expect(button.onPressed, isNotNull);
    });

    testWidgets('submits sale payload and redirects home on success', (
      tester,
    ) async {
      final service = _FakeSaleService(
        loyaltyProgramsLoader: (_) async => const [
          LoyaltyProgram(
            id: 1,
            customerLoyaltyProgramId: 21,
            name: 'Lunch Rewards',
            description: 'Lunch points',
            pointsPerDollar: 2,
          ),
        ],
      );

      final router = GoRouter(
        initialLocation: '/sale/device-99',
        routes: [
          GoRoute(
            path: '/home',
            builder: (context, state) => const Scaffold(
              body: Center(child: Text('Merchant Home Destination')),
            ),
          ),
          GoRoute(
            path: '/sale/:deviceId',
            builder: (context, state) => SalePage(
              deviceId: state.pathParameters['deviceId']!,
              saleService: service,
            ),
          ),
        ],
      );

      await tester.pumpWidget(
        MaterialApp.router(theme: AppTheme.light(), routerConfig: router),
      );
      await tester.pumpAndSettle();

      await tester.enterText(
        find.byKey(const Key('sale-amount-field')),
        '2500',
      );
      await tester.pump();
      final amountField = tester.widget<TextField>(
        find.byKey(const Key('sale-amount-field')),
      );
      expect(amountField.controller?.text, '\$25.00');
      await tester.enterText(
        find.byKey(const Key('sale-items-field')),
        '2 burritos',
      );
      await tester.pump();

      await tester.tap(find.byKey(const Key('sale-program-field')));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Lunch Rewards').last);
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(const Key('add-sale-submit-button')));
      await tester.pump();
      await tester.pumpAndSettle();

      expect(service.capturedPayload, {
        'purchase': {
          'device_id': 'device-99',
          'cust_loyalty_program_id': 21,
          'amount': 2500,
          'items': '2 burritos',
        },
      });
      expect(find.text('Merchant Home Destination'), findsOneWidget);
      expect(find.text('Sale added successfully'), findsOneWidget);
    });
  });
}

class _FakeSaleService extends SaleService {
  _FakeSaleService({required this.loyaltyProgramsLoader});

  final Future<List<LoyaltyProgram>> Function(String deviceId)
  loyaltyProgramsLoader;
  Map<String, dynamic>? capturedPayload;

  @override
  Future<List<LoyaltyProgram>> fetchLoyaltyPrograms(String deviceId) async {
    return loyaltyProgramsLoader(deviceId);
  }

  @override
  Future<dynamic> createSale(
    Map<String, dynamic> payload, {
    String path = '/api/v1/purchase',
  }) async {
    capturedPayload = payload;

    return {'ok': 'success'};
  }
}
