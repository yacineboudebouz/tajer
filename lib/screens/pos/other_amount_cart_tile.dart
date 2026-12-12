import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_icons.dart';
import '../../core/utils/animation_utils.dart';
import '../../data/models/cart_item.dart';
import '../../l10n/app_localizations.dart';
import '../../providers/cart_provider.dart';
import '../../providers/settings_provider.dart';

bool _isAr(BuildContext context) =>
    Localizations.localeOf(context).languageCode == 'ar';

String _bodyFont(BuildContext context) => _isAr(context) ? 'Cairo' : 'Inter';

TextStyle _rowStyle(
  BuildContext context, {
  required double size,
  required FontWeight weight,
  required Color color,
}) => TextStyle(
  fontFamily: _bodyFont(context),
  fontSize: size,
  fontWeight: weight,
  color: color,
  fontFeatures: const [FontFeature.tabularFigures()],
);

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
    final dark = Theme.of(context).brightness == Brightness.dark;
    final ink = dark ? AppColors.inkDark : AppColors.ink;
    final muted = dark ? AppColors.warmMutedDark : AppColors.warmMuted;
    final chipBg = dark ? AppColors.navPillDark : AppColors.navPill;
    final chipFg = dark ? AppColors.inkDark : AppColors.ink;
    final l10n = AppLocalizations.of(context)!;
    final formatCurrency = context.read<SettingsProvider>().formatCurrency;
    final total = widget.entries.fold<double>(
      0,
      (sum, entry) => sum + entry.subtotal,
    );
    final equation = widget.entries
        .map((entry) => _formatNumber(context, entry.unitPrice))
        .join(' + ');
    final duration = context.reduceMotion ? Duration.zero : AppDurations.fast;

    return Column(
      children: [
        InkWell(
          onTap: () => setState(() => _expanded = !_expanded),
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 13),
            child: Row(
              children: [
                Container(
                  width: 38,
                  height: 38,
                  decoration: BoxDecoration(
                    color: chipBg,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(AppIcons.calculator, size: 19, color: chipFg),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        l10n.other,
                        style: _rowStyle(
                          context,
                          size: 15,
                          weight: FontWeight.w600,
                          color: ink,
                        ),
                      ),
                      const SizedBox(height: 3),
                      Text(
                        '${l10n.otherAmountsCount(widget.entries.length)}  ·  $equation',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: _rowStyle(
                          context,
                          size: 12.5,
                          weight: FontWeight.w400,
                          color: muted,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                Text(
                  formatCurrency(total),
                  style: _rowStyle(
                    context,
                    size: 15,
                    weight: FontWeight.w600,
                    color: ink,
                  ),
                ),
                const SizedBox(width: 4),
                AnimatedRotation(
                  turns: _expanded ? 0.5 : 0,
                  duration: duration,
                  child: Icon(AppIcons.expand, size: 18, color: muted),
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
    final dark = Theme.of(context).brightness == Brightness.dark;
    final border = dark ? AppColors.paperBorderDark : AppColors.paperBorder;
    final l10n = AppLocalizations.of(context)!;
    final provider = context.read<CartProvider>();
    final formatCurrency = context.read<SettingsProvider>().formatCurrency;

    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Divider(height: 1, thickness: 1, color: border),
          const SizedBox(height: 12),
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
