import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:loyaltytruck/constants.dart';
import 'package:loyaltytruck/widgets/merchant_qr_scanner.dart';

typedef ScanLauncher = Future<String?> Function(BuildContext context);

Future<String?> defaultScanLauncher(BuildContext context) {
  return showMerchantQrScanner(context);
}

Future<String?> openScanPage(BuildContext context) {
  return context.push<String>('/scan');
}

class ScanPage extends StatefulWidget {
  const ScanPage({super.key, this.scanLauncher = defaultScanLauncher});

  final ScanLauncher scanLauncher;

  @override
  State<ScanPage> createState() => _ScanPageState();
}

class _ScanPageState extends State<ScanPage> {
  Future<void> _openScanner() async {
    final scannedCode = await widget.scanLauncher(context);
    if (!mounted || scannedCode == null) {
      return;
    }

    context.pop(scannedCode);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Scan')),
      body: Padding(
        padding: const EdgeInsets.all(AppSpacing.md),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Expanded(
              child: Card(
                margin: EdgeInsets.zero,
                child: Padding(
                  padding: const EdgeInsets.all(AppSpacing.lg),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        Icons.qr_code_scanner,
                        size: 72,
                        color: Theme.of(context).colorScheme.primary,
                      ),
                      const SizedBox(height: AppSpacing.md),
                      Text(
                        'Launch QR Scanner',
                        style: Theme.of(context).textTheme.titleLarge,
                      ),
                      const SizedBox(height: AppSpacing.xs),
                      // const Text(
                      //   'Open the reusable scanner widget and return the scanned code to the screen that launched this flow.',
                      //   textAlign: TextAlign.center,
                      // ),
                    ],
                  ),
                ),
              ),
            ),
            const SizedBox(height: AppSpacing.md),
            ElevatedButton.icon(
              onPressed: _openScanner,
              icon: const Icon(Icons.qr_code_scanner),
              label: const Text('Start Scanning'),
            ),
            const SizedBox(height: AppSpacing.xs),
            TextButton(
              onPressed: () => context.pop(),
              child: const Text('Back'),
            ),
          ],
        ),
      ),
    );
  }
}
