import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/theme/app_icons.dart';
import '../../data/models/sales_summary.dart';
import '../../l10n/app_localizations.dart';
import '../../providers/sales_provider.dart';
import '../../providers/settings_provider.dart';
import '../../widgets/common/empty_state.dart';
import '../../widgets/common/loading_indicator.dart';
import '../../widgets/common/pos_action_button.dart';
import 'daily_revenue_chart.dart';
import 'statistics_kpi_panel.dart';
import 'statistics_top_products.dart';
import '../../widgets/common/tajer_app_bar.dart';

class StatisticsScreen extends StatelessWidget {
  const StatisticsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final isRefreshing = context.select<SalesProvider, bool>(
      (provider) => provider.isSummaryLoading,
    );

    return Scaffold(
      appBar: TajerAppBar(
        title: Text(l10n.statistics),
        actions: [
          IconButton(
            onPressed: isRefreshing
                ? null
                : context.read<SalesProvider>().refreshSummary,
            tooltip: l10n.refreshData,
            icon: isRefreshing
                ? const SizedBox.square(
                    dimension: 20,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : const Icon(AppIcons.refresh),
          ),
          const PosActionButton(),
        ],
      ),
      body: Consumer<SalesProvider>(
        builder: (context, provider, _) {
          if (provider.isSummaryLoading && !provider.hasSales) {
            return const LoadingIndicator();
          }
          if (!provider.hasSales) {
            return EmptyState(
              icon: AppIcons.statistics,
              message: l10n.noStatistics,
            );
          }

          final formatCurrency = context
              .read<SettingsProvider>()
              .formatCurrency;
          return _StatisticsContent(
            summary: provider.summary,
            formatCurrency: formatCurrency,
            onRefresh: provider.refreshSummary,
          );
        },
      ),
    );
  }
}

class _StatisticsContent extends StatelessWidget {
  final SalesSummary summary;
  final String Function(double) formatCurrency;
  final Future<void> Function() onRefresh;

  const _StatisticsContent({
    required this.summary,
    required this.formatCurrency,
    required this.onRefresh,
  });

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final useColumns = constraints.maxWidth >= 820;
        return RefreshIndicator(
          onRefresh: onRefresh,
          child: SingleChildScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 32),
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 1120),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    StatisticsKpiPanel(
                      todayRevenue: summary.todayRevenue,
                      weekRevenue: summary.weekRevenue,
                      monthRevenue: summary.monthRevenue,
                      todaySalesCount: summary.todaySalesCount,
                      totalSalesCount: summary.totalSalesCount,
                      formatCurrency: formatCurrency,
                    ),
                    const SizedBox(height: 16),
                    if (useColumns)
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(
                            flex: 13,
                            child: DailyRevenueChart(
                              points: summary.dailySales,
                              formatCurrency: formatCurrency,
                            ),
                          ),
                          const SizedBox(width: 16),
                          Expanded(
                            flex: 7,
                            child: StatisticsTopProducts(
                              products: summary.topProducts,
                            ),
                          ),
                        ],
                      )
                    else ...[
                      DailyRevenueChart(
                        points: summary.dailySales,
                        formatCurrency: formatCurrency,
                      ),
                      const SizedBox(height: 16),
                      StatisticsTopProducts(products: summary.topProducts),
                    ],
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}
