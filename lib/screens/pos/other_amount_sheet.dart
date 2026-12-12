import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/constants/app_constants.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_icons.dart';
import '../../data/models/cart_item.dart';
import '../../l10n/app_localizations.dart';
import '../../providers/cart_provider.dart';
import '../../providers/settings_provider.dart';
import '../../widgets/common/paper_header.dart';
import 'other_amount_keypad.dart';

Future<void> showOtherAmountSheet(BuildContext context) {
  final paper = PaperPalette.of(context);

  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    showDragHandle: true,
    backgroundColor: paper.card,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
    ),
    builder: (_) => const OtherAmountSheet(),
  );
}

class OtherAmountButton extends StatelessWidget {
  final VoidCallback onPressed;

  const OtherAmountButton({super.key, required this.onPressed});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final dark = Theme.of(context).brightness == Brightness.dark;
    final bg = dark ? AppColors.navPillDark : AppColors.navPill;
    final fg = dark ? AppColors.inkDark : AppColors.ink;
    final isAr = Localizations.localeOf(context).languageCode == 'ar';

    return Material(
      color: bg,
      borderRadius: BorderRadius.circular(999),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onPressed,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(AppIcons.calculator, size: 16, color: fg),
              const SizedBox(width: 7),
              Text(
                l10n.other,
                style: TextStyle(
                  fontFamily: isAr ? 'Cairo' : 'Inter',
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: fg,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class OtherAmountSheet extends StatefulWidget {
  const OtherAmountSheet({super.key});

  @override
  State<OtherAmountSheet> createState() => _OtherAmountSheetState();
}

class _OtherAmountSheetState extends State<OtherAmountSheet> {
  String _digits = '';
  bool _isAdding = false;

  double get _amount => double.tryParse(_digits) ?? 0;

  void _enterDigits(String digits) {
    final next = _digits == '0' ? digits : '$_digits$digits';
    final value = double.tryParse(next) ?? 0;
    if (value > AppConstants.maxProductPrice) return;
    setState(() => _digits = next);
  }

  void _backspace() {
    if (_digits.isEmpty) return;
    setState(() => _digits = _digits.substring(0, _digits.length - 1));
  }

  void _clear() {
    if (_digits.isEmpty) return;
    setState(() => _digits = '');
  }

  Future<void> _addAmount() async {
    if (_amount <= 0 || _isAdding) return;
    setState(() => _isAdding = true);
    final l10n = AppLocalizations.of(context)!;
    await context.read<CartProvider>().addOtherAmount(
      amount: _amount,
      displayName: l10n.other,
    );
    if (!mounted) return;
    setState(() {
      _digits = '';
      _isAdding = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final paper = PaperPalette.of(context);
    final formatCurrency = context.read<SettingsProvider>().formatCurrency;
    final bottomInset = MediaQuery.viewInsetsOf(context).bottom;
    final canAdd = _amount > 0 && !_isAdding;

    return Padding(
      padding: EdgeInsets.fromLTRB(20, 0, 20, 16 + bottomInset),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _SheetHeading(paper: paper),
            const SizedBox(height: 16),
            _EnteredAmounts(paper: paper),
            const SizedBox(height: 16),
            _AmountDisplay(
              paper: paper,
              amount: _amount,
              formattedAmount: formatCurrency(_amount),
              onClear: _clear,
            ),
            const SizedBox(height: 12),
            OtherAmountKeypad(onDigit: _enterDigits, onBackspace: _backspace),
            const SizedBox(height: 16),
            Material(
              color: canAdd ? paper.ink : paper.ink.withValues(alpha: 0.15),
              borderRadius: BorderRadius.circular(999),
              clipBehavior: Clip.antiAlias,
              child: InkWell(
                onTap: canAdd ? _addAmount : null,
                child: SizedBox(
                  height: 52,
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      if (_isAdding)
                        SizedBox.square(
                          dimension: 18,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: paper.bg,
                          ),
                        )
                      else
                        Icon(
                          AppIcons.add,
                          size: 17,
                          color: canAdd ? paper.bg : paper.muted,
                        ),
                      const SizedBox(width: 8),
                      Text(
                        _amount > 0
                            ? '${l10n.addAmount} · ${formatCurrency(_amount)}'
                            : l10n.addAmount,
                        style: paperBodyStyle(
                          context,
                          size: 15,
                          weight: FontWeight.w600,
                          color: canAdd ? paper.bg : paper.muted,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            const SizedBox(height: 8),
            TextButton(
              style: TextButton.styleFrom(
                foregroundColor: paper.ink,
                textStyle: paperBodyStyle(
                  context,
                  size: 15,
                  weight: FontWeight.w600,
                  color: paper.ink,
                ),
              ),
              onPressed: () => Navigator.pop(context),
              child: Text(l10n.doneAdding),
            ),
          ],
        ),
      ),
    );
  }
}

class _SheetHeading extends StatelessWidget {
  final PaperPalette paper;

  const _SheetHeading({required this.paper});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final dark = Theme.of(context).brightness == Brightness.dark;

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: 44,
          height: 44,
          decoration: BoxDecoration(
            color: dark ? AppColors.navPillDark : AppColors.navPill,
            borderRadius: BorderRadius.circular(14),
          ),
          child: Icon(
            AppIcons.calculator,
            size: 20,
            color: dark ? AppColors.inkDark : AppColors.ink,
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                l10n.otherAmountTitle,
                style: paperDisplayStyle(
                  context,
                  size: 21,
                  weight: FontWeight.w600,
                  color: paper.ink,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                l10n.otherAmountDescription,
                style: paperBodyStyle(
                  context,
                  size: 13,
                  weight: FontWeight.w400,
                  color: paper.muted,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _EnteredAmounts extends StatelessWidget {
  final PaperPalette paper;

  const _EnteredAmounts({required this.paper});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final formatCurrency = context.read<SettingsProvider>().formatCurrency;

    return Consumer<CartProvider>(
      builder: (context, provider, _) {
        final entries =
            provider.activeCart?.items
                .where((item) => item.isOtherAmount)
                .toList() ??
            const <CartItem>[];
        if (entries.isEmpty) return const SizedBox.shrink();

        final total = entries.fold<double>(
          0,
          (sum, item) => sum + item.subtotal,
        );
        return Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: paper.bg,
            border: Border.all(color: paper.border),
            borderRadius: BorderRadius.circular(14),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      l10n.enteredAmounts,
                      style: paperBodyStyle(
                        context,
                        size: 13.5,
                        weight: FontWeight.w600,
                        color: paper.ink,
                      ),
                    ),
                  ),
                  Text(
                    formatCurrency(total),
                    style:
                        paperBodyStyle(
                          context,
                          size: 14,
                          weight: FontWeight.w600,
                          color: paper.ink,
                        ).copyWith(
                          fontFeatures: const [FontFeature.tabularFigures()],
                        ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (final entry in entries)
                    Container(
                      padding: const EdgeInsetsDirectional.fromSTEB(
                        12,
                        6,
                        8,
                        6,
                      ),
                      decoration: BoxDecoration(
                        color: paper.card,
                        border: Border.all(color: paper.border),
                        borderRadius: BorderRadius.circular(999),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            formatCurrency(entry.unitPrice),
                            style:
                                paperBodyStyle(
                                  context,
                                  size: 13,
                                  weight: FontWeight.w500,
                                  color: paper.ink,
                                ).copyWith(
                                  fontFeatures: const [
                                    FontFeature.tabularFigures(),
                                  ],
                                ),
                          ),
                          const SizedBox(width: 4),
                          GestureDetector(
                            behavior: HitTestBehavior.opaque,
                            onTap: () => provider.removeItem(entry.id),
                            child: Padding(
                              padding: const EdgeInsets.all(2),
                              child: Icon(
                                AppIcons.close,
                                size: 14,
                                color: paper.muted,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                ],
              ),
            ],
          ),
        );
      },
    );
  }
}

class _AmountDisplay extends StatelessWidget {
  final PaperPalette paper;
  final double amount;
  final String formattedAmount;
  final VoidCallback onClear;

  const _AmountDisplay({
    required this.paper,
    required this.amount,
    required this.formattedAmount,
    required this.onClear,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return Container(
      constraints: const BoxConstraints(minHeight: 88),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: paper.bg,
        border: Border.all(color: paper.border),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  paperSmallCaps(context, l10n.amount),
                  style: paperBodyStyle(
                    context,
                    size: 11,
                    weight: FontWeight.w600,
                    color: paper.muted,
                    letterSpacing: paperCapsSpacing(context),
                  ),
                ),
                const SizedBox(height: 4),
                FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: AlignmentDirectional.centerStart,
                  child: Text(
                    formattedAmount,
                    style: paperDisplayStyle(
                      context,
                      size: 32,
                      weight: FontWeight.w600,
                      color: amount > 0 ? paper.ink : paper.muted,
                    ),
                  ),
                ),
              ],
            ),
          ),
          IconButton(
            onPressed: amount > 0 ? onClear : null,
            icon: const Icon(AppIcons.close, size: 20),
            color: paper.muted,
            tooltip: l10n.clear,
          ),
        ],
      ),
    );
  }
}
