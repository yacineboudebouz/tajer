import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/theme/app_colors.dart';
import '../../core/utils/page_transitions.dart';
import '../../l10n/app_localizations.dart';
import '../../providers/cart_provider.dart';
import '../../providers/sales_provider.dart';
import '../../providers/settings_provider.dart';
import '../../widgets/common/animated_counter.dart';
import '../../widgets/common/paper_header.dart';
import '../../widgets/common/tajer_app_bar.dart';
import '../sales/receipt_screen.dart';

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
    final paper = PaperPalette.of(context);
    final settings = context.read<SettingsProvider>();
    final currencySymbol = settings.settings.currencySymbol;
    final formatCurrency = settings.formatCurrency;
    final cart = context.watch<CartProvider>().activeCart;

    return Scaffold(
      backgroundColor: paper.bg,
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsetsDirectional.fromSTEB(8, 8, 20, 4),
              child: Row(
                children: [
                  const AppBackButton(),
                  const SizedBox(width: 2),
                  Text(
                    l10n.paymentTitle,
                    style: paperDisplayStyle(
                      context,
                      size: 24,
                      weight: FontWeight.w600,
                      color: paper.ink,
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              child: cart == null
                  ? Center(
                      child: Text(
                        l10n.emptyCart,
                        style: paperBodyStyle(
                          context,
                          size: 15,
                          weight: FontWeight.w400,
                          color: paper.muted,
                        ),
                      ),
                    )
                  : SingleChildScrollView(
                      padding: const EdgeInsets.fromLTRB(20, 14, 20, 20),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Column(
                            children: [
                              Text(
                                paperSmallCaps(context, l10n.totalAmountDue),
                                style: paperBodyStyle(
                                  context,
                                  size: 11,
                                  weight: FontWeight.w600,
                                  color: paper.muted,
                                  letterSpacing: paperCapsSpacing(context),
                                ),
                              ),
                              const SizedBox(height: 6),
                              AnimatedCounter(
                                value: cart.total,
                                formatter: formatCurrency,
                                style: paperDisplayStyle(
                                  context,
                                  size: 36,
                                  weight: FontWeight.w600,
                                  color: paper.ink,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 24),
                          Text(
                            paperSmallCaps(context, l10n.cashReceived),
                            style: paperBodyStyle(
                              context,
                              size: 11,
                              weight: FontWeight.w600,
                              color: paper.muted,
                              letterSpacing: paperCapsSpacing(context),
                            ),
                          ),
                          const SizedBox(height: 8),
                          TextField(
                            controller: _receivedController,
                            keyboardType: const TextInputType.numberWithOptions(
                              decimal: true,
                            ),
                            style:
                                paperBodyStyle(
                                  context,
                                  size: 16,
                                  weight: FontWeight.w600,
                                  color: paper.ink,
                                ).copyWith(
                                  fontFeatures: const [
                                    FontFeature.tabularFigures(),
                                  ],
                                ),
                            decoration: InputDecoration(
                              filled: true,
                              fillColor: paper.card,
                              suffixText: currencySymbol,
                              suffixStyle: paperBodyStyle(
                                context,
                                size: 14,
                                weight: FontWeight.w500,
                                color: paper.muted,
                              ),
                              contentPadding: const EdgeInsets.symmetric(
                                horizontal: 16,
                                vertical: 15,
                              ),
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(16),
                                borderSide: BorderSide(color: paper.border),
                              ),
                              enabledBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(16),
                                borderSide: BorderSide(color: paper.border),
                              ),
                              focusedBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(16),
                                borderSide: BorderSide(
                                  color: paper.ink.withValues(alpha: 0.35),
                                ),
                              ),
                            ),
                            onChanged: (_) => _calculateChange(),
                          ),
                          const SizedBox(height: 16),
                          _ChangeBanner(
                            paper: paper,
                            label: l10n.changeToReturn,
                            value: _change,
                            formatCurrency: formatCurrency,
                          ),
                          const SizedBox(height: 20),
                          Text(
                            paperSmallCaps(context, l10n.quickAdd),
                            style: paperBodyStyle(
                              context,
                              size: 11,
                              weight: FontWeight.w600,
                              color: paper.muted,
                              letterSpacing: paperCapsSpacing(context),
                            ),
                          ),
                          const SizedBox(height: 10),
                          _DenominationButtons(
                            paper: paper,
                            exactLabel: l10n.exactAmount,
                            onTap: (amount) {
                              final current =
                                  double.tryParse(_receivedController.text) ??
                                  0;
                              _receivedController.text = (current + amount)
                                  .toStringAsFixed(0);
                              _calculateChange();
                            },
                            onExact: () {
                              final total = cart.total;
                              _receivedController.text = total.toStringAsFixed(
                                0,
                              );
                              _calculateChange();
                            },
                          ),
                        ],
                      ),
                    ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: cart == null
          ? null
          : _PaymentBar(
              paper: paper,
              confirmEnabled: _change >= 0,
              onCancel: () => Navigator.pop(context),
              onConfirm: () => _completePayment(context),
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

class _ChangeBanner extends StatelessWidget {
  final PaperPalette paper;
  final String label;
  final double value;
  final String Function(double) formatCurrency;

  const _ChangeBanner({
    required this.paper,
    required this.label,
    required this.value,
    required this.formatCurrency,
  });

  @override
  Widget build(BuildContext context) {
    final dark = Theme.of(context).brightness == Brightness.dark;
    final fg = value < 0
        ? AppColors.favorite
        : (dark ? AppColors.inkDark : AppColors.ink);

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
      decoration: BoxDecoration(
        color: dark ? AppColors.navPillDark : AppColors.navPill,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        children: [
          Text(
            label,
            style: paperBodyStyle(
              context,
              size: 15,
              weight: FontWeight.w500,
              color: fg,
            ),
          ),
          const Spacer(),
          AnimatedCounter(
            value: value,
            formatter: formatCurrency,
            style: paperDisplayStyle(
              context,
              size: 22,
              weight: FontWeight.w600,
              color: fg,
            ),
          ),
        ],
      ),
    );
  }
}

class _DenominationButtons extends StatelessWidget {
  final PaperPalette paper;
  final String exactLabel;
  final void Function(int amount) onTap;
  final VoidCallback onExact;

  const _DenominationButtons({
    required this.paper,
    required this.exactLabel,
    required this.onTap,
    required this.onExact,
  });

  static const _denominations = [100, 200, 500, 1000, 2000];

  @override
  Widget build(BuildContext context) {
    final dark = Theme.of(context).brightness == Brightness.dark;
    final mintBg = dark ? AppColors.navPillDark : AppColors.navPill;
    final mintFg = dark ? AppColors.inkDark : AppColors.ink;

    Widget chip(
      String label, {
      required bool mint,
      required VoidCallback onTap,
    }) {
      return Material(
        color: mint ? mintBg : paper.card,
        shape: StadiumBorder(
          side: BorderSide(color: mint ? Colors.transparent : paper.border),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: SizedBox(
            height: 44,
            child: Center(
              child: Text(
                label,
                style: paperBodyStyle(
                  context,
                  size: 14.5,
                  weight: mint ? FontWeight.w600 : FontWeight.w500,
                  color: mint ? mintFg : paper.ink,
                ).copyWith(fontFeatures: const [FontFeature.tabularFigures()]),
              ),
            ),
          ),
        ),
      );
    }

    return GridView.count(
      crossAxisCount: 3,
      mainAxisSpacing: 10,
      crossAxisSpacing: 10,
      childAspectRatio: 2.5,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      children: [
        for (final d in _denominations)
          chip('+ $d', mint: false, onTap: () => onTap(d)),
        chip(exactLabel, mint: true, onTap: onExact),
      ],
    );
  }
}

class _PaymentBar extends StatelessWidget {
  final PaperPalette paper;
  final bool confirmEnabled;
  final VoidCallback onCancel;
  final VoidCallback onConfirm;

  const _PaymentBar({
    required this.paper,
    required this.confirmEnabled,
    required this.onCancel,
    required this.onConfirm,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final confirmBg = confirmEnabled
        ? paper.ink
        : paper.ink.withValues(alpha: 0.15);
    final confirmFg = confirmEnabled ? paper.bg : paper.muted;

    return Container(
      color: paper.bg,
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 10, 20, 14),
          child: Row(
            children: [
              Material(
                color: paper.card,
                shape: StadiumBorder(side: BorderSide(color: paper.border)),
                clipBehavior: Clip.antiAlias,
                child: InkWell(
                  onTap: onCancel,
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 22),
                    child: SizedBox(
                      height: 52,
                      child: Center(
                        child: Text(
                          l10n.cancel,
                          style: paperBodyStyle(
                            context,
                            size: 15,
                            weight: FontWeight.w600,
                            color: paper.ink,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                flex: 2,
                child: Material(
                  color: confirmBg,
                  borderRadius: BorderRadius.circular(999),
                  clipBehavior: Clip.antiAlias,
                  child: InkWell(
                    onTap: confirmEnabled ? onConfirm : null,
                    child: SizedBox(
                      height: 52,
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            Icons.check_circle_outline,
                            size: 17,
                            color: confirmFg,
                          ),
                          const SizedBox(width: 8),
                          Text(
                            l10n.confirmPayment,
                            style: paperBodyStyle(
                              context,
                              size: 15,
                              weight: FontWeight.w600,
                              color: confirmFg,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
