import 'package:flutter/material.dart';
import 'package:intl/intl.dart' show NumberFormat;

import '../../core/utils/digits.dart';
import '../../l10n/app_localizations.dart';
import '../../widgets/common/animated_counter.dart';
import '../../widgets/common/paper_header.dart';

/// The four headline figures under today's revenue: stored as a 2×2 grid of
/// paper cards, label small-caps above a serif value.
class StatisticsKpiPanel extends StatelessWidget {
  final double weekRevenue;
  final double monthRevenue;
  final double averageSale;
  final int totalSalesCount;
  final String Function(double) formatCurrency;

  const StatisticsKpiPanel({
    super.key,
    required this.weekRevenue,
    required this.monthRevenue,
    required this.averageSale,
    required this.totalSalesCount,
    required this.formatCurrency,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final paper = PaperPalette.of(context);
    final localeName = Localizations.localeOf(context).toLanguageTag();
    String countFormatter(double value) => Digits.toLatin(
      NumberFormat.decimalPattern(localeName).format(value.toInt()),
    );

    return Column(
      children: [
        Row(
          children: [
            Expanded(
              child: _KpiCard(
                paper: paper,
                label: paperSmallCaps(context, l10n.weeklyRevenue),
                value: weekRevenue,
                formatter: formatCurrency,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _KpiCard(
                paper: paper,
                label: paperSmallCaps(context, l10n.monthlyRevenue),
                value: monthRevenue,
                formatter: formatCurrency,
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: _KpiCard(
                paper: paper,
                label: paperSmallCaps(context, l10n.averageSale),
                value: averageSale,
                formatter: formatCurrency,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _KpiCard(
                paper: paper,
                label: paperSmallCaps(context, l10n.allTimeSales),
                value: totalSalesCount.toDouble(),
                formatter: countFormatter,
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class _KpiCard extends StatelessWidget {
  final PaperPalette paper;
  final String label;
  final double value;
  final String Function(double) formatter;

  const _KpiCard({
    required this.paper,
    required this.label,
    required this.value,
    required this.formatter,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: paper.card,
        border: Border.all(color: paper.border),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: paperBodyStyle(
              context,
              size: 11,
              weight: FontWeight.w600,
              color: paper.muted,
              letterSpacing: paperCapsSpacing(context),
            ),
          ),
          const SizedBox(height: 10),
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: AlignmentDirectional.centerStart,
            child: AnimatedCounter(
              value: value,
              formatter: formatter,
              style: paperDisplayStyle(
                context,
                size: 24,
                weight: FontWeight.w600,
                color: paper.ink,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
