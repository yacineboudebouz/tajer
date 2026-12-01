import 'dart:async';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/theme/app_icons.dart';
import '../../data/models/sale.dart';
import '../../l10n/app_localizations.dart';
import '../../providers/sales_provider.dart';
import '../../providers/settings_provider.dart';
import '../../widgets/common/empty_state.dart';
import '../../widgets/common/pos_action_button.dart';
import '../../widgets/common/shimmer_loading.dart';
import 'sales_day_group.dart';
import '../../widgets/common/tajer_app_bar.dart';

class SalesHistoryScreen extends StatefulWidget {
  const SalesHistoryScreen({super.key});

  @override
  State<SalesHistoryScreen> createState() => _SalesHistoryScreenState();
}

class _SalesHistoryScreenState extends State<SalesHistoryScreen> {
  final TextEditingController _searchController = TextEditingController();
  final ScrollController _scrollController = ScrollController();
  Timer? _searchDebounce;
  bool _initialized = false;

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_loadMoreIfNeeded);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_initialized) return;
    _searchController.text = context.read<SalesProvider>().searchQuery;
    _initialized = true;
  }

  @override
  void dispose() {
    _searchDebounce?.cancel();
    _searchController.dispose();
    _scrollController
      ..removeListener(_loadMoreIfNeeded)
      ..dispose();
    super.dispose();
  }

  void _loadMoreIfNeeded() {
    if (_scrollController.position.extentAfter < 400) {
      context.read<SalesProvider>().loadMoreSales();
    }
  }

  void _onSearchChanged(String value) {
    _searchDebounce?.cancel();
    _searchDebounce = Timer(const Duration(milliseconds: 300), () {
      if (mounted) context.read<SalesProvider>().searchSales(value);
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final formatCurrency = context.read<SettingsProvider>().formatCurrency;

    return Scaffold(
      appBar: TajerAppBar(
        title: Text(l10n.salesTitle),
        actions: const [PosActionButton()],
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
              onChanged: _onSearchChanged,
            ),
          ),
          Expanded(
            child: Consumer<SalesProvider>(
              builder: (context, salesProvider, _) {
                if (salesProvider.isLoading) {
                  return const ShimmerCardList();
                }

                final sales = salesProvider.sales;

                if (sales.isEmpty) {
                  if (salesProvider.searchQuery.isNotEmpty) {
                    return EmptyState(
                      icon: AppIcons.search,
                      message: l10n.noResults(salesProvider.searchQuery),
                    );
                  }
                  return EmptyState(
                    icon: AppIcons.sales,
                    message: l10n.noSales,
                  );
                }

                final groupedSales = _groupSalesByDate(sales);

                return RefreshIndicator(
                  onRefresh: salesProvider.loadSales,
                  child: ListView.builder(
                    controller: _scrollController,
                    physics: const AlwaysScrollableScrollPhysics(),
                    padding: const EdgeInsets.all(8),
                    itemCount:
                        groupedSales.length +
                        (salesProvider.isLoadingMore ? 1 : 0),
                    itemBuilder: (context, index) {
                      if (index == groupedSales.length) {
                        return const SalesPageLoadingIndicator();
                      }
                      final dateKey = groupedSales.keys.elementAt(index);
                      final daySales = groupedSales[dateKey]!;

                      return SalesDayGroup(
                        dateLabel: _formatDateHeader(context, dateKey),
                        sales: daySales,
                        formatCurrency: formatCurrency,
                      );
                    },
                  ),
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
