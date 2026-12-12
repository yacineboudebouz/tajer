import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:tajer/core/theme/app_colors.dart';
import 'package:tajer/core/theme/app_icons.dart';
import 'package:tajer/core/theme/app_theme.dart';
import 'package:tajer/l10n/app_localizations.dart';
import 'package:tajer/widgets/common/app_navigation_bar.dart';

/// The bottom bar must not draw a tap ripple: each destination is one
/// rectangular ink well, so a splash shows up as a grey slab across the cell.
void main() {
  for (final locale in const [Locale('ar'), Locale('en'), Locale('fr')]) {
    for (final width in const [320.0, 360.0]) {
      testWidgets(
        'bar has the pill indicator and no ripple (${locale.languageCode} '
        '$width)',
        (tester) async {
          await tester.binding.setSurfaceSize(Size(width, 640));
          addTearDown(() => tester.binding.setSurfaceSize(null));

          await tester.pumpWidget(_Harness(locale: locale));
          await tester.pumpAndSettle();

          expect(tester.takeException(), isNull);

          final theme = Theme.of(tester.element(find.byType(NavigationBar)));
          expect(theme.splashFactory, AppNavigationBar.splashFactory);
          expect(theme.splashColor, Colors.transparent);
          expect(theme.highlightColor, Colors.transparent);

          // Monochrome: no tinted indicator behind the active destination.
          final navTheme = theme.navigationBarTheme;
          expect(navTheme.indicatorColor, AppColors.navPill);
          expect(navTheme.indicatorShape, isA<StadiumBorder>());
          expect(
            navTheme.labelBehavior,
            NavigationDestinationLabelBehavior.alwaysShow,
          );

          // Labels are visible and inside the bar.
          final labels = AppLocalizations.of(
            tester.element(find.byType(NavigationBar)),
          )!;
          final barTop = tester.getTopLeft(find.byType(NavigationBar)).dy;
          for (final label in [
            labels.dashboard,
            labels.products,
            labels.sales,
            labels.statistics,
            labels.settings,
          ]) {
            expect(find.text(label), findsOneWidget);
            expect(tester.getRect(find.text(label)).top, greaterThan(barTop));
          }

          // Pressing still works, it just draws nothing.
          final gesture = await tester.startGesture(
            tester.getCenter(find.byIcon(AppIcons.sales)),
          );
          await tester.pump(const Duration(milliseconds: 200));
          expect(tester.takeException(), isNull);
          await gesture.up();
          await tester.pumpAndSettle();
        },
      );
    }
  }
}

class _Harness extends StatelessWidget {
  final Locale locale;

  const _Harness({required this.locale});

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
      theme: AppTheme.lightTheme(fontFamily: 'ProzaLibre'),
      home: Builder(
        builder: (context) {
          final l10n = AppLocalizations.of(context)!;
          return Scaffold(
            body: const SizedBox.expand(),
            bottomNavigationBar: AppNavigationBar(
              selectedIndex: 0,
              onDestinationSelected: (_) {},
              destinations: [
                NavigationDestination(
                  icon: const Icon(AppIcons.dashboard),
                  label: l10n.dashboard,
                ),
                NavigationDestination(
                  icon: const Icon(AppIcons.products),
                  label: l10n.products,
                ),
                NavigationDestination(
                  icon: const Icon(AppIcons.sales),
                  label: l10n.sales,
                ),
                NavigationDestination(
                  icon: const Icon(AppIcons.statistics),
                  label: l10n.statistics,
                ),
                NavigationDestination(
                  icon: const Icon(AppIcons.settings),
                  label: l10n.settings,
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
