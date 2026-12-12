import 'dart:async';

import 'package:flutter/material.dart';
import 'package:intl/intl.dart' show DateFormat;
import 'package:provider/provider.dart';

import '../../core/theme/app_icons.dart';
import '../../core/utils/digits.dart';
import '../../core/utils/page_transitions.dart';
import '../../data/models/sale.dart';
import '../../l10n/app_localizations.dart';
import '../../providers/sales_provider.dart';
import '../../providers/settings_provider.dart';
import '../../widgets/common/empty_state.dart';
import '../../widgets/common/paper_header.dart';
import '../../widgets/common/shimmer_loading.dart';
import '../pos/pos_screen.dart';
import 'sales_day_group.dart';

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

  void _openPos() =>
      Navigator.push(context, workspaceRoute((_) => const PosScreen()));

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final paper = PaperPalette.of(context);
    final formatCurrency = context.read<SettingsProvider>().formatCurrency;
    final todayCount = context.select<SalesProvider, int>(
      (provider) => provider.getTodaySalesCount(),
    );
    final todayText = paperIsAr(context)
        ? '$todayCount ${l10n.today}'
        : '$todayCount ${l10n.today}'.toLowerCase();

    return Scaffold(
      backgroundColor: paper.bg,
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 10, 20, 0),
              child: PaperHeader(onOpenPos: _openPos),
            ),
            const SizedBox(height: 20),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        paperSmallCaps(context, l10n.ledger),
                        style: paperBodyStyle(
                          context,
                          size: 11,
                          weight: FontWeight.w600,
                          color: paper.muted,
                          letterSpacing: paperCapsSpacing(context),
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        l10n.salesTitle,
                        style: paperDisplayStyle(
                          context,
                          size: 30,
                          weight: FontWeight.w600,
                          color: paper.ink,
                        ),
                      ),
                    ],
                  ),
                  const Spacer(),
                  Padding(
                    padding: const EdgeInsets.only(bottom: 6),
                    child: Text(
                      todayText,
                      style:
                          paperBodyStyle(
                            context,
                            size: 12.5,
                            weight: FontWeight.w400,
                            color: paper.muted,
                          ).copyWith(
                            fontFeatures: const [FontFeature.tabularFigures()],
                          ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: TextField(
                controller: _searchController,
                onChanged: _onSearchChanged,
                style: paperBodyStyle(
                  context,
                  size: 14.5,
                  weight: FontWeight.w400,
                  color: paper.ink,
                ),
                decoration: InputDecoration(
                  hintText: l10n.searchSaleOrItem,
                  hintStyle: paperBodyStyle(
                    context,
                    size: 14.5,
                    weight: FontWeight.w400,
                    color: paper.muted,
                  ),
                  filled: true,
                  fillColor: paper.card,
                  prefixIcon: Icon(
                    AppIcons.search,
                    size: 18,
                    color: paper.muted,
                  ),
                  isDense: true,
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 13,
                  ),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(16),
                    borderSide: BorderSide(color: paper.border),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(16),
                    borderSide: BorderSide(color: paper.border),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(16),
                    borderSide: BorderSide(
                      color: paper.ink.withValues(alpha: 0.35),
                    ),
                  ),
                ),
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

                  final groups = _groupSalesByDate(sales).entries.toList();

                  return RefreshIndicator(
                    color: paper.ink,
                    backgroundColor: paper.card,
                    onRefresh: salesProvider.loadSales,
                    child: ListView.builder(
                      controller: _scrollController,
                      physics: const AlwaysScrollableScrollPhysics(),
                      padding: const EdgeInsets.fromLTRB(20, 2, 20, 20),
                      itemCount:
                          groups.length + (salesProvider.isLoadingMore ? 1 : 0),
                      itemBuilder: (context, index) {
                        if (index == groups.length) {
                          return const SalesPageLoadingIndicator();
                        }
                        final group = groups[index];
                        return SalesDayGroup(
                          dateLabel: _formatDateHeader(context, group.key),
                          sales: group.value,
                          formatCurrency: formatCurrency,
                          dividerAfterLastRow: index < groups.length - 1,
                        );
                      },
                    ),
                  );
                },
              ),
            ),
          ],
        ),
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

    final locale = Localizations.localeOf(context).toLanguageTag();
    final datePart = Digits.toLatin(DateFormat.MMMd(locale).format(date));

    final String? word;
    if (date == today) {
      word = l10n.today;
    } else if (date == yesterday) {
      word = l10n.yesterday;
    } else {
      word = null;
    }

    final text = word == null ? datePart : '$word · $datePart';
    return paperSmallCaps(context, text);
  }
}
