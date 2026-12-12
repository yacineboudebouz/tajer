import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart' show DateFormat;
import 'package:path/path.dart' as p;
import 'package:provider/provider.dart';
import 'package:share_plus/share_plus.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_icons.dart';
import '../../core/utils/digits.dart';
import '../../l10n/app_localizations.dart';
import '../../providers/backup_provider.dart';
import '../../providers/cart_provider.dart';
import '../../providers/category_provider.dart';
import '../../providers/product_provider.dart';
import '../../providers/sales_provider.dart';
import '../../providers/settings_provider.dart';
import '../../widgets/common/paper_header.dart';

class BackupSettingsSection extends StatefulWidget {
  const BackupSettingsSection({super.key});

  @override
  State<BackupSettingsSection> createState() => _BackupSettingsSectionState();
}

class _BackupSettingsSectionState extends State<BackupSettingsSection> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) context.read<BackupProvider>().loadBackups();
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final paper = PaperPalette.of(context);
    final lastBackup = context.watch<SettingsProvider>().settings.lastBackupAt;
    final isRtl = Directionality.of(context) == TextDirection.rtl;

    final backupSubtitle = _backupSubtitle(context, l10n, lastBackup);

    return Consumer<BackupProvider>(
      builder: (context, backup, _) {
        final working = backup.isWorking;

        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _ActionRow(
              paper: paper,
              icon: AppIcons.export,
              iconColor: paper.ink,
              title: l10n.exportProducts,
              trailing: Transform.flip(
                flipX: isRtl,
                child: Icon(Icons.arrow_outward, size: 17, color: paper.muted),
              ),
              onTap: working ? null : _exportProducts,
            ),
            Divider(height: 1, thickness: 1, color: paper.border),
            _ActionRow(
              paper: paper,
              icon: AppIcons.import,
              iconColor: paper.ink,
              title: l10n.importProducts,
              trailing: Transform.flip(
                flipX: isRtl,
                child: Icon(
                  Icons.keyboard_arrow_right,
                  size: 18,
                  color: paper.muted,
                ),
              ),
              onTap: working ? null : _importProducts,
            ),
            Divider(height: 1, thickness: 1, color: paper.border),
            _ActionRow(
              paper: paper,
              icon: AppIcons.backup,
              iconColor: AppColors.favorite,
              title: l10n.createBackup,
              subtitle: backupSubtitle,
              trailing: Transform.flip(
                flipX: isRtl,
                child: Icon(
                  Icons.keyboard_arrow_right,
                  size: 18,
                  color: paper.muted,
                ),
              ),
              onTap: working ? null : _createBackup,
            ),
            const SizedBox(height: 18),
            Text(
              paperSmallCaps(context, l10n.backupTitle),
              style: paperBodyStyle(
                context,
                size: 11,
                weight: FontWeight.w600,
                color: paper.muted,
                letterSpacing: paperCapsSpacing(context),
              ),
            ),
            const SizedBox(height: 6),
            if (working)
              Padding(
                padding: const EdgeInsets.all(16),
                child: Center(
                  child: CircularProgressIndicator(color: paper.ink),
                ),
              )
            else if (backup.backups.isEmpty)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 12),
                child: Text(
                  l10n.noBackups,
                  style: paperBodyStyle(
                    context,
                    size: 13.5,
                    weight: FontWeight.w400,
                    color: paper.muted,
                  ),
                ),
              )
            else
              for (var i = 0; i < backup.backups.length; i++) ...[
                _BackupTile(
                  paper: paper,
                  file: backup.backups[i],
                  onRestore: () => _restoreFromFile(backup.backups[i]),
                  onDelete: () => _deleteBackup(backup.backups[i]),
                ),
                if (i < backup.backups.length - 1)
                  Divider(height: 1, thickness: 1, color: paper.border),
              ],
          ],
        );
      },
    );
  }

  String _backupSubtitle(
    BuildContext context,
    AppLocalizations l10n,
    DateTime? lastBackup,
  ) {
    if (lastBackup == null) return l10n.backupNever;

    final locale = Localizations.localeOf(context).toLanguageTag();
    final now = DateTime.now();
    final isToday =
        lastBackup.year == now.year &&
        lastBackup.month == now.month &&
        lastBackup.day == now.day;

    if (isToday) {
      final time = Digits.toLatin(DateFormat.Hm(locale).format(lastBackup));
      return l10n.lastSavedTodayAt(time);
    }
    final date = Digits.toLatin(
      DateFormat('dd/MM/yyyy HH:mm').format(lastBackup),
    );
    return l10n.lastSavedOnAt(date);
  }

  Future<void> _exportProducts() async {
    final l10n = AppLocalizations.of(context)!;
    final messenger = ScaffoldMessenger.of(context);
    final path = await context.read<BackupProvider>().exportProducts();
    if (!mounted) return;
    if (path == null) {
      messenger.showSnackBar(SnackBar(content: Text(l10n.exportError)));
      return;
    }
    messenger.showSnackBar(SnackBar(content: Text(l10n.exportSuccess)));
    Share.shareXFiles([XFile(path)], text: l10n.exportProducts);
  }

  Future<void> _createBackup() async {
    final l10n = AppLocalizations.of(context)!;
    final messenger = ScaffoldMessenger.of(context);
    final path = await context.read<BackupProvider>().createBackup();
    if (!mounted) return;
    if (path == null) {
      messenger.showSnackBar(SnackBar(content: Text(l10n.exportError)));
      return;
    }
    messenger.showSnackBar(SnackBar(content: Text(l10n.backupSuccess)));
    Share.shareXFiles([XFile(path)], text: l10n.backupTitle);
  }

  Future<void> _importProducts() async {
    final l10n = AppLocalizations.of(context)!;
    final messenger = ScaffoldMessenger.of(context);
    final backup = context.read<BackupProvider>();
    final productProvider = context.read<ProductProvider>();
    final categoryProvider = context.read<CategoryProvider>();
    final result = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: ['json'],
    );
    final pickedPath = result?.files.single.path;
    if (pickedPath == null) return;

    final replace = await _askMergeOrReplace();
    if (replace == null) return;

    final count = await backup.importProducts(
      File(pickedPath),
      replace: replace,
    );
    if (!mounted) return;
    if (count == null) {
      messenger.showSnackBar(SnackBar(content: Text(l10n.importError)));
      return;
    }
    await productProvider.loadProducts();
    await categoryProvider.loadCategories();
    if (!mounted) return;
    messenger.showSnackBar(SnackBar(content: Text(l10n.importedCount(count))));
  }

  AlertDialog _paperDialog(
    BuildContext context, {
    required String title,
    required String content,
    required List<Widget> actions,
  }) {
    final paper = PaperPalette.of(context);

    return AlertDialog(
      backgroundColor: paper.card,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      insetPadding: const EdgeInsets.symmetric(horizontal: 24),
      titleTextStyle: paperDisplayStyle(
        context,
        size: 21,
        weight: FontWeight.w600,
        color: paper.ink,
      ),
      contentTextStyle: paperBodyStyle(
        context,
        size: 14.5,
        weight: FontWeight.w400,
        color: paper.muted,
      ),
      title: Text(title),
      content: Text(content),
      actions: actions,
    );
  }

  TextButton _inkTextButton(
    BuildContext context, {
    required String label,
    required VoidCallback onPressed,
  }) {
    final paper = PaperPalette.of(context);
    return TextButton(
      style: TextButton.styleFrom(
        foregroundColor: paper.ink,
        textStyle: paperBodyStyle(
          context,
          size: 15,
          weight: FontWeight.w600,
          color: paper.ink,
        ),
      ),
      onPressed: onPressed,
      child: Text(label),
    );
  }

  FilledButton _inkPillButton(
    BuildContext context, {
    required String label,
    required VoidCallback onPressed,
  }) {
    final paper = PaperPalette.of(context);
    return FilledButton(
      style: FilledButton.styleFrom(
        backgroundColor: paper.ink,
        foregroundColor: paper.bg,
        shape: const StadiumBorder(),
        padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 10),
        textStyle: paperBodyStyle(
          context,
          size: 14,
          weight: FontWeight.w600,
          color: paper.bg,
        ),
      ),
      onPressed: onPressed,
      child: Text(label),
    );
  }

  Future<bool?> _askMergeOrReplace() {
    final l10n = AppLocalizations.of(context)!;
    return showDialog<bool>(
      context: context,
      builder: (context) => _paperDialog(
        context,
        title: l10n.importProducts,
        content: l10n.importReplaceWarning,
        actions: [
          _inkTextButton(
            context,
            label: l10n.mergeData,
            onPressed: () => Navigator.pop(context, false),
          ),
          _inkPillButton(
            context,
            label: l10n.replaceData,
            onPressed: () => Navigator.pop(context, true),
          ),
        ],
      ),
    );
  }

  Future<void> _restoreFromFile(File file) async {
    final l10n = AppLocalizations.of(context)!;
    final messenger = ScaffoldMessenger.of(context);
    final backup = context.read<BackupProvider>();
    final productProvider = context.read<ProductProvider>();
    final categoryProvider = context.read<CategoryProvider>();
    final salesProvider = context.read<SalesProvider>();
    final settingsProvider = context.read<SettingsProvider>();
    final cartProvider = context.read<CartProvider>();

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => _paperDialog(
        context,
        title: l10n.restoreBackup,
        content: l10n.restoreWarning,
        actions: [
          _inkTextButton(
            context,
            label: l10n.cancel,
            onPressed: () => Navigator.pop(context, false),
          ),
          _inkPillButton(
            context,
            label: l10n.confirm,
            onPressed: () => Navigator.pop(context, true),
          ),
        ],
      ),
    );
    if (confirmed != true) return;

    final ok = await backup.restoreBackup(file);
    if (!mounted) return;
    if (!ok) {
      messenger.showSnackBar(SnackBar(content: Text(l10n.restoreError)));
      return;
    }
    // Reload every data provider so the UI reflects the restored state.
    await Future.wait([
      productProvider.loadProducts(),
      categoryProvider.loadCategories(),
      salesProvider.loadSales(),
      settingsProvider.reload(),
      cartProvider.loadCarts(),
    ]);
    if (!mounted) return;
    messenger.showSnackBar(SnackBar(content: Text(l10n.restoreSuccess)));
  }

  Future<void> _deleteBackup(File file) async {
    final l10n = AppLocalizations.of(context)!;
    final backup = context.read<BackupProvider>();
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => _paperDialog(
        context,
        title: l10n.deleteBackup,
        content: l10n.deleteBackupConfirm,
        actions: [
          _inkTextButton(
            context,
            label: l10n.cancel,
            onPressed: () => Navigator.pop(context, false),
          ),
          TextButton(
            style: TextButton.styleFrom(
              foregroundColor: AppColors.favorite,
              textStyle: paperBodyStyle(
                context,
                size: 15,
                weight: FontWeight.w600,
                color: AppColors.favorite,
              ),
            ),
            onPressed: () => Navigator.pop(context, true),
            child: Text(l10n.delete),
          ),
        ],
      ),
    );
    if (confirmed != true) return;
    await backup.deleteBackup(file);
  }
}

