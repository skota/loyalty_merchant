import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:loyaltytruck/constants.dart';
import 'package:loyaltytruck/pages/scan/scan_page.dart';

class RedemptionsPage extends StatelessWidget {
  const RedemptionsPage({super.key});

  Future<void> _startRedemptionFlow(BuildContext context) async {
    final scannedCode = await openScanPage(context);
    if (!context.mounted || scannedCode == null) {
      return;
    }

    await context.push('/rewards/$scannedCode');
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.transparent,
      floatingActionButton: FloatingActionButton(
        onPressed: () => _startRedemptionFlow(context),
        child: const Icon(Icons.qr_code_scanner, size: 30),
      ),
      body: ListView(
        padding: const EdgeInsets.only(top: 24, bottom: 100),
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
            child: Text(
              'Redeem Points',
              style: Theme.of(context).textTheme.headlineMedium,
            ),
          ),
          const SizedBox(height: AppSpacing.xs),
          Card(
            margin: EdgeInsets.all(AppSpacing.md),
            child: ListTile(
              contentPadding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.sm,
                vertical: AppSpacing.xs,
              ),
              leading: CircleAvatar(
                backgroundColor: Colors.green.shade100,
                child: Icon(Icons.card_giftcard, color: Colors.green.shade700),
              ),
              title: Text(
                "Scan QR code to redeem points.",
                style: TextStyle(
                  fontSize: 18,
                  color: Colors.grey.shade800,
                  fontWeight: FontWeight.w400,
                ),
              ),
            ),
          ),
          const SizedBox(height: AppSpacing.lg),
          Center(
            child: Icon(
              Icons.card_giftcard,
              size: 250,
              color: Colors.grey.shade200,
            ),
          ),
        ],
      ),
    );
  }
}
