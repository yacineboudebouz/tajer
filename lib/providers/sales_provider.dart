import 'package:flutter/material.dart';
import 'package:uuid/uuid.dart';
import '../data/models/cart.dart';
import '../data/models/sale.dart';
import '../data/models/sale_item.dart';
import '../data/models/enums.dart';
import '../data/datasources/database_helper.dart';

class SalesProvider extends ChangeNotifier {
  List<Sale> _sales = [];
  bool _isLoading = false;
  String? _error;
  int _nextSaleNumber = 1;

  List<Sale> get sales => _sales;
  bool get isLoading => _isLoading;
  String? get error => _error;

  SalesProvider() {
    loadSales();
  }

  Future<void> loadSales() async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final db = await DatabaseHelper().database;

      final numberResult = await db.rawQuery(
        'SELECT MAX(saleNumber) as maxNumber FROM sales',
      );
      _nextSaleNumber = (numberResult.first['maxNumber'] as int? ?? 0) + 1;

      final saleResults = await db.query('sales', orderBy: 'createdAt DESC');

      _sales = [];
      for (final saleJson in saleResults) {
        final saleId = saleJson['id'] as String;
        final itemResults = await db.query(
          'sale_items',
          where: 'saleId = ?',
          whereArgs: [saleId],
        );
        final items = itemResults.map((e) => SaleItem.fromJson(e)).toList();
        _sales.add(Sale.fromJson(saleJson, items: items));
      }
    } catch (e) {
      _error = e.toString();
    }

    _isLoading = false;
    notifyListeners();
  }

  Future<Sale?> createSaleFromCart(Cart cart, double receivedAmount) async {
    if (cart.items.isEmpty) return null;

    final change = receivedAmount - cart.total;
    if (change < 0) return null;

    final saleId = const Uuid().v4();
    final saleItems = cart.items.map((item) {
      return SaleItem(
        id: const Uuid().v4(),
        saleId: saleId,
        productId: item.productId,
        productName: item.productName,
        unitPrice: item.unitPrice,
        quantity: item.quantity,
        subtotal: item.subtotal,
        isManualPrice: item.isManualPrice,
        manualItemName: item.manualItemName,
      );
    }).toList();

    final sale = Sale(
      id: saleId,
      saleNumber: _nextSaleNumber,
      totalAmount: cart.total,
      receivedAmount: receivedAmount,
      changeAmount: change,
      status: SaleStatus.completed,
      items: saleItems,
      createdAt: DateTime.now(),
    );

    try {
      final db = await DatabaseHelper().database;
      await db.insert('sales', sale.toJson());

      for (final item in saleItems) {
        await db.insert('sale_items', item.toJson());
      }

      _sales.insert(0, sale);
      _nextSaleNumber++;
      notifyListeners();
      return sale;
    } catch (e) {
      _error = e.toString();
      notifyListeners();
      return null;
    }
  }

  Sale? getSaleById(String id) {
    try {
      return _sales.firstWhere((s) => s.id == id);
    } catch (_) {
      return null;
    }
  }

  List<Sale> getSalesByDateRange(DateTime start, DateTime end) {
    return _sales.where((s) {
      return s.createdAt.isAfter(start) && s.createdAt.isBefore(end);
    }).toList();
  }

  List<Sale> getTodaySales() {
    final now = DateTime.now();
    final startOfDay = DateTime(now.year, now.month, now.day);
    final endOfDay = startOfDay.add(const Duration(days: 1));
    return getSalesByDateRange(startOfDay, endOfDay);
  }

  List<Sale> getThisWeekSales() {
    final now = DateTime.now();
    final startOfWeek = now.subtract(Duration(days: now.weekday - 1));
    final start = DateTime(
      startOfWeek.year,
      startOfWeek.month,
      startOfWeek.day,
    );
    return getSalesByDateRange(start, now.add(const Duration(days: 1)));
  }

  List<Sale> getThisMonthSales() {
    final now = DateTime.now();
    final startOfMonth = DateTime(now.year, now.month, 1);
    return getSalesByDateRange(startOfMonth, now.add(const Duration(days: 1)));
  }

  double getTodayRevenue() {
    return getTodaySales().fold(0, (sum, sale) => sum + sale.totalAmount);
  }

  double getWeekRevenue() {
    return getThisWeekSales().fold(0, (sum, sale) => sum + sale.totalAmount);
  }

  double getMonthRevenue() {
    return getThisMonthSales().fold(0, (sum, sale) => sum + sale.totalAmount);
  }

  int getTodaySalesCount() {
    return getTodaySales().length;
  }

  int getWeekSalesCount() {
    return getThisWeekSales().length;
  }

  int getMonthSalesCount() {
    return getThisMonthSales().length;
  }

  List<MapEntry<String, int>> getTopSellingProducts({int limit = 5}) {
    final productCounts = <String, int>{};

    for (final sale in _sales) {
      for (final item in sale.items) {
        if (item.isOtherAmount) continue;
        final key = '${item.productName} (${item.unitPrice})';
        productCounts[key] = (productCounts[key] ?? 0) + item.quantity;
      }
    }

    final sorted = productCounts.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));

    return sorted.take(limit).toList();
  }

  List<Sale> searchSales(String query) {
    if (query.isEmpty) return _sales;
    return _sales.where((s) {
      return s.saleNumber.toString().contains(query) ||
          s.items.any(
            (item) =>
                item.productName.toLowerCase().contains(query.toLowerCase()),
          );
    }).toList();
  }

  Future<void> deleteSale(String id) async {
    try {
      final db = await DatabaseHelper().database;
      await db.delete('sale_items', where: 'saleId = ?', whereArgs: [id]);
      await db.delete('sales', where: 'id = ?', whereArgs: [id]);
      _sales.removeWhere((s) => s.id == id);
      notifyListeners();
    } catch (e) {
      _error = e.toString();
      notifyListeners();
    }
  }
}
