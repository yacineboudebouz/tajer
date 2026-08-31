import 'package:uuid/uuid.dart';

import '../../core/constants/app_constants.dart';
import '../datasources/database_helper.dart';
import '../models/cart.dart';
import '../models/enums.dart';
import '../models/page_result.dart';
import '../models/sale.dart';
import '../models/sale_item.dart';
import '../models/sales_summary.dart';

class SalesRepository {
  final DatabaseHelper _databaseHelper;

  SalesRepository({DatabaseHelper? databaseHelper})
    : _databaseHelper = databaseHelper ?? DatabaseHelper();

  Future<PageResult<Sale>> fetchSalesPage({
    required int limit,
    Sale? before,
    String searchQuery = '',
  }) async {
    final db = await _databaseHelper.database;
    final clauses = <String>[];
    final arguments = <Object?>[];
    final normalizedQuery = searchQuery.trim().toLowerCase();
    final isSearching = normalizedQuery.isNotEmpty;

    if (isSearching) {
      clauses.add(
        '(CAST(s.saleNumber AS TEXT) LIKE ? OR LOWER(si.productName) LIKE ?)',
      );
      final pattern = '%$normalizedQuery%';
      arguments.addAll([pattern, pattern]);
    }
    if (before != null) {
      clauses.add('(s.createdAt < ? OR (s.createdAt = ? AND s.id < ?))');
      final cursorDate = before.createdAt.toIso8601String();
      arguments.addAll([cursorDate, cursorDate, before.id]);
    }

    final where = clauses.isEmpty ? '' : 'WHERE ${clauses.join(' AND ')}';
    final distinct = isSearching ? 'DISTINCT' : '';
    final itemJoin = isSearching
        ? 'INNER JOIN sale_items si ON si.saleId = s.id'
        : '';
    arguments.add(limit + 1);
    final rows = await db.rawQuery('''
      SELECT $distinct s.*
      FROM sales s
      $itemJoin
      $where
      ORDER BY s.createdAt DESC, s.id DESC
      LIMIT ?
    ''', arguments);

    final hasMore = rows.length > limit;
    final saleRows = (hasMore ? rows.take(limit) : rows).toList();
    final itemsBySale = await _fetchItemsBySale(
      saleRows.map((row) => row['id'] as String).toList(),
    );
    final sales = saleRows.map((row) {
      final id = row['id'] as String;
      return Sale.fromJson(row, items: itemsBySale[id] ?? const []);
    }).toList();
    return PageResult(items: sales, hasMore: hasMore);
  }

  Future<SalesSummary> fetchSummary({int topProductLimit = 5}) async {
    final db = await _databaseHelper.database;
    final ranges = _DateRanges.now();
    final aggregateRows = await db.rawQuery(
      '''
      SELECT
        COALESCE(SUM(CASE WHEN createdAt >= ? AND createdAt < ? THEN totalAmount ELSE 0 END), 0) AS todayRevenue,
        COALESCE(SUM(CASE WHEN createdAt >= ? AND createdAt < ? THEN totalAmount ELSE 0 END), 0) AS weekRevenue,
        COALESCE(SUM(CASE WHEN createdAt >= ? AND createdAt < ? THEN totalAmount ELSE 0 END), 0) AS monthRevenue,
        COUNT(CASE WHEN createdAt >= ? AND createdAt < ? THEN 1 END) AS todayCount,
        COUNT(CASE WHEN createdAt >= ? AND createdAt < ? THEN 1 END) AS weekCount,
        COUNT(CASE WHEN createdAt >= ? AND createdAt < ? THEN 1 END) AS monthCount,
        COUNT(*) AS totalCount
      FROM sales
      WHERE status = ?
    ''',
      [
        ranges.todayStart,
        ranges.tomorrowStart,
        ranges.weekStart,
        ranges.tomorrowStart,
        ranges.monthStart,
        ranges.tomorrowStart,
        ranges.todayStart,
        ranges.tomorrowStart,
        ranges.weekStart,
        ranges.tomorrowStart,
        ranges.monthStart,
        ranges.tomorrowStart,
        SaleStatus.completed.index,
      ],
    );
    final aggregate = aggregateRows.first;

    final chartStart = ranges.today.subtract(const Duration(days: 6));
    final dailyRows = await db.rawQuery(
      '''
      SELECT SUBSTR(createdAt, 1, 10) AS saleDate,
             COALESCE(SUM(totalAmount), 0) AS revenue,
             COUNT(*) AS salesCount
      FROM sales
      WHERE status = ? AND createdAt >= ? AND createdAt < ?
      GROUP BY SUBSTR(createdAt, 1, 10)
      ORDER BY saleDate ASC
    ''',
      [
        SaleStatus.completed.index,
        chartStart.toIso8601String(),
        ranges.tomorrowStart,
      ],
    );
    final dailyByDate = {
      for (final row in dailyRows) row['saleDate'] as String: row,
    };
    final dailySales = List.generate(7, (index) {
      final date = chartStart.add(Duration(days: index));
      final row = dailyByDate[_dateKey(date)];
      return DailySalesPoint(
        date: date,
        revenue: (row?['revenue'] as num?)?.toDouble() ?? 0,
        salesCount: (row?['salesCount'] as num?)?.toInt() ?? 0,
      );
    });

    final topRows = await db.rawQuery(
      '''
      SELECT si.productName, SUM(si.quantity) AS quantity
      FROM sale_items si
      INNER JOIN sales s ON s.id = si.saleId
      WHERE s.status = ? AND si.productId != ?
      GROUP BY si.productName COLLATE NOCASE
      ORDER BY quantity DESC, si.productName COLLATE NOCASE ASC
      LIMIT ?
    ''',
      [
        SaleStatus.completed.index,
        AppConstants.manualOtherProductId,
        topProductLimit,
      ],
    );
    final topProducts = topRows.map((row) {
      return TopSellingProduct(
        name: row['productName'] as String,
        quantity: (row['quantity'] as num).toInt(),
      );
    }).toList();

    return SalesSummary(
      todayRevenue: (aggregate['todayRevenue'] as num).toDouble(),
      weekRevenue: (aggregate['weekRevenue'] as num).toDouble(),
      monthRevenue: (aggregate['monthRevenue'] as num).toDouble(),
      todaySalesCount: (aggregate['todayCount'] as num).toInt(),
      weekSalesCount: (aggregate['weekCount'] as num).toInt(),
      monthSalesCount: (aggregate['monthCount'] as num).toInt(),
      totalSalesCount: (aggregate['totalCount'] as num).toInt(),
      topProducts: topProducts,
      dailySales: dailySales,
    );
  }

