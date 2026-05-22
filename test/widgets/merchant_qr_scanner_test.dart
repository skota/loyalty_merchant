import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import 'package:permission_handler/permission_handler.dart';

import 'package:loyaltytruck/widgets/merchant_qr_scanner.dart';

class FakePermissionHandler implements MerchantQrScannerPermissionHandler {
  FakePermissionHandler({
    required this.initialStatus,
    required this.requestResult,
  });

  int cameraPermissionStatusCalls = 0;
  int requestPermissionCalls = 0;
  int openSettingsCalls = 0;
  PermissionStatus initialStatus;
  PermissionStatus requestResult;

  @override
  Future<PermissionStatus> cameraPermissionStatus() async {
    cameraPermissionStatusCalls += 1;
    return initialStatus;
  }

  @override
  Future<PermissionStatus> requestCameraPermission() async {
    requestPermissionCalls += 1;
    initialStatus = requestResult;
    return requestResult;
  }

  @override
  Future<bool> openSettings() async {
    openSettingsCalls += 1;
    return true;
  }
}

Widget fakeScannerViewBuilder(
  BuildContext context,
  MobileScannerController controller,
  ValueChanged<String> onCodeDetected,
  Rect scanWindow,
  WidgetBuilder placeholderBuilder,
) {
  return ColoredBox(
    color: Colors.black,
    child: Align(
      alignment: Alignment.topCenter,
      child: Padding(
        padding: const EdgeInsets.only(top: 48),
        child: TextButton(
          key: const Key('emit-qr-code'),
          onPressed: () =>
              onCodeDetected('https://merchant.example/customers/customer-42'),
          child: const Text('Emit QR Code'),
        ),
      ),
    ),
  );
}

void main() {
  testWidgets('requests camera permission when it is not granted', (
    tester,
  ) async {
    final permissionHandler = FakePermissionHandler(
      initialStatus: PermissionStatus.denied,
      requestResult: PermissionStatus.granted,
    );

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: MerchantQrScanner(
            permissionHandler: permissionHandler,
            scannerViewBuilder: fakeScannerViewBuilder,
            onSubmitted: (_) {},
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(permissionHandler.cameraPermissionStatusCalls, 1);
    expect(permissionHandler.requestPermissionCalls, 1);
    expect(find.byKey(const Key('merchant-qr-overlay')), findsOneWidget);
  });

  testWidgets('renders the scanner overlay once permission is granted', (
    tester,
  ) async {
    final permissionHandler = FakePermissionHandler(
      initialStatus: PermissionStatus.granted,
      requestResult: PermissionStatus.granted,
    );

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: MerchantQrScanner(
            permissionHandler: permissionHandler,
            scannerViewBuilder: fakeScannerViewBuilder,
            onSubmitted: (_) {},
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('merchant-qr-overlay')), findsOneWidget);
    expect(find.byKey(const Key('merchant-qr-submit')), findsOneWidget);
  });

  testWidgets('launcher returns scanned QR data from a button click flow', (
    tester,
  ) async {
    final permissionHandler = FakePermissionHandler(
      initialStatus: PermissionStatus.granted,
      requestResult: PermissionStatus.granted,
    );

    await tester.pumpWidget(
      MaterialApp(
        home: _ScannerLauncherHarness(permissionHandler: permissionHandler),
      ),
    );

    await tester.tap(find.text('Open Scanner'));
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const Key('emit-qr-code')));
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const Key('merchant-qr-submit')));
    await tester.pumpAndSettle();

    expect(find.text('Result: customer-42'), findsOneWidget);
  });

  testWidgets('opens settings after a denied permission attempt', (
    tester,
  ) async {
    final permissionHandler = FakePermissionHandler(
      initialStatus: PermissionStatus.denied,
      requestResult: PermissionStatus.denied,
    );

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: MerchantQrScanner(
            permissionHandler: permissionHandler,
            scannerViewBuilder: fakeScannerViewBuilder,
            onSubmitted: (_) {},
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Open Settings'), findsOneWidget);

    await tester.tap(find.byKey(const Key('merchant-qr-request-permission')));
    await tester.pumpAndSettle();

    expect(permissionHandler.openSettingsCalls, 1);
  });
}

class _ScannerLauncherHarness extends StatefulWidget {
  const _ScannerLauncherHarness({required this.permissionHandler});

  final MerchantQrScannerPermissionHandler permissionHandler;

  @override
  State<_ScannerLauncherHarness> createState() =>
      _ScannerLauncherHarnessState();
}

class _ScannerLauncherHarnessState extends State<_ScannerLauncherHarness> {
  String _result = 'none';

  Future<void> _openScanner() async {
    final value = await showMerchantQrScanner(
      context,
      permissionHandler: widget.permissionHandler,
      scannerViewBuilder: fakeScannerViewBuilder,
    );

    if (!mounted || value == null) {
      return;
    }

    setState(() {
      _result = value;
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
              onPressed: _openScanner,
              child: const Text('Open Scanner'),
            ),
            const SizedBox(height: 12),
            Text('Result: $_result'),
          ],
        ),
      ),
    );
  }
}
