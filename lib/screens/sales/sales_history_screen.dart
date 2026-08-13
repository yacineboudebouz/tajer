import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/theme/app_icons.dart';
import '../../core/utils/page_transitions.dart';
import '../../data/models/sale.dart';
import '../../l10n/app_localizations.dart';
import '../../providers/sales_provider.dart';
import '../../providers/settings_provider.dart';
import '../../services/receipt_share.dart';
import '../../widgets/common/empty_state.dart';
import '../../widgets/common/shimmer_loading.dart';
import '../../widgets/common/staggered_entrance.dart';
import 'sale_detail_screen.dart';

class SalesHistoryScreen extends StatefulWidget {
  const SalesHistoryScreen({super.key});

  @override
  State<SalesHistoryScreen> createState() => _SalesHistoryScreenState();
}

class _SalesHistoryScreenState extends State<SalesHistoryScreen> {
  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = '';

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final formatCurrency =
        context.read<SettingsProvider>().formatCurrency;

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.salesTitle),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(8),
            child: TextField(
              controller: _searchController,
              decoration: InputDecoration(
                hintText: l10n.searchSales,
                prefixIcon: const Icon(AppIcons.search),
                isDense: true,
              ),
              onChanged: (value) {
                setState(() {
                  _searchQuery = value;
                });
              },
            ),
          ),
          Expanded(
            child: Consumer<SalesProvider>(
              builder: (context, salesProvider, _) {
                if (salesProvider.isLoading) {
                  return const ShimmerCardList();
                }

                var sales = salesProvider.sales;

                if (_searchQuery.isNotEmpty) {
                  sales = salesProvider.searchSales(_searchQuery);
                }

                if (sales.isEmpty) {
                  return EmptyState(
                    icon: AppIcons.sales,
                    message: l10n.noSales,
                  );
                }

                final groupedSales = _groupSalesByDate(sales);

                return ListView.builder(
                  padding: const EdgeInsets.all(8),
                  itemCount: groupedSales.length,
                  itemBuilder: (context, index) {
                    final dateKey = groupedSales.keys.elementAt(index);
                    final daySales = groupedSales[dateKey]!;

                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Padding(
                          padding: const EdgeInsets.symmetric(vertical: 8),
                          child: Text(
                            _formatDateHeader(context, dateKey),
                            style: theme.textTheme.titleSmall?.copyWith(
                              color: theme.colorScheme.primary,
                            ),
                          ),
                        ),
                        for (var i = 0; i < daySales.length; i++)
                          StaggeredEntrance(
                            index: i,
                            child: Card(
                              child: ListTile(
                                leading: CircleAvatar(
                                  child: Text('#${daySales[i].saleNumber}'),
                                ),
                                title: Text(
                                  l10n.saleNumber(daySales[i].saleNumber),
                                ),
                                subtitle: Text(
                                  '${daySales[i].items.length} ${l10n.saleItems.toLowerCase()}',
                                ),
                                trailing: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Text(
                                      formatCurrency(daySales[i].totalAmount),
                                      style: theme.textTheme.titleMedium?.copyWith(
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                    IconButton(
                                      icon: const Icon(AppIcons.share),
                                      tooltip: l10n.shareReceipt,
                                      onPressed: () =>
                                          shareReceipt(context, daySales[i]),
                                    ),
                                  ],
                                ),
                                onTap: () {
                                  Navigator.push(
                                    context,
                                    fadeSlideRoute((_) =>
                                        SaleDetailScreen(sale: daySales[i])),
                                  );
                                },
                              ),
                            ),
                          ),
                      ],
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Map<String, List<Sale>> _groupSalesByDate(List<Sale> sales) {
    final grouped = <String, List<Sale>>{};
    for (final sale in sales) {
      final date = sale.createdAt;
      final key = '${date.year}-${date.month}-${date.day}';
      grouped.putIfAbsent(key, () => []).add(sale);
    }
    return grouped;
  }

  String _formatDateHeader(BuildContext context, String dateKey) {
    final l10n = AppLocalizations.of(context)!;
    final parts = dateKey.split('-');
    final date = DateTime(
      int.parse(parts[0]),
      int.parse(parts[1]),
      int.parse(parts[2]),
    );

    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final yesterday = today.subtract(const Duration(days: 1));

    if (date == today) {
      return l10n.today;
    } else if (date == yesterday) {
      return l10n.yesterday;
    } else {
      return '${date.day}/${date.month}/${date.year}';
    }
  }
}