  Future<Sale> createSale(Cart cart, double receivedAmount) async {
    final db = await _databaseHelper.database;
    return db.transaction((transaction) async {
      final numberRows = await transaction.rawQuery(
        'SELECT COALESCE(MAX(saleNumber), 0) + 1 AS nextNumber FROM sales',
      );
      final saleNumber = (numberRows.first['nextNumber'] as num).toInt();
      final saleId = const Uuid().v4();
      final items = cart.items.map((item) {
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
        saleNumber: saleNumber,
        totalAmount: cart.total,
        receivedAmount: receivedAmount,
        changeAmount: receivedAmount - cart.total,
        status: SaleStatus.completed,
        items: items,
        createdAt: DateTime.now(),
      );

      await transaction.insert('sales', sale.toJson());
      final batch = transaction.batch();
      for (final item in items) {
        batch.insert('sale_items', item.toJson());
      }
      await batch.commit(noResult: true);
      return sale;
    });
  }

  Future<void> deleteSale(String id) async {
    final db = await _databaseHelper.database;
    await db.transaction((transaction) async {
      await transaction.delete(
        'sale_items',
        where: 'saleId = ?',
        whereArgs: [id],
      );
      await transaction.delete('sales', where: 'id = ?', whereArgs: [id]);
    });
  }

  Future<Map<String, List<SaleItem>>> _fetchItemsBySale(
    List<String> saleIds,
  ) async {
    if (saleIds.isEmpty) return const {};
    final db = await _databaseHelper.database;
    final placeholders = List.filled(saleIds.length, '?').join(',');
    final rows = await db.query(
      'sale_items',
      where: 'saleId IN ($placeholders)',
      whereArgs: saleIds,
    );
    final result = <String, List<SaleItem>>{};
    for (final row in rows) {
      final item = SaleItem.fromJson(row);
      result.putIfAbsent(item.saleId, () => []).add(item);
    }
    return result;
  }
}

String _dateKey(DateTime date) {
  String twoDigits(int value) => value.toString().padLeft(2, '0');
  return '${date.year}-${twoDigits(date.month)}-${twoDigits(date.day)}';
}

class _DateRanges {
  final DateTime today;
  final String todayStart;
  final String tomorrowStart;
  final String weekStart;
  final String monthStart;

  const _DateRanges({
    required this.today,
    required this.todayStart,
    required this.tomorrowStart,
    required this.weekStart,
    required this.monthStart,
  });

  factory _DateRanges.now() {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final week = today.subtract(Duration(days: now.weekday - 1));
    final month = DateTime(now.year, now.month);
    return _DateRanges(
      today: today,
      todayStart: today.toIso8601String(),
      tomorrowStart: today.add(const Duration(days: 1)).toIso8601String(),
      weekStart: week.toIso8601String(),
      monthStart: month.toIso8601String(),
    );
  }
}
