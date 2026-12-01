import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tajer/core/theme/app_icons.dart';
import 'package:tajer/l10n/app_localizations.dart';

/// Tab labels are shown again (the dashboard used to force `alwaysHide`).
/// This checks the Arabic labels still fit on the narrowest common phone.
void main() {
  for (final locale in const [Locale('ar'), Locale('en'), Locale('fr')]) {
    for (final width in const [320.0, 360.0]) {
      testWidgets('navigation labels fit ${locale.languageCode} at $width', (
        tester,
      ) async {
        await tester.binding.setSurfaceSize(Size(width, 640));
        addTearDown(() => tester.binding.setSurfaceSize(null));

        await tester.pumpWidget(_Harness(locale: locale));
        await tester.pumpAndSettle();

        expect(tester.takeException(), isNull);

        final labels = <String>{};
        for (final element in find.byType(Text).evaluate()) {
          final data = (element.widget as Text).data;
          if (data != null && data.isNotEmpty) labels.add(data);
        }
        expect(labels.length, 5);
      });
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
      home: Builder(
        builder: (context) {
          final l10n = AppLocalizations.of(context)!;
          return Scaffold(
            bottomNavigationBar: NavigationBar(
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
