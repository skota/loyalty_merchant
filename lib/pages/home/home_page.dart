import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:loyaltytruck/constants.dart';
import 'package:loyaltytruck/pages/scan/scan_page.dart';

class HomePage extends StatelessWidget {
  const HomePage({super.key});

  Future<void> _startSaleFlow(BuildContext context) async {
    // open page to scan QR code, then navigate to sale page with scanned code as parameter
    final scannedCode = await openScanPage(context);
    if (!context.mounted || scannedCode == null) {
      return;
    }

    debugPrint('Scanned code: $scannedCode');
    await context.push('/sale/$scannedCode');
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.transparent,
      body: ListView(
        padding: const EdgeInsets.only(top: 24, bottom: 100),
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
            child: Text(
              'Add Sale',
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
                child: Icon(Icons.point_of_sale, color: Colors.green.shade700),
              ),
              title: Text(
                "Scan QR code to record sale.",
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
              Icons.point_of_sale_outlined,
              size: 250,
              color: Colors.grey.shade200,
            ),
          ),
        ],
      ),
      floatingActionButton: SizedBox(
        width: 72,
        height: 72,
        child: FloatingActionButton(
          tooltip: 'Scan',
          onPressed: () => _startSaleFlow(context),
          child: const Icon(Icons.qr_code_scanner, size: 30),
        ),
      ),
    );
  }
}

// class _MetricRow extends StatelessWidget {
//   const _MetricRow({
//     required this.icon,
//     required this.label,
//     required this.value,
//   });

//   final IconData icon;
//   final String label;
//   final String value;

//   @override
//   Widget build(BuildContext context) {
//     return Row(
//       children: [
//         CircleAvatar(
//           radius: 22,
//           backgroundColor: Theme.of(context).colorScheme.primaryContainer,
//           child: Icon(icon, color: Theme.of(context).colorScheme.primary),
//         ),
//         const SizedBox(width: AppSpacing.md),
//         Expanded(
//           child: Text(label, style: Theme.of(context).textTheme.bodyLarge),
//         ),
//         const SizedBox(width: AppSpacing.xs),
//         Text(
//           value,
//           style: Theme.of(context).textTheme.titleLarge?.copyWith(
//             color: Theme.of(context).colorScheme.primary,
//           ),
//         ),
//       ],
//     );
//   }
// }
