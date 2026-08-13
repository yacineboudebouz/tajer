import 'package:equatable/equatable.dart';
import 'enums.dart';

class AppSettings extends Equatable {
  final String locale;
  final AppThemeMode themeMode;
  final String currencySymbol;
  final String currencyPosition;
  final bool soundFeedback;
  final bool vibrationFeedback;
  final bool continuousScan;
  final bool autoBackup;
  final String? pinHash;
  final DateTime? lastBackupAt;
  final String shopName;
  final String shopAddress;
  final String shopPhone;
  final String receiptFooter;

  const AppSettings({
    this.locale = 'en',
    this.themeMode = AppThemeMode.system,
    this.currencySymbol = 'DA',
    this.currencyPosition = 'after',
    this.soundFeedback = true,
    this.vibrationFeedback = true,
    this.continuousScan = false,
    this.autoBackup = false,
    this.pinHash,
    this.lastBackupAt,
    this.shopName = '',
    this.shopAddress = '',
    this.shopPhone = '',
    this.receiptFooter = '',
  });

  bool get hasPin => pinHash != null && pinHash!.isNotEmpty;

  AppSettings copyWith({
    String? locale,
    AppThemeMode? themeMode,
    String? currencySymbol,
    String? currencyPosition,
    bool? soundFeedback,
    bool? vibrationFeedback,
    bool? continuousScan,
    bool? autoBackup,
    String? pinHash,
    DateTime? lastBackupAt,
    bool clearPin = false,
    String? shopName,
    String? shopAddress,
    String? shopPhone,
    String? receiptFooter,
  }) {
    return AppSettings(
      locale: locale ?? this.locale,
      themeMode: themeMode ?? this.themeMode,
      currencySymbol: currencySymbol ?? this.currencySymbol,
      currencyPosition: currencyPosition ?? this.currencyPosition,
      soundFeedback: soundFeedback ?? this.soundFeedback,
      vibrationFeedback: vibrationFeedback ?? this.vibrationFeedback,
      continuousScan: continuousScan ?? this.continuousScan,
      autoBackup: autoBackup ?? this.autoBackup,
      pinHash: clearPin ? null : (pinHash ?? this.pinHash),
      lastBackupAt: lastBackupAt ?? this.lastBackupAt,
      shopName: shopName ?? this.shopName,
      shopAddress: shopAddress ?? this.shopAddress,
      shopPhone: shopPhone ?? this.shopPhone,
      receiptFooter: receiptFooter ?? this.receiptFooter,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'locale': locale,
      'themeMode': themeMode.index,
      'currencySymbol': currencySymbol,
      'currencyPosition': currencyPosition,
      'soundFeedback': soundFeedback ? 1 : 0,
      'vibrationFeedback': vibrationFeedback ? 1 : 0,
      'continuousScan': continuousScan ? 1 : 0,
      'autoBackup': autoBackup ? 1 : 0,
      'pinHash': pinHash,
      'lastBackupAt': lastBackupAt?.toIso8601String(),
      'shopName': shopName,
      'shopAddress': shopAddress,
      'shopPhone': shopPhone,
      'receiptFooter': receiptFooter,
    };
  }

  factory AppSettings.fromJson(Map<String, dynamic> json) {
    return AppSettings(
      locale: json['locale'] as String? ?? 'en',
      themeMode: AppThemeMode.values[json['themeMode'] as int? ?? 2],
      currencySymbol: json['currencySymbol'] as String? ?? 'DA',
      currencyPosition: json['currencyPosition'] as String? ?? 'after',
      soundFeedback: json['soundFeedback'] == 1,
      vibrationFeedback: json['vibrationFeedback'] == 1,
      continuousScan: json['continuousScan'] == 1,
      autoBackup: json['autoBackup'] == 1,
      pinHash: json['pinHash'] as String?,
      lastBackupAt: json['lastBackupAt'] != null
          ? DateTime.parse(json['lastBackupAt'] as String)
          : null,
      shopName: json['shopName'] as String? ?? '',
      shopAddress: json['shopAddress'] as String? ?? '',
      shopPhone: json['shopPhone'] as String? ?? '',
      receiptFooter: json['receiptFooter'] as String? ?? '',
    );
  }

  @override
  List<Object?> get props => [
        locale,
        themeMode,
        currencySymbol,
        currencyPosition,
        soundFeedback,
        vibrationFeedback,
        continuousScan,
        autoBackup,
        pinHash,
        lastBackupAt,
        shopName,
        shopAddress,
        shopPhone,
        receiptFooter,
      ];
}