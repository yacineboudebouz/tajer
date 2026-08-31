import 'package:equatable/equatable.dart';

class DailySalesPoint extends Equatable {
  final DateTime date;
  final double revenue;
  final int salesCount;

  const DailySalesPoint({
    required this.date,
    required this.revenue,
    required this.salesCount,
  });

  @override
  List<Object?> get props => [date, revenue, salesCount];
}

class TopSellingProduct extends Equatable {
  final String name;
  final int quantity;

  const TopSellingProduct({required this.name, required this.quantity});

  @override
  List<Object?> get props => [name, quantity];
}

class SalesSummary extends Equatable {
  final double todayRevenue;
  final double weekRevenue;
  final double monthRevenue;
  final int todaySalesCount;
  final int weekSalesCount;
  final int monthSalesCount;
  final int totalSalesCount;
  final List<TopSellingProduct> topProducts;
  final List<DailySalesPoint> dailySales;

  const SalesSummary({
    required this.todayRevenue,
    required this.weekRevenue,
    required this.monthRevenue,
    required this.todaySalesCount,
    required this.weekSalesCount,
    required this.monthSalesCount,
    required this.totalSalesCount,
    required this.topProducts,
    required this.dailySales,
  });

  static const empty = SalesSummary(
    todayRevenue: 0,
    weekRevenue: 0,
    monthRevenue: 0,
    todaySalesCount: 0,
    weekSalesCount: 0,
    monthSalesCount: 0,
    totalSalesCount: 0,
    topProducts: [],
    dailySales: [],
  );

  @override
  List<Object?> get props => [
    todayRevenue,
    weekRevenue,
    monthRevenue,
    todaySalesCount,
    weekSalesCount,
    monthSalesCount,
    totalSalesCount,
    topProducts,
    dailySales,
  ];
}
