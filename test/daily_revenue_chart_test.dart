import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tajer/data/models/sales_summary.dart';
import 'package:tajer/l10n/app_localizations.dart';
import 'package:tajer/screens/statistics/daily_revenue_chart.dart';

/// The chart used to paint three gridlines labelled "0","0","0" plus a blank
/// plot when the week had no revenue, and its seven weekday labels collided.
void main() {
  testWidgets('empty week shows a message instead of a blank chart', (
    tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(360, 900));
    addTearDown(() => tester.binding.setSurfaceSize(null));

    final points = List.generate(
      7,
      (index) => DailySalesPoint(
        date: DateTime(2026, 4, 15).add(Duration(days: index)),
        revenue: 0,
        salesCount: 0,
      ),
    );

    await tester.pumpWidget(
      _Harness(points: points, locale: const Locale('en')),
    );
    await tester.pumpAndSettle();

    expect(find.text('No sales data'), findsOneWidget);
    expect(find.text('0'), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('Arabic weekday labels do not collide on a narrow chart', (
    tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(360, 900));
    addTearDown(() => tester.binding.setSurfaceSize(null));

    final points = List.generate(
      7,
      (index) => DailySalesPoint(
        date: DateTime(2026, 4, 15).add(Duration(days: index)),
        revenue: (index + 1) * 2400,
        salesCount: index + 1,
      ),
    );

    await tester.pumpWidget(
      _Harness(points: points, locale: const Locale('ar')),
    );
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);

    // Only alternate labels are drawn, so at most four day names are visible.
    final dayLabels = <String>[];
    for (final element in find.byType(Text).evaluate()) {
      final data = (element.widget as Text).data;
      if (data != null &&
          data.isNotEmpty &&
          !data.contains(' ') &&
          data.length <= 10) {
        dayLabels.add(data);
      }
    }
    expect(dayLabels.length, lessThanOrEqualTo(4));
  });
}

class _Harness extends StatelessWidget {
  final List<DailySalesPoint> points;
  final Locale locale;

  const _Harness({required this.points, required this.locale});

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
          child: DailyRevenueChart(
            points: points,
            formatCurrency: (value) => '${value.toInt()} DA',
          ),
        ),
      ),
    );
  }
}
