import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../l10n/app_localizations.dart';

class LocaleProvider extends ChangeNotifier {
  static const _key = 'locale_code';

  Locale _locale = const Locale('en');

  LocaleProvider() {
    _load();
  }

  Future<void> _load() async {
    final prefs = await SharedPreferences.getInstance();
    final saved = prefs.getString(_key);
    if (saved != null) {
      final locale = Locale(saved);
      if (AppLocalizations.supportedLocales.contains(locale)) {
        _locale = locale;
        notifyListeners();
      }
    }
  }

  Future<void> _save() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_key, _locale.languageCode);
  }

  Locale get locale => _locale;

  void setLocale(Locale locale) {
    if (!AppLocalizations.supportedLocales.contains(locale)) return;
    _locale = locale;
    notifyListeners();
    _save();
  }

  void setLocaleByCode(String code) {
    setLocale(Locale(code));
  }

  bool get isRtl => _locale.languageCode == 'ar';
}
