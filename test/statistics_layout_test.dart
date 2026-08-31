import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tajer/data/models/sales_summary.dart';
import 'package:tajer/l10n/app_localizations.dart';
import 'package:tajer/screens/statistics/daily_revenue_chart.dart';
import 'package:tajer/screens/statistics/statistics_kpi_panel.dart';
import 'package:tajer/screens/statistics/statistics_top_products.dart';

void main() {
  testWidgets('statistics sections fit a narrow Arabic layout', (tester) async {
    await tester.binding.setSurfaceSize(const Size(360, 900));
    addTearDown(() => tester.binding.setSurfaceSize(null));

    await tester.pumpWidget(const _StatisticsHarness(locale: Locale('ar')));
    await tester.pumpAndSettle();

    expect(find.text('الإيرادات اليومية'), findsOneWidget);
    expect(find.text('أفضل المنتجات'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('statistics sections fit a wide English layout', (tester) async {
    await tester.binding.setSurfaceSize(const Size(1000, 900));
    addTearDown(() => tester.binding.setSurfaceSize(null));

    await tester.pumpWidget(const _StatisticsHarness(locale: Locale('en')));
    await tester.pumpAndSettle();

    expect(find.text('Daily revenue'), findsOneWidget);
    expect(find.text('Top Products'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}

class _StatisticsHarness extends StatelessWidget {
  final Locale locale;

  const _StatisticsHarness({required this.locale});

  static final dailySales = List.generate(7, (index) {
    return DailySalesPoint(
      date: DateTime(2026, 4, 15).add(Duration(days: index)),
      revenue: (index + 1) * 2400,
      salesCount: (index + 1) * 4,
    );
  });

  static const products = [
    TopSellingProduct(name: 'Café', quantity: 48),
    TopSellingProduct(name: 'Lait', quantity: 31),
    TopSellingProduct(name: 'Semoule', quantity: 18),
  ];

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      locale: locale,
      supportedLocales: AppLocalizations.supportedLocales,
      localizationsDelegates: const [
        AppLocalizations.delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      home: Scaffold(
        body: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            children: [
              StatisticsKpiPanel(
                todayRevenue: 15200,
                weekRevenue: 86400,
                monthRevenue: 312000,
                todaySalesCount: 42,
                totalSalesCount: 840,
                formatCurrency: _formatCurrency,
              ),
              const SizedBox(height: 16),
              DailyRevenueChart(
                points: dailySales,
                formatCurrency: _formatCurrency,
              ),
              const SizedBox(height: 16),
              const StatisticsTopProducts(products: products),
            ],
          ),
        ),
      ),
    );
  }

  static String _formatCurrency(double value) => '${value.toInt()} DA';
}
