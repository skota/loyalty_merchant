import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import 'package:loyaltytruck/constants.dart';
import 'package:loyaltytruck/models/loyalty_program.dart';
import 'package:loyaltytruck/services/sale_service.dart';
import 'package:loyaltytruck/utils/formatters.dart';

class SalePage extends StatefulWidget {
  const SalePage({super.key, required this.deviceId, this.saleService});

  final String deviceId;
  final SaleService? saleService;

  @override
  State<SalePage> createState() => _SalePageState();
}

class _SalePageState extends State<SalePage> {
  late final SaleService _saleService;
  final TextEditingController _amountController = TextEditingController();
  final TextEditingController _itemsController = TextEditingController();
  List<LoyaltyProgram> _loyaltyPrograms = const [];
  LoyaltyProgram? _selectedProgram;
  bool _isLoadingPrograms = true;
  bool _didFailToLoadPrograms = false;
  bool _isSubmitting = false;

  @override
  void initState() {
    super.initState();
    _saleService = widget.saleService ?? SaleService();
    _amountController.addListener(_handleFormChanged);
    _fetchLoyaltyPrograms();
  }

  int get _amountInCents => _digitsOnlyToInt(_amountController.text);

  bool get _canSubmit =>
      !_isSubmitting && _amountInCents > 0 && _selectedProgram != null;

  String get _amountDisplayValue => formatCurrency(_amountInCents / 100);

  Future<void> _fetchLoyaltyPrograms() async {
    setState(() {
      _isLoadingPrograms = true;
      _didFailToLoadPrograms = false;
    });

    try {
      final loyaltyPrograms = await _saleService.fetchLoyaltyPrograms(
        widget.deviceId,
      );

      if (!mounted) {
        return;
      }

      setState(() {
        _loyaltyPrograms = loyaltyPrograms;
        _isLoadingPrograms = false;
        _didFailToLoadPrograms = false;
        if (!_loyaltyPrograms.contains(_selectedProgram)) {
          _selectedProgram = null;
        }
      });
    } catch (_) {
      if (!mounted) {
        return;
      }

      setState(() {
        _loyaltyPrograms = const [];
        _selectedProgram = null;
        _isLoadingPrograms = false;
        _didFailToLoadPrograms = true;
      });
    }
  }

  void _handleFormChanged() {
    if (mounted) {
      setState(() {});
    }
  }

  void _retryLoyaltyPrograms() {
    _fetchLoyaltyPrograms();
  }