class _ActionRow extends StatelessWidget {
  final PaperPalette paper;
  final IconData icon;
  final Color iconColor;
  final String title;
  final String? subtitle;
  final Widget trailing;
  final VoidCallback? onTap;

  const _ActionRow({
    required this.paper,
    required this.icon,
    required this.iconColor,
    required this.title,
    required this.trailing,
    this.subtitle,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 13),
        child: Row(
          children: [
            Icon(icon, size: 19, color: iconColor),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: paperBodyStyle(
                      context,
                      size: 15.5,
                      weight: FontWeight.w500,
                      color: paper.ink,
                    ),
                  ),
                  if (subtitle != null) ...[
                    const SizedBox(height: 3),
                    Text(
                      subtitle!,
                      style: paperBodyStyle(
                        context,
                        size: 12.5,
                        weight: FontWeight.w400,
                        color: paper.muted,
                      ),
                    ),
                  ],
                ],
              ),
            ),
            trailing,
          ],
        ),
      ),
    );
  }
}

class _BackupTile extends StatelessWidget {
  final PaperPalette paper;
  final File file;
  final VoidCallback onRestore;
  final VoidCallback onDelete;

  const _BackupTile({
    required this.paper,
    required this.file,
    required this.onRestore,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final name = p.basename(file.path);
    final modified = file.statSync().modified;
    final dateText = Digits.toLatin(
      DateFormat('dd/MM/yyyy HH:mm').format(modified),
    );

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 11),
      child: Row(
        children: [
          Icon(AppIcons.save, size: 19, color: paper.muted),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: paperBodyStyle(
                    context,
                    size: 14.5,
                    weight: FontWeight.w500,
                    color: paper.ink,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  dateText,
                  style: TextStyle(
                    fontFamily: 'monospace',
                    fontSize: 12,
                    color: paper.muted,
                  ),
                ),
              ],
            ),
          ),
          IconButton(
            icon: const Icon(AppIcons.import, size: 19),
            color: paper.ink,
            tooltip: l10n.restore,
            padding: EdgeInsets.zero,
            constraints: const BoxConstraints.tightFor(width: 36, height: 36),
            onPressed: onRestore,
          ),
          IconButton(
            icon: const Icon(AppIcons.delete, size: 19),
            color: AppColors.favorite,
            tooltip: l10n.deleteBackup,
            padding: EdgeInsets.zero,
            constraints: const BoxConstraints.tightFor(width: 36, height: 36),
            onPressed: onDelete,
          ),
        ],
      ),
    );
  }
}
