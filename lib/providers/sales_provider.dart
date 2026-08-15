import 'package:flutter/material.dart';

import '../data/models/cart.dart';
import '../data/models/sale.dart';
import '../data/models/sales_summary.dart';
import '../data/repositories/sales_repository.dart';

class SalesProvider extends ChangeNotifier {
  static const int pageSize = 30;

  final SalesRepository _repository;
  List<Sale> _sales = [];
  SalesSummary _summary = SalesSummary.empty;
  bool _isLoading = false;
  bool _isLoadingMore = false;
  bool _isSummaryLoading = false;
  bool _hasMore = true;
  String? _error;
  String _searchQuery = '';
  int _requestId = 0;

  SalesProvider({SalesRepository? repository})
    : _repository = repository ?? SalesRepository() {
    loadSales();
  }

  List<Sale> get sales => List.unmodifiable(_sales);
  SalesSummary get summary => _summary;
  bool get isLoading => _isLoading;
  bool get isLoadingMore => _isLoadingMore;
  bool get isSummaryLoading => _isSummaryLoading;
  bool get hasMore => _hasMore;
  String? get error => _error;
  String get searchQuery => _searchQuery;
  bool get hasSales => _summary.totalSalesCount > 0;

  Future<void> loadSales() async {
    await Future.wait([_loadFirstPage(), refreshSummary()]);
  }

  Future<void> _loadFirstPage() async {
    final requestId = ++_requestId;
    _isLoading = true;
    _isLoadingMore = false;
    _error = null;
    notifyListeners();

    try {
      final page = await _repository.fetchSalesPage(
        limit: pageSize,
        searchQuery: _searchQuery,
      );
      if (requestId != _requestId) return;
      _sales = page.items;
      _hasMore = page.hasMore;
    } catch (error) {
      if (requestId == _requestId) _error = error.toString();
    } finally {
      if (requestId == _requestId) {
        _isLoading = false;
        notifyListeners();
      }
    }
  }

  Future<void> loadMoreSales() async {
    if (_isLoading || _isLoadingMore || !_hasMore || _sales.isEmpty) return;
    final requestId = _requestId;
    _isLoadingMore = true;
    notifyListeners();

    try {
      final page = await _repository.fetchSalesPage(
        limit: pageSize,
        before: _sales.last,
        searchQuery: _searchQuery,
      );
      if (requestId != _requestId) return;
      _sales.addAll(page.items);
      _hasMore = page.hasMore;
    } catch (error) {
      if (requestId == _requestId) _error = error.toString();
    } finally {
      if (requestId == _requestId) {
        _isLoadingMore = false;
        notifyListeners();
      }
    }
  }

  Future<void> searchSales(String query) async {
    final normalized = query.trim();
    if (_searchQuery == normalized) return;
    _searchQuery = normalized;
    await _loadFirstPage();
  }

  Future<Sale?> createSaleFromCart(Cart cart, double receivedAmount) async {
    if (cart.items.isEmpty || receivedAmount < cart.total) return null;
    _error = null;
    try {
      final sale = await _repository.createSale(cart, receivedAmount);
      if (_searchQuery.isEmpty) {
        _sales.insert(0, sale);
      } else {
        await _loadFirstPage();
      }
      await refreshSummary();
      notifyListeners();
      return sale;
    } catch (error) {
      _error = error.toString();
      notifyListeners();
      return null;
    }
  }

  Future<void> refreshSummary() async {
    _isSummaryLoading = true;
    notifyListeners();
    try {
      _summary = await _repository.fetchSummary();
    } catch (error) {
      _error = error.toString();
    } finally {
      _isSummaryLoading = false;
      notifyListeners();
    }
  }

  Sale? getSaleById(String id) {
    return _sales.where((sale) => sale.id == id).firstOrNull;
  }

  double getTodayRevenue() => _summary.todayRevenue;
  double getWeekRevenue() => _summary.weekRevenue;
  double getMonthRevenue() => _summary.monthRevenue;
  int getTodaySalesCount() => _summary.todaySalesCount;
  int getWeekSalesCount() => _summary.weekSalesCount;
  int getMonthSalesCount() => _summary.monthSalesCount;

  List<TopSellingProduct> getTopSellingProducts() {
    return _summary.topProducts;
  }

  Future<void> deleteSale(String id) async {
    _error = null;
    try {
      await _repository.deleteSale(id);
      await loadSales();
    } catch (error) {
      _error = error.toString();
      notifyListeners();
    }
  }
}
