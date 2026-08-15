import 'package:flutter/material.dart';
import '../data/models/app_settings.dart';
import '../data/models/enums.dart';
import '../data/datasources/database_helper.dart';
import '../core/utils/currency_formatter.dart';

class SettingsProvider extends ChangeNotifier {
  AppSettings _settings = const AppSettings();
  bool _isLoading = true;

  AppSettings get settings => _settings;
  bool get isLoading => _isLoading;

  /// Formats [amount] using the user's configured currency symbol and position.
  String formatCurrency(double amount) => CurrencyFormatter.format(
    amount,
    symbol: _settings.currencySymbol,
    position: _settings.currencyPosition,
  );

  SettingsProvider() {
    _loadSettings();
  }

  /// Reloads settings from the database (e.g. after a restore).
  Future<void> reload() => _loadSettings();

  Future<void> _loadSettings() async {
    try {
      final db = await DatabaseHelper().database;
      final result = await db.query(
        'settings',
        where: 'id = ?',
        whereArgs: [1],
      );
      if (result.isNotEmpty) {
        _settings = AppSettings.fromJson(result.first);
      }
    } catch (_) {}
    _isLoading = false;
    notifyListeners();
  }

  Future<bool> _saveSettings() async {
    try {
      final db = await DatabaseHelper().database;
      final count = await db.update(
        'settings',
        _settings.toJson(),
        where: 'id = ?',
        whereArgs: [1],
      );
      return count == 1;
    } catch (_) {
      return false;
    }
  }

  Future<void> setLocale(String locale) async {
    _settings = _settings.copyWith(locale: locale);
    await _saveSettings();
    notifyListeners();
  }

  Future<void> setThemeMode(AppThemeMode mode) async {
    _settings = _settings.copyWith(themeMode: mode);
    await _saveSettings();
    notifyListeners();
  }

  Future<void> setCurrencySymbol(String symbol) async {
    _settings = _settings.copyWith(currencySymbol: symbol);
    await _saveSettings();
    notifyListeners();
  }

  Future<void> setCurrencyPosition(String position) async {
    _settings = _settings.copyWith(currencyPosition: position);
    await _saveSettings();
    notifyListeners();
  }

  Future<void> setSoundFeedback(bool value) async {
    _settings = _settings.copyWith(soundFeedback: value);
    await _saveSettings();
    notifyListeners();
  }

  Future<void> setVibrationFeedback(bool value) async {
    _settings = _settings.copyWith(vibrationFeedback: value);
    await _saveSettings();
    notifyListeners();
  }

  Future<void> setContinuousScan(bool value) async {
    _settings = _settings.copyWith(continuousScan: value);
    await _saveSettings();
    notifyListeners();
  }

  Future<void> setAutoBackup(bool value) async {
    _settings = _settings.copyWith(autoBackup: value);
    await _saveSettings();
    notifyListeners();
  }

  Future<void> setPin(String pinHash) async {
    _settings = _settings.copyWith(pinHash: pinHash);
    await _saveSettings();
    notifyListeners();
  }

  Future<void> removePin() async {
    _settings = _settings.copyWith(clearPin: true);
    await _saveSettings();
    notifyListeners();
  }

  Future<void> setLastBackupAt(DateTime dateTime) async {
    _settings = _settings.copyWith(lastBackupAt: dateTime);
    await _saveSettings();
    notifyListeners();
  }

  Future<bool> setShopInformation({
    required String name,
    required String address,
    required String phone,
    required String receiptFooter,
  }) async {
    final previous = _settings;
    _settings = _settings.copyWith(
      shopName: name,
      shopAddress: address,
      shopPhone: phone,
      receiptFooter: receiptFooter,
    );
    final saved = await _saveSettings();
    if (!saved) _settings = previous;
    notifyListeners();
    return saved;
  }

  Future<void> setShopName(String value) async {
    _settings = _settings.copyWith(shopName: value);
    await _saveSettings();
    notifyListeners();
  }

  Future<void> setShopAddress(String value) async {
    _settings = _settings.copyWith(shopAddress: value);
    await _saveSettings();
    notifyListeners();
  }

  Future<void> setShopPhone(String value) async {
    _settings = _settings.copyWith(shopPhone: value);
    await _saveSettings();
    notifyListeners();
  }

  Future<void> setReceiptFooter(String value) async {
    _settings = _settings.copyWith(receiptFooter: value);
    await _saveSettings();
    notifyListeners();
  }
}
