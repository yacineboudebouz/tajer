import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tajer/core/utils/page_transitions.dart';

/// Each route should move in the direction that matches what it is.
void main() {
  Future<void> push(WidgetTester tester, PageRoute<void> route) async {
    tester.state<NavigatorState>(find.byType(Navigator)).push(route);
    await tester.pump();
  }

  Future<void> pumpApp(WidgetTester tester, {Locale locale = const Locale('en')}) async {
    await tester.pumpWidget(
      MaterialApp(
        locale: locale,
        home: const Scaffold(body: Text('home')),
        builder: (context, child) => Directionality(
          textDirection: locale.languageCode == 'ar'
              ? TextDirection.rtl
              : TextDirection.ltr,
          child: child!,
        ),
      ),
    );
  }

  const pageKey = Key('detail-page');

  Widget page() => const Scaffold(
    key: pageKey,
    body: Text('detail'),
  );

  testWidgets('drill-down enters from the end side (LTR)', (tester) async {
    await pumpApp(tester);
    await push(tester, detailRoute<void>((_) => page()));

    await tester.pump(const Duration(milliseconds: 120));
    expect(tester.getTopLeft(find.byKey(pageKey)).dx, greaterThan(0));

    await tester.pumpAndSettle();
    expect(tester.getTopLeft(find.byKey(pageKey)).dx, 0);
    expect(find.text('detail'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('drill-down enters from the start side in Arabic', (tester) async {
    await pumpApp(tester, locale: const Locale('ar'));
    await push(tester, detailRoute<void>((_) => page()));

    await tester.pump(const Duration(milliseconds: 120));
    expect(tester.getTopLeft(find.byKey(pageKey)).dx, lessThan(0));

    await tester.pumpAndSettle();
    expect(tester.getTopLeft(find.byKey(pageKey)).dx, 0);
    expect(tester.takeException(), isNull);
  });

  testWidgets('workspace rises and scales into place', (tester) async {
    await pumpApp(tester);
    await push(tester, workspaceRoute<void>((_) => page()));

    await tester.pump(const Duration(milliseconds: 150));
    final midway = tester.getTopLeft(find.byKey(pageKey));
    expect(midway.dy, greaterThan(0));

    await tester.pumpAndSettle();
    expect(tester.getTopLeft(find.byKey(pageKey)).dy, 0);
    expect(tester.takeException(), isNull);
  });

  testWidgets('receipt prints up from below the edge', (tester) async {
    await pumpApp(tester);
    await push(tester, receiptRoute<void>((_) => page()));

    await tester.pump(const Duration(milliseconds: 100));
    expect(tester.getTopLeft(find.byKey(pageKey)).dy, greaterThan(0));

    await tester.pumpAndSettle();
    expect(tester.getTopLeft(find.byKey(pageKey)).dy, moreOrLessEquals(0, epsilon: 0.5));
    expect(tester.takeException(), isNull);
  });

  testWidgets('checkout step and scanner both settle cleanly', (tester) async {
    await pumpApp(tester);

    await push(tester, sheetRoute<void>((_) => page()));
    await tester.pumpAndSettle();
    expect(find.text('detail'), findsOneWidget);

    tester.state<NavigatorState>(find.byType(Navigator)).pop();
    await tester.pumpAndSettle();

    await push(tester, scannerRoute<void>((_) => page()));
    await tester.pumpAndSettle();
    expect(find.text('detail'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('reduced motion collapses to a fade', (tester) async {
    tester.platformDispatcher.accessibilityFeaturesTestValue =
        const FakeAccessibilityFeatures(disableAnimations: true);
    addTearDown(tester.platformDispatcher.clearAccessibilityFeaturesTestValue);

    await pumpApp(tester);
    await push(tester, detailRoute<void>((_) => page()));

    await tester.pump(const Duration(milliseconds: 120));
    // No horizontal travel at all when motion is reduced.
    expect(tester.getTopLeft(find.byKey(pageKey)).dx, 0);

    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
  });
}
