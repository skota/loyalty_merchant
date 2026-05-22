import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:loyaltytruck/pages/scan/scan_page.dart';

void main() {
  testWidgets('scan page returns scanned code to the caller', (tester) async {
    await tester.pumpWidget(
      MaterialApp.router(
        routerConfig: GoRouter(
          initialLocation: '/',
          routes: [
            GoRoute(
              path: '/',
              builder: (context, state) => const _ScanCallerHarness(),
            ),
            GoRoute(
              path: '/scan',
              builder: (context, state) =>
                  ScanPage(scanLauncher: (context) async => 'customer-42'),
            ),
          ],
        ),
      ),
    );

    await tester.tap(find.text('Open Scan Route'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Start Scanning'));
    await tester.pumpAndSettle();

    expect(find.text('Scanned: customer-42'), findsOneWidget);
  });
}

class _ScanCallerHarness extends StatefulWidget {
  const _ScanCallerHarness();

  @override
  State<_ScanCallerHarness> createState() => _ScanCallerHarnessState();
}

class _ScanCallerHarnessState extends State<_ScanCallerHarness> {
  String _value = 'none';

  Future<void> _openScanRoute() async {
    final code = await openScanPage(context);
    if (!mounted || code == null) {
      return;
    }

    setState(() {
      _value = code;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            ElevatedButton(
              onPressed: _openScanRoute,
              child: const Text('Open Scan Route'),
            ),
            const SizedBox(height: 12),
            Text('Scanned: $_value'),
          ],
        ),
      ),
    );
  }
}
