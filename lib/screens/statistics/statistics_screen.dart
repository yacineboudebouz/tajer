import 'package:flutter/material.dart';
import 'package:intl/intl.dart' show DateFormat;
import 'package:provider/provider.dart';

import '../../core/theme/app_icons.dart';
import '../../core/utils/digits.dart';
import '../../core/utils/page_transitions.dart';
import '../../l10n/app_localizations.dart';
import '../../providers/sales_provider.dart';
import '../../providers/settings_provider.dart';
import '../../widgets/common/animated_counter.dart';
import '../../widgets/common/empty_state.dart';
import '../../widgets/common/loading_indicator.dart';
import '../../widgets/common/paper_header.dart';
import '../pos/pos_screen.dart';
import 'daily_revenue_chart.dart';
import 'statistics_kpi_panel.dart';

class StatisticsScreen extends StatelessWidget {
  const StatisticsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final paper = PaperPalette.of(context);

    return Scaffold(
      backgroundColor: paper.bg,
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 10, 20, 0),
              child: PaperHeader(
                onOpenPos: () => Navigator.push(
                  context,
                  workspaceRoute((_) => const PosScreen()),
                ),
              ),
            ),
            Expanded(
              child: Consumer<SalesProvider>(
                builder: (context, provider, _) {
                  if (provider.isSummaryLoading && !provider.hasSales) {
                    return const LoadingIndicator();
                  }
                  if (!provider.hasSales) {
                    final l10n = AppLocalizations.of(context)!;
                    return EmptyState(
                      icon: AppIcons.statistics,
                      message: l10n.noStatistics,
                    );
                  }

                  final formatCurrency = context
                      .read<SettingsProvider>()
                      .formatCurrency;
                  return _StatisticsContent(
                    provider: provider,
                    formatCurrency: formatCurrency,
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _StatisticsContent extends StatelessWidget {
  final SalesProvider provider;
  final String Function(double) formatCurrency;

  const _StatisticsContent({
    required this.provider,
    required this.formatCurrency,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final paper = PaperPalette.of(context);
    final localeName = Localizations.localeOf(context).toLanguageTag();

    final summary = provider.summary;
    final todayRevenue = summary.todayRevenue;
    final todayCount = summary.todaySalesCount;

    final points = summary.dailySales;
    final sevenDayAverage = points.isEmpty
        ? 0.0
        : points.fold<double>(0, (sum, p) => sum + p.revenue) / points.length;
    final delta = sevenDayAverage <= 0
        ? 0
        : ((todayRevenue - sevenDayAverage) / sevenDayAverage * 100).round();
    final deltaText = delta >= 0 ? '+$delta' : '$delta';

    final averageSale = todayCount > 0 ? todayRevenue / todayCount : 0.0;

    final dateLine = paperSmallCaps(
      context,
      '${Digits.toLatin(DateFormat.yMMMMd(localeName).format(DateTime.now()))}'
      ' · ${l10n.todayRevenue}',
    );

    return RefreshIndicator(
      color: paper.ink,
      backgroundColor: paper.card,
      onRefresh: provider.refreshSummary,
      child: SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 28),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              dateLine,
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
              value: todayRevenue,
              formatter: formatCurrency,
              style: paperDisplayStyle(
                context,
                size: 38,
                weight: FontWeight.w600,
                color: paper.ink,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              '${l10n.salesTodayCount(todayCount)} · '
              '${l10n.vsSevenDayAvg(deltaText)}',
              style: paperBodyStyle(
                context,
                size: 13,
                weight: FontWeight.w400,
                color: paper.muted,
              ),
            ),
            const SizedBox(height: 22),
            StatisticsKpiPanel(
              weekRevenue: summary.weekRevenue,
              monthRevenue: summary.monthRevenue,
              averageSale: averageSale,
              totalSalesCount: summary.totalSalesCount,
              formatCurrency: formatCurrency,
            ),
            const SizedBox(height: 14),
            DailyRevenueChart(
              points: summary.dailySales,
              formatCurrency: formatCurrency,
            ),
          ],
        ),
      ),
    );
  }
}
