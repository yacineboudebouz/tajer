import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/constants/app_constants.dart';
import '../../core/theme/app_icons.dart';
import '../../data/models/cart_item.dart';
import '../../l10n/app_localizations.dart';
import '../../providers/cart_provider.dart';
import '../../providers/settings_provider.dart';
import 'other_amount_keypad.dart';

Future<void> showOtherAmountSheet(BuildContext context) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    showDragHandle: true,
    builder: (_) => const OtherAmountSheet(),
  );
}

class OtherAmountButton extends StatelessWidget {
  final VoidCallback onPressed;

  const OtherAmountButton({super.key, required this.onPressed});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final colors = Theme.of(context).colorScheme;

    return Material(
      color: colors.primaryContainer,
      elevation: 4,
      shadowColor: Colors.black38,
      borderRadius: BorderRadius.circular(16),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onPressed,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 48),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  AppIcons.otherAmount,
                  size: 22,
                  color: colors.onPrimaryContainer,
                ),
                const SizedBox(width: 8),
                Text(
                  l10n.other,
                  style: Theme.of(context).textTheme.labelLarge?.copyWith(
                    color: colors.onPrimaryContainer,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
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
    final formatCurrency = context.read<SettingsProvider>().formatCurrency;
    final bottomInset = MediaQuery.viewInsetsOf(context).bottom;

    return Padding(
      padding: EdgeInsets.fromLTRB(20, 0, 20, 16 + bottomInset),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const _SheetHeading(),
            const SizedBox(height: 16),
            const _EnteredAmounts(),
            const SizedBox(height: 16),
            _AmountDisplay(
              amount: _amount,
              formattedAmount: formatCurrency(_amount),
              onClear: _clear,
            ),
            const SizedBox(height: 12),
            OtherAmountKeypad(onDigit: _enterDigits, onBackspace: _backspace),
            const SizedBox(height: 16),
            FilledButton.icon(
              onPressed: _amount > 0 && !_isAdding ? _addAmount : null,
              icon: _isAdding
                  ? const SizedBox.square(
                      dimension: 18,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Icon(AppIcons.add),
              label: Text(
                _amount > 0
                    ? '${l10n.addAmount} · ${formatCurrency(_amount)}'
                    : l10n.addAmount,
              ),
            ),
            const SizedBox(height: 8),
            TextButton(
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
  const _SheetHeading();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: 44,
          height: 44,
          decoration: BoxDecoration(
            color: theme.colorScheme.secondaryContainer,
            borderRadius: BorderRadius.circular(14),
          ),
          child: Icon(
            AppIcons.calculator,
            color: theme.colorScheme.onSecondaryContainer,
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(l10n.otherAmountTitle, style: theme.textTheme.titleLarge),
              const SizedBox(height: 2),
              Text(
                l10n.otherAmountDescription,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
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
  const _EnteredAmounts();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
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
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: theme.colorScheme.surfaceContainerHighest,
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
                      style: theme.textTheme.labelLarge,
                    ),
                  ),
                  Text(
                    formatCurrency(total),
                    style: theme.textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (final entry in entries)
                    InputChip(
                      label: Text(formatCurrency(entry.unitPrice)),
                      onDeleted: () => provider.removeItem(entry.id),
                      deleteIcon: const Icon(AppIcons.close, size: 17),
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
  final double amount;
  final String formattedAmount;
  final VoidCallback onClear;

  const _AmountDisplay({
    required this.amount,
    required this.formattedAmount,
    required this.onClear,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);

    return Container(
      constraints: const BoxConstraints(minHeight: 88),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        border: Border.all(color: theme.colorScheme.outlineVariant),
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
                  l10n.amount,
                  style: theme.textTheme.labelMedium?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
                FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: AlignmentDirectional.centerStart,
                  child: Text(
                    formattedAmount,
                    style: theme.textTheme.headlineLarge?.copyWith(
                      color: amount > 0
                          ? theme.colorScheme.primary
                          : theme.colorScheme.onSurfaceVariant,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
              ],
            ),
          ),
          IconButton(
            onPressed: amount > 0 ? onClear : null,
            icon: const Icon(AppIcons.close),
            tooltip: l10n.clear,
          ),
        ],
      ),
    );
  }
}
