import 'package:flutter/material.dart';
import 'package:intl/intl.dart' show DateFormat, NumberFormat;

import '../../l10n/app_localizations.dart';
import '../../widgets/common/animated_counter.dart';

class StatisticsKpiPanel extends StatelessWidget {
  final double todayRevenue;
  final double weekRevenue;
  final double monthRevenue;
  final int todaySalesCount;
  final int totalSalesCount;
  final String Function(double) formatCurrency;

  const StatisticsKpiPanel({
    super.key,
    required this.todayRevenue,
    required this.weekRevenue,
    required this.monthRevenue,
    required this.todaySalesCount,
    required this.totalSalesCount,
    required this.formatCurrency,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final averageSale = todaySalesCount == 0
        ? 0.0
        : todayRevenue / todaySalesCount;

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: theme.colorScheme.surface,
        border: Border.all(color: theme.colorScheme.outlineVariant),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _TodaySummary(
            revenue: todayRevenue,
            salesCount: todaySalesCount,
            formatCurrency: formatCurrency,
          ),
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 20),
            child: Divider(height: 1),
          ),
          LayoutBuilder(
            builder: (context, constraints) {
              final columns = constraints.maxWidth >= 700 ? 4 : 2;
              const gap = 20.0;
              final width =
                  (constraints.maxWidth - gap * (columns - 1)) / columns;
              return Wrap(
                spacing: gap,
                runSpacing: 20,
                children: [
                  SizedBox(
                    width: width,
                    child: _MetricCell(
                      label: AppLocalizations.of(context)!.weekRevenue,
                      value: formatCurrency(weekRevenue),
                    ),
                  ),
                  SizedBox(
                    width: width,
                    child: _MetricCell(
                      label: AppLocalizations.of(context)!.monthRevenue,
                      value: formatCurrency(monthRevenue),
                    ),
                  ),
                  SizedBox(
                    width: width,
                    child: _MetricCell(
                      label: AppLocalizations.of(context)!.averageSale,
                      value: formatCurrency(averageSale),
                    ),
                  ),
                  SizedBox(
                    width: width,
                    child: _MetricCell(
                      label: AppLocalizations.of(context)!.allTimeSales,
                      value: NumberFormat.decimalPattern(
                        Localizations.localeOf(context).toLanguageTag(),
                      ).format(totalSalesCount),
                    ),
                  ),
                ],
              );
            },
          ),
        ],
      ),
    );
  }
}

class _TodaySummary extends StatelessWidget {
  final double revenue;
  final int salesCount;
  final String Function(double) formatCurrency;

  const _TodaySummary({
    required this.revenue,
    required this.salesCount,
    required this.formatCurrency,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final locale = Localizations.localeOf(context).toLanguageTag();
    final date = DateFormat.yMMMMd(locale).format(DateTime.now());

    return LayoutBuilder(
      builder: (context, constraints) {
        final revenueBlock = Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              date,
              style: theme.textTheme.labelMedium?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              l10n.todayRevenue,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 2),
            FittedBox(
              fit: BoxFit.scaleDown,
              alignment: AlignmentDirectional.centerStart,
              child: AnimatedCounter(
                value: revenue,
                formatter: formatCurrency,
                style: theme.textTheme.headlineLarge?.copyWith(
                  fontWeight: FontWeight.w900,
                  letterSpacing: -0.8,
                ),
              ),
            ),
          ],
        );
        final salesBlock = _TodaySalesCount(count: salesCount);

        if (constraints.maxWidth >= 500) {
          return Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Expanded(child: revenueBlock),
              const SizedBox(width: 24),
              salesBlock,
            ],
          );
        }
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [revenueBlock, const SizedBox(height: 20), salesBlock],
        );
      },
    );
  }
}

class _TodaySalesCount extends StatelessWidget {
  final int count;

  const _TodaySalesCount({required this.count});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          count.toString(),
          style: theme.textTheme.headlineSmall?.copyWith(
            color: theme.colorScheme.primary,
            fontWeight: FontWeight.w900,
            fontFeatures: const [FontFeature.tabularFigures()],
          ),
        ),
        Text(
          l10n.salesToday,
          style: theme.textTheme.labelMedium?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
      ],
    );
  }
}

class _MetricCell extends StatelessWidget {
  final String label;
  final String value;

  const _MetricCell({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: theme.textTheme.labelMedium?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
        const SizedBox(height: 5),
        Text(
          value,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: theme.textTheme.titleMedium?.copyWith(
            fontWeight: FontWeight.w800,
            fontFeatures: const [FontFeature.tabularFigures()],
          ),
        ),
      ],
    );
  }
}
