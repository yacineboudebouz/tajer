import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/utils/page_transitions.dart';
import '../../l10n/app_localizations.dart';
import '../../providers/cart_provider.dart';
import '../../providers/sales_provider.dart';
import '../../providers/settings_provider.dart';
import '../../widgets/common/animated_counter.dart';
import '../sales/receipt_screen.dart';
import '../../widgets/common/tajer_app_bar.dart';

class PaymentScreen extends StatefulWidget {
  const PaymentScreen({super.key});

  @override
  State<PaymentScreen> createState() => _PaymentScreenState();
}

class _PaymentScreenState extends State<PaymentScreen> {
  final TextEditingController _receivedController = TextEditingController();
  double _change = 0;

  @override
  void dispose() {
    _receivedController.dispose();
    super.dispose();
  }

  void _calculateChange() {
    final cart = context.read<CartProvider>().activeCart;
    if (cart == null) return;

    final received = double.tryParse(_receivedController.text) ?? 0;
    setState(() {
      _change = received - cart.total;
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final settings = context.read<SettingsProvider>();
    final currencySymbol = settings.settings.currencySymbol;
    final formatCurrency = settings.formatCurrency;

    return Scaffold(
      appBar: TajerAppBar(title: Text(l10n.paymentTitle)),
      body: Consumer<CartProvider>(
        builder: (context, cartProvider, _) {
          final cart = cartProvider.activeCart;
          if (cart == null) {
            return Center(child: Text(l10n.emptyCart));
          }

          return SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      children: [
                        Text(
                          l10n.totalAmount,
                          style: theme.textTheme.titleMedium,
                        ),
                        const SizedBox(height: 8),
                        AnimatedCounter(
                          value: cart.total,
                          formatter: formatCurrency,
                          style: theme.textTheme.headlineLarge?.copyWith(
                            fontWeight: FontWeight.bold,
                            color: theme.colorScheme.primary,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 24),
                TextField(
                  controller: _receivedController,
                  keyboardType: const TextInputType.numberWithOptions(
                    decimal: true,
                  ),
                  decoration: InputDecoration(
                    labelText: l10n.received,
                    hintText: l10n.receivedHint,
                    prefixText: '$currencySymbol ',
                  ),
                  onChanged: (_) => _calculateChange(),
                ),
                const SizedBox(height: 24),
                Card(
                  color: theme.colorScheme.primaryContainer,
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          l10n.change,
                          style: theme.textTheme.titleMedium?.copyWith(
                            color: theme.colorScheme.onPrimaryContainer,
                          ),
                        ),
                        AnimatedCounter(
                          value: _change,
                          formatter: formatCurrency,
                          style: theme.textTheme.headlineMedium?.copyWith(
                            fontWeight: FontWeight.bold,
                            color: theme.colorScheme.onPrimaryContainer,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                _DenominationButtons(
                  onTap: (amount) {
                    final current =
                        double.tryParse(_receivedController.text) ?? 0;
                    _receivedController.text = (current + amount)
                        .toStringAsFixed(0);
                    _calculateChange();
                  },
                  onExact: () {
                    final total = cart.total;
                    _receivedController.text = total.toStringAsFixed(0);
                    _calculateChange();
                  },
                ),
                const SizedBox(height: 32),
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton(
                        onPressed: () => Navigator.pop(context),
                        child: Text(l10n.cancelPayment),
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      flex: 2,
                      child: FilledButton(
                        onPressed: _change >= 0
                            ? () => _completePayment(context)
                            : null,
                        child: Text(l10n.confirmPayment),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  Future<void> _completePayment(BuildContext context) async {
    final cartProvider = context.read<CartProvider>();
    final salesProvider = context.read<SalesProvider>();
    final messenger = ScaffoldMessenger.of(context);
    final navigator = Navigator.of(context);
    final cart = cartProvider.activeCart;
    final l10n = AppLocalizations.of(context)!;

    if (cart == null) return;

    final received = double.tryParse(_receivedController.text) ?? 0;
    final sale = await salesProvider.createSaleFromCart(cart, received);

    if (sale == null) return;

    cartProvider.clearActiveCart();
    messenger.showSnackBar(SnackBar(content: Text(l10n.paymentSuccess)));
    navigator.pushReplacement(receiptRoute((_) => ReceiptScreen(sale: sale)));
  }
}

class _DenominationButtons extends StatelessWidget {
  final void Function(int amount) onTap;
  final VoidCallback onExact;

  const _DenominationButtons({required this.onTap, required this.onExact});

  static const _denominations = [100, 200, 500, 1000, 2000];

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(l10n.quickAdd, style: theme.textTheme.labelMedium),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final d in _denominations)
              OutlinedButton(onPressed: () => onTap(d), child: Text('+ $d')),
            FilledButton.tonal(
              onPressed: onExact,
              child: Text(l10n.exactAmount),
            ),
          ],
        ),
      ],
    );
  }
}
