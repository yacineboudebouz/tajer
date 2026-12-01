import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/theme/app_icons.dart';
import '../../core/utils/page_transitions.dart';
import '../../l10n/app_localizations.dart';
import '../../providers/locale_provider.dart';
import '../../providers/theme_provider.dart';
import '../../providers/settings_provider.dart';
import '../../data/models/enums.dart';
import 'backup_settings.dart';
import 'shop_info_settings.dart';
import '../../widgets/common/tajer_app_bar.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return Scaffold(
      appBar: TajerAppBar(title: Text(l10n.settings)),
      body: ListView(
        children: [
          _SectionHeader(title: l10n.language),
          _LanguageSelector(),
          const Divider(),
          _SectionHeader(title: l10n.theme),
          _ThemeSelector(),
          const Divider(),
          _SectionHeader(title: l10n.shopInfo),
          const _ShopAndReceiptTile(),
          const Divider(),
          _SectionHeader(title: l10n.security),
          _PinSettings(),
          const Divider(),
          _SectionHeader(title: l10n.backup),
          const BackupSettingsSection(),
        ],
      ),
    );
  }
}

class _SectionHeader extends StatelessWidget {
  final String title;

  const _SectionHeader({required this.title});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
      child: Text(
        title,
        style: theme.textTheme.titleSmall?.copyWith(
          color: theme.colorScheme.primary,
        ),
      ),
    );
  }
}

class _LanguageSelector extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return Consumer<LocaleProvider>(
      builder: (context, localeProvider, _) {
        return RadioGroup<String>(
          groupValue: localeProvider.locale.languageCode,
          onChanged: (value) {
            if (value != null) {
              localeProvider.setLocaleByCode(value);
            }
          },
          child: Column(
            children: [
              RadioListTile<String>(title: Text(l10n.english), value: 'en'),
              RadioListTile<String>(title: Text(l10n.french), value: 'fr'),
              RadioListTile<String>(title: Text(l10n.arabic), value: 'ar'),
            ],
          ),
        );
      },
    );
  }
}

class _ThemeSelector extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return Consumer<ThemeProvider>(
      builder: (context, themeProvider, _) {
        return RadioGroup<String>(
          groupValue: themeProvider.appThemeMode.name,
          onChanged: (value) {
            if (value != null) {
              themeProvider.setAppThemeMode(
                value == 'light'
                    ? AppThemeMode.light
                    : value == 'dark'
                    ? AppThemeMode.dark
                    : AppThemeMode.system,
              );
            }
          },
          child: Column(
            children: [
              RadioListTile<String>(
                title: Text(l10n.lightTheme),
                value: 'light',
              ),
              RadioListTile<String>(title: Text(l10n.darkTheme), value: 'dark'),
              RadioListTile<String>(
                title: Text(l10n.systemTheme),
                value: 'system',
              ),
            ],
          ),
        );
      },
    );
  }
}

class _ShopAndReceiptTile extends StatelessWidget {
  const _ShopAndReceiptTile();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final isRtl = Directionality.of(context) == TextDirection.rtl;

    return Consumer<SettingsProvider>(
      builder: (context, provider, _) {
        final settings = provider.settings;
        final details = [
          if (settings.shopName.isNotEmpty) settings.shopName,
          if (settings.shopPhone.isNotEmpty) settings.shopPhone,
        ];

        return ListTile(
          leading: const Icon(AppIcons.shop),
          title: Text(l10n.shopAndReceipt),
          subtitle: Text(
            details.isEmpty ? l10n.shopInfoSubtitle : details.join(' · '),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          trailing: Icon(isRtl ? AppIcons.previous : AppIcons.next),
          onTap: () => Navigator.push(
            context,
            detailRoute((_) => const ShopInfoScreen()),
          ),
        );
      },
    );
  }
}

class _PinSettings extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return Consumer<SettingsProvider>(
      builder: (context, settingsProvider, _) {
        return SwitchListTile(
          title: Text(l10n.pinLock),
          subtitle: Text(
            settingsProvider.settings.hasPin ? l10n.pinSet : l10n.setPin,
          ),
          value: settingsProvider.settings.hasPin,
          onChanged: (value) {
            if (value) {
              _showSetPinDialog(context);
            } else {
              _showDisablePinDialog(context);
            }
          },
        );
      },
    );
  }

  void _showSetPinDialog(BuildContext context) {
    final pinController = TextEditingController();
    final confirmController = TextEditingController();
    final l10n = AppLocalizations.of(context)!;

    showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(l10n.setPin),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: pinController,
              keyboardType: TextInputType.number,
              maxLength: 4,
              obscureText: true,
              decoration: InputDecoration(labelText: l10n.enterPin),
            ),
            TextField(
              controller: confirmController,
              keyboardType: TextInputType.number,
              maxLength: 4,
              obscureText: true,
              decoration: InputDecoration(labelText: l10n.confirmPin),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: Text(l10n.cancel),
          ),
          TextButton(
            onPressed: () {
              if (pinController.text.length == 4 &&
                  pinController.text == confirmController.text) {
                context.read<SettingsProvider>().setPin(pinController.text);
                Navigator.pop(dialogContext);
                ScaffoldMessenger.of(
                  context,
                ).showSnackBar(SnackBar(content: Text(l10n.pinSet)));
              } else {
                ScaffoldMessenger.of(
                  context,
                ).showSnackBar(SnackBar(content: Text(l10n.pinMismatch)));
              }
            },
            child: Text(l10n.save),
          ),
        ],
      ),
    );
  }

  void _showDisablePinDialog(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(l10n.pinLock),
        content: Text(l10n.changePin),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: Text(l10n.cancel),
          ),
          TextButton(
            onPressed: () {
              context.read<SettingsProvider>().removePin();
              Navigator.pop(dialogContext);
              ScaffoldMessenger.of(
                context,
              ).showSnackBar(SnackBar(content: Text(l10n.pinRemoved)));
            },
            child: Text(l10n.confirm),
          ),
        ],
      ),
    );
  }
}
