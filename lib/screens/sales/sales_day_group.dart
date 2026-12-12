import 'package:flutter/material.dart';
import 'package:intl/intl.dart' show DateFormat;

import '../../core/utils/digits.dart';
import '../../core/utils/page_transitions.dart';
import '../../data/models/sale.dart';
import '../../l10n/app_localizations.dart';
import '../../widgets/common/paper_header.dart';
import 'sale_detail_screen.dart';

/// One day's sales in the ledger: a small-caps date header with the day's
/// total at the trailing edge, then flat rows separated by hairlines.
class SalesDayGroup extends StatelessWidget {
  final String dateLabel;
  final List<Sale> sales;
  final String Function(double) formatCurrency;

  /// Whether a hairline should follow this group's last row (it should,
  /// unless this is the final group on screen).
  final bool dividerAfterLastRow;

  const SalesDayGroup({
    super.key,
    required this.dateLabel,
    required this.sales,
    required this.formatCurrency,
    this.dividerAfterLastRow = true,
  });

  @override
  Widget build(BuildContext context) {
    final paper = PaperPalette.of(context);
    final dayTotal = sales.fold<double>(
      0,
      (sum, sale) => sum + sale.totalAmount,
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(top: 18, bottom: 2),
          child: Row(
            children: [
              Text(
                dateLabel,
                style: paperBodyStyle(
                  context,
                  size: 11,
                  weight: FontWeight.w600,
                  color: paper.muted,
                  letterSpacing: paperCapsSpacing(context),
                ),
              ),
              const Spacer(),
              Text(
                formatCurrency(dayTotal),
                style: paperBodyStyle(
                  context,
                  size: 12.5,
                  weight: FontWeight.w500,
                  color: paper.muted,
                ).copyWith(fontFeatures: const [FontFeature.tabularFigures()]),
              ),
            ],
          ),
        ),
        for (var index = 0; index < sales.length; index++) ...[
          SaleHistoryTile(sale: sales[index], formatCurrency: formatCurrency),
          if (index < sales.length - 1 || dividerAfterLastRow)
            Divider(height: 1, thickness: 1, color: paper.border),
        ],
      ],
    );
  }
}

class SaleHistoryTile extends StatelessWidget {
  final Sale sale;
  final String Function(double) formatCurrency;

  const SaleHistoryTile({
    super.key,
    required this.sale,
    required this.formatCurrency,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final paper = PaperPalette.of(context);
    final isRtl = Directionality.of(context) == TextDirection.rtl;

    return InkWell(
      onTap: () => Navigator.push(
        context,
        detailRoute((_) => SaleDetailScreen(sale: sale)),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 13),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    l10n.saleNumber(sale.saleNumber),
                    style: paperBodyStyle(
                      context,
                      size: 16,
                      weight: FontWeight.w600,
                      color: paper.ink,
                    ),
                  ),
                  const SizedBox(height: 3),
                  Text(
                    _subtitle(context, l10n),
                    style: TextStyle(
                      fontFamily: 'monospace',
                      fontSize: 12,
                      color: paper.muted,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 10),
            Text(
              formatCurrency(sale.totalAmount),
              style: paperBodyStyle(
                context,
                size: 16,
                weight: FontWeight.w600,
                color: paper.ink,
              ).copyWith(fontFeatures: const [FontFeature.tabularFigures()]),
            ),
            const SizedBox(width: 2),
            Transform.flip(
              flipX: isRtl,
              child: Icon(
                Icons.keyboard_arrow_right,
                size: 18,
                color: paper.muted,
              ),
            ),
          ],
        ),
      ),
    );
  }

  String _subtitle(BuildContext context, AppLocalizations l10n) {
    final locale = Localizations.localeOf(context).toLanguageTag();
    final time = Digits.toLatin(DateFormat.Hm(locale).format(sale.createdAt));
    return '$time · ${l10n.itemsCount(sale.items.length)}';
  }
}

class SalesPageLoadingIndicator extends StatelessWidget {
  const SalesPageLoadingIndicator({super.key});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Center(
        child: CircularProgressIndicator(color: PaperPalette.of(context).ink),
      ),
    );
  }
}
