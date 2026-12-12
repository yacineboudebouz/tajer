import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_icons.dart';
import '../../core/utils/page_transitions.dart';
import '../../data/models/enums.dart';
import '../../l10n/app_localizations.dart';
import '../../providers/locale_provider.dart';
import '../../providers/settings_provider.dart';
import '../../providers/theme_provider.dart';
import '../../widgets/common/paper_header.dart';
import '../pos/pos_screen.dart';
import 'backup_settings.dart';
import 'shop_info_settings.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final paper = PaperPalette.of(context);

    return Scaffold(
      backgroundColor: paper.bg,
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 10, 20, 0),
              child: PaperHeader(
                onOpenPos: () => Navigator.push(
                  context,
                  workspaceRoute((_) => const PosScreen()),
                ),
              ),
            ),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(20, 16, 20, 28),
                children: [
                  Text(
                    paperSmallCaps(context, l10n.preferences),
                    style: paperBodyStyle(
                      context,
                      size: 11,
                      weight: FontWeight.w600,
                      color: paper.muted,
                      letterSpacing: paperCapsSpacing(context),
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    l10n.settings,
                    style: paperDisplayStyle(
                      context,
                      size: 30,
                      weight: FontWeight.w600,
                      color: paper.ink,
                    ),
                  ),
                  const SizedBox(height: 24),
                  _SectionLabel(paper: paper, title: l10n.shopInfo),
                  const SizedBox(height: 10),
                  const _ShopAndReceiptTile(),
                  const SizedBox(height: 22),
                  _SectionLabel(paper: paper, title: l10n.language),
                  const SizedBox(height: 10),
                  const _LanguageSelector(),
                  const SizedBox(height: 22),
                  _SectionLabel(paper: paper, title: l10n.theme),
                  const SizedBox(height: 10),
                  const _ThemeSelector(),
                  const SizedBox(height: 22),
                  _SectionLabel(paper: paper, title: l10n.securityAndBackup),
                  const SizedBox(height: 6),
                  const _PinSettings(),
                  Divider(height: 1, thickness: 1, color: paper.border),
                  const BackupSettingsSection(),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SectionLabel extends StatelessWidget {
  final PaperPalette paper;
  final String title;

  const _SectionLabel({required this.paper, required this.title});

  @override
  Widget build(BuildContext context) {
    return Text(
      paperSmallCaps(context, title),
      style: paperBodyStyle(
        context,
        size: 11,
        weight: FontWeight.w600,
        color: paper.muted,
        letterSpacing: paperCapsSpacing(context),
      ),
    );
  }
}

class _ShopAndReceiptTile extends StatelessWidget {
  const _ShopAndReceiptTile();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final paper = PaperPalette.of(context);
    final dark = Theme.of(context).brightness == Brightness.dark;
    final isRtl = Directionality.of(context) == TextDirection.rtl;

    return Consumer<SettingsProvider>(
      builder: (context, provider, _) {
        final settings = provider.settings;
        final details = [
          if (settings.shopName.isNotEmpty) settings.shopName,
          if (settings.shopPhone.isNotEmpty) settings.shopPhone,
        ];

        return Material(
          color: paper.card,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(18),
            side: BorderSide(color: paper.border),
          ),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: () => Navigator.push(
              context,
              detailRoute((_) => const ShopInfoScreen()),
            ),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                children: [
                  Container(
                    width: 44,
                    height: 44,
                    decoration: BoxDecoration(
                      color: dark ? AppColors.navPillDark : AppColors.navPill,
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      AppIcons.shop,
                      size: 20,
                      color: dark ? AppColors.inkDark : AppColors.ink,
                    ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          l10n.shopAndReceipt,
                          style: paperBodyStyle(
                            context,
                            size: 16,
                            weight: FontWeight.w600,
                            color: paper.ink,
                          ),
                        ),
                        const SizedBox(height: 3),
                        Text(
                          details.isEmpty
                              ? l10n.shopInfoSubtitle
                              : details.join(' · '),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: paperBodyStyle(
                            context,
                            size: 13,
                            weight: FontWeight.w400,
                            color: paper.muted,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Transform.flip(
                    flipX: isRtl,
                    child: Icon(
                      Icons.keyboard_arrow_right,
                      size: 18,
                      color: paper.muted,
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

/// Segmented pill selector (language / appearance): equal segments, mint
/// fill on the selected one, hairline border on the rest.
class _SegmentedRow extends StatelessWidget {
  final List<String> labels;
  final int selectedIndex;
  final ValueChanged<int> onSelected;

  const _SegmentedRow({
    required this.labels,
    required this.selectedIndex,
    required this.onSelected,
  });

  @override
  Widget build(BuildContext context) {
    final paper = PaperPalette.of(context);
    final dark = Theme.of(context).brightness == Brightness.dark;
    final selectedBg = dark ? AppColors.navPillDark : AppColors.navPill;
    final selectedFg = dark ? AppColors.inkDark : AppColors.ink;

    return Row(
      children: [
        for (var i = 0; i < labels.length; i++) ...[
          if (i > 0) const SizedBox(width: 10),
          Expanded(
            child: Material(
              color: i == selectedIndex ? selectedBg : paper.card,
              shape: StadiumBorder(
                side: BorderSide(
                  color: i == selectedIndex ? Colors.transparent : paper.border,
                ),
              ),
              clipBehavior: Clip.antiAlias,
              child: InkWell(
                onTap: () => onSelected(i),
                child: SizedBox(
                  height: 42,
                  child: Center(
                    child: Text(
                      labels[i],
                      style: paperBodyStyle(
                        context,
                        size: 14,
                        weight: i == selectedIndex
                            ? FontWeight.w600
                            : FontWeight.w500,
                        color: i == selectedIndex
                            ? selectedFg
                            : paper.ink.withValues(alpha: 0.82),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ],
    );
  }
}

class _LanguageSelector extends StatelessWidget {
  const _LanguageSelector();

  static const _codes = ['en', 'fr', 'ar'];

  @override
  Widget build(BuildContext context) {
    return Consumer<LocaleProvider>(
      builder: (context, localeProvider, _) {
        final selected = _codes.indexOf(localeProvider.locale.languageCode);
        return _SegmentedRow(
          // Language names stay in their own language in every locale.
          labels: const ['English', 'Français', 'العربية'],
          selectedIndex: selected < 0 ? 0 : selected,
          onSelected: (index) => localeProvider.setLocaleByCode(_codes[index]),
        );
      },
    );
  }
}

class _ThemeSelector extends StatelessWidget {
  const _ThemeSelector();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return Consumer<ThemeProvider>(
      builder: (context, themeProvider, _) {
        return _SegmentedRow(
          labels: [l10n.lightTheme, l10n.darkTheme, l10n.systemTheme],
          selectedIndex: themeProvider.appThemeMode.index,
          onSelected: (index) =>
              themeProvider.setAppThemeMode(AppThemeMode.values[index]),
        );
      },
    );
  }
}

class _PinSettings extends StatelessWidget {
  const _PinSettings();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final paper = PaperPalette.of(context);

    return Consumer<SettingsProvider>(
      builder: (context, settingsProvider, _) {
        return Padding(
          padding: const EdgeInsets.symmetric(vertical: 13),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      l10n.pinLock,
                      style: paperBodyStyle(
                        context,
                        size: 16,
                        weight: FontWeight.w600,
                        color: paper.ink,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      l10n.pinLockSubtitle,
                      style: paperBodyStyle(
                        context,
                        size: 13,
                        weight: FontWeight.w400,
                        color: paper.muted,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 12),
              _PaperSwitch(
                value: settingsProvider.settings.hasPin,
                onChanged: (value) {
                  if (value) {
                    _showSetPinDialog(context);
                  } else {
                    _showDisablePinDialog(context);
                  }
                },
              ),
            ],
          ),
        );
      },
    );
  }

  InputDecoration _pinFieldDecoration(
    BuildContext context,
    PaperPalette paper,
  ) {
    final error = Theme.of(context).colorScheme.error;
    OutlineInputBorder borderOf(Color color) => OutlineInputBorder(
      borderRadius: BorderRadius.circular(14),
      borderSide: BorderSide(color: color),
    );

    return InputDecoration(
      filled: true,
      fillColor: paper.bg,
      counterText: '',
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      border: borderOf(paper.border),
      enabledBorder: borderOf(paper.border),
      focusedBorder: borderOf(paper.ink.withValues(alpha: 0.35)),
      errorBorder: borderOf(error),
      focusedErrorBorder: borderOf(error),
    );
  }

  void _showSetPinDialog(BuildContext context) {
    final pinController = TextEditingController();
    final confirmController = TextEditingController();
    final l10n = AppLocalizations.of(context)!;
    final paper = PaperPalette.of(context);

    void submit() {
      if (pinController.text.length == 4 &&
          pinController.text == confirmController.text) {
        context.read<SettingsProvider>().setPin(pinController.text);
        Navigator.pop(context);
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text(l10n.pinSet)));
      } else {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text(l10n.pinMismatch)));
      }
    }

    Widget fieldLabel(String text) {
      return Text(
        paperSmallCaps(context, text),
        style: paperBodyStyle(
          context,
          size: 11,
          weight: FontWeight.w600,
          color: paper.muted,
          letterSpacing: paperCapsSpacing(context),
        ),
      );
    }

    showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        backgroundColor: paper.card,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        insetPadding: const EdgeInsets.symmetric(horizontal: 24),
        titleTextStyle: paperDisplayStyle(
          dialogContext,
          size: 21,
          weight: FontWeight.w600,
          color: paper.ink,
        ),
        title: Text(l10n.setPin),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            fieldLabel(l10n.enterPin),
            const SizedBox(height: 8),
            TextField(
              controller: pinController,
              keyboardType: TextInputType.number,
              maxLength: 4,
              obscureText: true,
              autofocus: true,
              textInputAction: TextInputAction.next,
              style: paperBodyStyle(
                dialogContext,
                size: 15,
                weight: FontWeight.w400,
                color: paper.ink,
              ).copyWith(fontFeatures: const [FontFeature.tabularFigures()]),
              decoration: _pinFieldDecoration(dialogContext, paper),
            ),
            const SizedBox(height: 16),
            fieldLabel(l10n.confirmPin),
            const SizedBox(height: 8),
            TextField(
              controller: confirmController,
              keyboardType: TextInputType.number,
              maxLength: 4,
              obscureText: true,
              textInputAction: TextInputAction.done,
              onSubmitted: (_) => submit(),
              style: paperBodyStyle(
                dialogContext,
                size: 15,
                weight: FontWeight.w400,
                color: paper.ink,
              ).copyWith(fontFeatures: const [FontFeature.tabularFigures()]),
              decoration: _pinFieldDecoration(dialogContext, paper),
            ),
          ],
        ),
        actions: [
          TextButton(
            style: TextButton.styleFrom(foregroundColor: paper.ink),
            onPressed: () => Navigator.pop(dialogContext),
            child: Text(l10n.cancel),
          ),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: paper.ink,
              foregroundColor: paper.bg,
              shape: const StadiumBorder(),
              padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 10),
              textStyle: paperBodyStyle(
                dialogContext,
                size: 14,
                weight: FontWeight.w600,
                color: paper.bg,
              ),
            ),
            onPressed: submit,
            child: Text(l10n.save),
          ),
        ],
      ),
    );
  }

  void _showDisablePinDialog(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final paper = PaperPalette.of(context);

    showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        backgroundColor: paper.card,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        insetPadding: const EdgeInsets.symmetric(horizontal: 24),
        titleTextStyle: paperDisplayStyle(
          dialogContext,
          size: 21,
          weight: FontWeight.w600,
          color: paper.ink,
        ),
        contentTextStyle: paperBodyStyle(
          dialogContext,
          size: 14.5,
          weight: FontWeight.w400,
          color: paper.muted,
        ),
        title: Text(l10n.pinLock),
        content: Text(l10n.changePin),
        actions: [
          TextButton(
            style: TextButton.styleFrom(foregroundColor: paper.ink),
            onPressed: () => Navigator.pop(dialogContext),
            child: Text(l10n.cancel),
          ),
          TextButton(
            style: TextButton.styleFrom(
              foregroundColor: AppColors.favorite,
              textStyle: paperBodyStyle(
                dialogContext,
                size: 15,
                weight: FontWeight.w600,
                color: AppColors.favorite,
              ),
            ),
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

/// iOS-style switch in the paper palette: deep-green track when on, warm gray
/// when off, animated thumb.
class _PaperSwitch extends StatelessWidget {
  final bool value;
  final ValueChanged<bool> onChanged;

  const _PaperSwitch({required this.value, required this.onChanged});

  @override
  Widget build(BuildContext context) {
    final dark = Theme.of(context).brightness == Brightness.dark;
    final track = value
        ? (dark ? const Color(0xFF8FB996) : const Color(0xFF3E5C48))
        : (dark ? const Color(0xFF33302A) : const Color(0xFFE4DFD3));
    final thumb = value
        ? Colors.white
        : (dark ? AppColors.inkDark : AppColors.ink);

    return Semantics(
      button: true,
      toggled: value,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: () => onChanged(!value),
        child: Container(
          width: 48,
          height: 28,
          decoration: BoxDecoration(
            color: track,
            borderRadius: BorderRadius.circular(999),
          ),
          child: Stack(
            children: [
              AnimatedPositioned(
                left: value ? 23 : 3,
                top: 3,
                duration: const Duration(milliseconds: 180),
                curve: Curves.easeOut,
                child: Container(
                  width: 22,
                  height: 22,
                  decoration: BoxDecoration(
                    color: thumb,
                    shape: BoxShape.circle,
                    boxShadow: const [
                      BoxShadow(
                        color: Color(0x26000000),
                        blurRadius: 2,
                        offset: Offset(0, 1),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
