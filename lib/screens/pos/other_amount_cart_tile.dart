import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../../core/theme/app_icons.dart';
import '../../core/utils/animation_utils.dart';
import '../../data/models/cart_item.dart';
import '../../l10n/app_localizations.dart';
import '../../providers/cart_provider.dart';
import '../../providers/settings_provider.dart';

class OtherAmountCartTile extends StatefulWidget {
  final List<CartItem> entries;

  const OtherAmountCartTile({super.key, required this.entries});

  @override
  State<OtherAmountCartTile> createState() => _OtherAmountCartTileState();
}

class _OtherAmountCartTileState extends State<OtherAmountCartTile> {
  bool _expanded = false;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final formatCurrency = context.read<SettingsProvider>().formatCurrency;
    final total = widget.entries.fold<double>(
      0,
      (sum, entry) => sum + entry.subtotal,
    );
    final equation = widget.entries
        .map((entry) => _formatNumber(context, entry.unitPrice))
        .join(' + ');
    final duration = context.reduceMotion ? Duration.zero : AppDurations.fast;

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
      decoration: BoxDecoration(
        color: theme.colorScheme.secondaryContainer.withValues(alpha: 0.55),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: theme.colorScheme.secondary.withValues(alpha: 0.25),
        ),
      ),
      child: Column(
        children: [
          InkWell(
            onTap: () => setState(() => _expanded = !_expanded),
            borderRadius: BorderRadius.circular(14),
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Row(
                children: [
                  Container(
                    width: 38,
                    height: 38,
                    decoration: BoxDecoration(
                      color: theme.colorScheme.secondary,
                      borderRadius: BorderRadius.circular(11),
                    ),
                    child: Icon(
                      AppIcons.otherAmount,
                      size: 20,
                      color: theme.colorScheme.onSecondary,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: Text(
                                l10n.other,
                                style: theme.textTheme.bodyLarge?.copyWith(
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                            Text(
                              formatCurrency(total),
                              style: theme.textTheme.titleMedium?.copyWith(
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 2),
                        Text(
                          '${l10n.otherAmountsCount(widget.entries.length)}  ·  $equation',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: theme.colorScheme.onSecondaryContainer,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 4),
                  AnimatedRotation(
                    turns: _expanded ? 0.5 : 0,
                    duration: duration,
                    child: const Icon(AppIcons.expand, size: 20),
                  ),
                ],
              ),
            ),
          ),
          AnimatedSize(
            duration: duration,
            curve: AppCurves.easeOut,
            child: _expanded
                ? _AmountChips(entries: widget.entries)
                : const SizedBox.shrink(),
          ),
        ],
      ),
    );
  }

  String _formatNumber(BuildContext context, double amount) {
    final locale = Localizations.localeOf(context).toLanguageTag();
    final digits = amount == amount.truncateToDouble() ? 0 : 2;
    return NumberFormat.decimalPatternDigits(
      locale: locale,
      decimalDigits: digits,
    ).format(amount);
  }
}

class _AmountChips extends StatelessWidget {
  final List<CartItem> entries;

  const _AmountChips({required this.entries});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final provider = context.read<CartProvider>();
    final formatCurrency = context.read<SettingsProvider>().formatCurrency;

    return Padding(
      padding: const EdgeInsets.fromLTRB(12, 0, 12, 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Divider(height: 1),
          const SizedBox(height: 10),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final entry in entries)
                InputChip(
                  label: Text(formatCurrency(entry.unitPrice)),
                  onDeleted: () => provider.removeItem(entry.id),
                  deleteButtonTooltipMessage: l10n.removeItem,
                  deleteIcon: const Icon(AppIcons.close, size: 17),
                ),
            ],
          ),
        ],
      ),
    );
  }
}
