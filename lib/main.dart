import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:provider/provider.dart';
import 'core/utils/animation_utils.dart';
import 'l10n/app_localizations.dart';

import 'core/constants/app_constants.dart';
import 'core/theme/app_theme.dart';
import 'screens/dashboard/dashboard_screen.dart';
import 'screens/settings/pin_screen.dart';
import 'screens/splash/splash_screen.dart';
import 'providers/locale_provider.dart';
import 'providers/theme_provider.dart';
import 'providers/settings_provider.dart';
import 'providers/product_provider.dart';
import 'providers/category_provider.dart';
import 'providers/cart_provider.dart';
import 'providers/sales_provider.dart';
import 'providers/backup_provider.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const TajerApp());
}

class TajerApp extends StatelessWidget {
  const TajerApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => LocaleProvider()),
        ChangeNotifierProvider(create: (_) => ThemeProvider()),
        ChangeNotifierProvider(create: (_) => SettingsProvider()),
        ChangeNotifierProvider(create: (_) => CategoryProvider()),
        ChangeNotifierProvider(create: (_) => ProductProvider()),
        ChangeNotifierProvider(create: (_) => CartProvider()),
        ChangeNotifierProvider(create: (_) => SalesProvider()),
        ChangeNotifierProvider(create: (_) => BackupProvider()),
      ],
      child: const _AppView(),
    );
  }
}

class _AppView extends StatefulWidget {
  const _AppView();

  @override
  State<_AppView> createState() => _AppViewState();
}

class _AppViewState extends State<_AppView> {
  bool _unlocked = false;

  @override
  Widget build(BuildContext context) {
    return Consumer3<LocaleProvider, ThemeProvider, SettingsProvider>(
      builder: (context, localeProvider, themeProvider, settingsProvider, _) {
        final settings = settingsProvider.settings;
        final fontFamily = localeProvider.locale.languageCode == 'ar'
            ? AppConstants.arabicFontFamily
            : AppConstants.latinFontFamily;
        final gate =
            !settingsProvider.isLoading && settings.hasPin && !_unlocked;

        final Widget home;
        if (settingsProvider.isLoading) {
          home = const SplashScreen();
        } else if (gate) {
          home = PinScreen(
            expectedPin: settings.pinHash!,
            onSuccess: () => setState(() => _unlocked = true),
          );
        } else {
          home = const DashboardScreen();
        }
        final homeKey = switch (home) {
          SplashScreen() => 'splash',
          PinScreen() => 'pin',
          _ => 'dashboard',
        };

        return MaterialApp(
          title: 'Tajer',
          debugShowCheckedModeBanner: false,
          locale: localeProvider.locale,
          supportedLocales: AppLocalizations.supportedLocales,
          localizationsDelegates: const [
            AppLocalizations.delegate,
            GlobalMaterialLocalizations.delegate,
            GlobalWidgetsLocalizations.delegate,
            GlobalCupertinoLocalizations.delegate,
          ],
          theme: AppTheme.lightTheme(fontFamily: fontFamily),
          darkTheme: AppTheme.darkTheme(fontFamily: fontFamily),
          themeMode: themeProvider.themeMode,
          home: AnimatedSwitcher(
            duration: context.reduceMotion ? Duration.zero : AppDurations.slow,
            switchInCurve: AppCurves.easeOut,
            switchOutCurve: AppCurves.easeInOut,
            child: KeyedSubtree(key: ValueKey(homeKey), child: home),
          ),
        );
      },
    );
  }
}