  Future<void> _submit() async {
    if (!_canSubmit) {
      return;
    }

    setState(() {
      _isSubmitting = true;
    });

    final payload = {
      'purchase': {
        'device_id': widget.deviceId,
        'cust_loyalty_program_id': _selectedProgram!.customerLoyaltyProgramId,
        'amount': _amountInCents,
        'items': _itemsController.text.trim(),
      },
    };

    try {
      await _saleService.createSale(payload);

      if (!mounted) {
        return;
      }

      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Sale added successfully')));
      context.go('/home');
    } catch (_) {
      if (!mounted) {
        return;
      }

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Unable to add sale. Please try again.')),
      );
    } finally {
      if (mounted) {
        setState(() {
          _isSubmitting = false;
        });
      }
    }
  }

  @override
  void dispose() {
    _amountController
      ..removeListener(_handleFormChanged)
      ..dispose();
    _itemsController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Add Sale')),
      body: ListView(
        padding: const EdgeInsets.all(AppSpacing.md),
        children: [
          if (_isLoadingPrograms) ...[
            const LinearProgressIndicator(),
            const SizedBox(height: AppSpacing.sm),
            Text(
              'Loading loyalty programs...',
              style: Theme.of(context).textTheme.bodySmall,
            ),
            const SizedBox(height: AppSpacing.md),
          ],
          const _FieldLabel(label: 'Amount'),
          TextField(
            key: const Key('sale-amount-field'),
            controller: _amountController,
            keyboardType: TextInputType.number,
            inputFormatters: [const _CurrencyCentsInputFormatter()],
            decoration: const InputDecoration(
              hintText: '\$0.00',
              border: OutlineInputBorder(),
            ),
          ),
          const SizedBox(height: AppSpacing.xs),
          Text(
            'Display value: $_amountDisplayValue',
            key: const Key('sale-amount-display'),
            style: Theme.of(context).textTheme.bodySmall,
          ),
          const SizedBox(height: 10),
          const _FieldLabel(label: 'Items'),
          TextField(
            key: const Key('sale-items-field'),
            controller: _itemsController,
            textInputAction: TextInputAction.done,
            decoration: const InputDecoration(
              hintText: 'Enter items sold',
              border: OutlineInputBorder(),
            ),
          ),
          const SizedBox(height: 10),
          const _FieldLabel(label: 'Loyalty Program'),
          DropdownButtonFormField<LoyaltyProgram>(
            key: const Key('sale-program-field'),
            initialValue: _selectedProgram,
            isExpanded: true,
            decoration: const InputDecoration(border: OutlineInputBorder()),
            hint: Text(
              _isLoadingPrograms
                  ? 'Loading loyalty programs...'
                  : _didFailToLoadPrograms
                  ? 'Unable to load loyalty programs'
                  : _loyaltyPrograms.isEmpty
                  ? 'No loyalty programs available'
                  : 'Select a loyalty program',
            ),
            items: _loyaltyPrograms
                .map(
                  (program) => DropdownMenuItem<LoyaltyProgram>(
                    value: program,
                    child: Text(program.name),
                  ),
                )
                .toList(),
            onChanged: _isLoadingPrograms || _didFailToLoadPrograms
                ? null
                : (program) {
                    setState(() {
                      _selectedProgram = program;
                    });
                  },
          ),
          if (_didFailToLoadPrograms) ...[
            const SizedBox(height: AppSpacing.xs),
            Row(
              children: [
                Expanded(
                  child: Text(
                    'Unable to load loyalty programs. Retry to continue.',
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                ),
                TextButton(
                  onPressed: _retryLoyaltyPrograms,
                  child: const Text('Retry'),
                ),
              ],
            ),
          ] else if (!_isLoadingPrograms && _loyaltyPrograms.isEmpty) ...[
            const SizedBox(height: AppSpacing.xs),
            Text(
              'This customer is not enrolled in any loyalty programs yet.',
              style: Theme.of(context).textTheme.bodySmall,
            ),
          ],
          const SizedBox(height: 10),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              key: const Key('add-sale-submit-button'),
              style: ElevatedButton.styleFrom(
                backgroundColor: Theme.of(context).colorScheme.primary,
                foregroundColor: Colors.white,
                disabledBackgroundColor: Theme.of(
                  context,
                ).colorScheme.surfaceContainerHighest,
                disabledForegroundColor: Theme.of(
                  context,
                ).colorScheme.onSurface.withValues(alpha: 0.6),
              ),
              onPressed: _canSubmit ? _submit : null,
              child: _isSubmitting
                  ? const SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Text('Add Sale'),
            ),
          ),
        ],
      ),
    );
  }
}

class _CurrencyCentsInputFormatter extends TextInputFormatter {
  const _CurrencyCentsInputFormatter();

  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    final digits = newValue.text.replaceAll(RegExp(r'[^0-9]'), '');

    if (digits.isEmpty) {
      return const TextEditingValue();
    }

    final cents = int.tryParse(digits) ?? 0;
    final formattedValue = formatCurrency(cents / 100);

    return TextEditingValue(
      text: formattedValue,
      selection: TextSelection.collapsed(offset: formattedValue.length),
    );
  }
}

int _digitsOnlyToInt(String value) {
  final digits = value.replaceAll(RegExp(r'[^0-9]'), '');
  return int.tryParse(digits) ?? 0;
}

class _FieldLabel extends StatelessWidget {
  const _FieldLabel({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.xs),
      child: Text(
        label,
        textAlign: TextAlign.left,
        style: Theme.of(
          context,
        ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w600),
      ),
    );
  }
}
