import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:path/path.dart' as p;
import 'package:provider/provider.dart';
import 'package:share_plus/share_plus.dart';

import '../../core/theme/app_icons.dart';
import '../../l10n/app_localizations.dart';
import '../../providers/backup_provider.dart';
import '../../providers/cart_provider.dart';
import '../../providers/category_provider.dart';
import '../../providers/product_provider.dart';
import '../../providers/sales_provider.dart';
import '../../providers/settings_provider.dart';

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

    return Consumer<BackupProvider>(
      builder: (context, backup, _) {
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            ListTile(
              leading: const Icon(AppIcons.export),
              title: Text(l10n.exportProducts),
              onTap: backup.isWorking ? null : _exportProducts,
            ),
            ListTile(
              leading: const Icon(AppIcons.import),
              title: Text(l10n.importProducts),
              onTap: backup.isWorking ? null : _importProducts,
            ),
            ListTile(
              leading: const Icon(AppIcons.backup),
              title: Text(l10n.createBackup),
              onTap: backup.isWorking ? null : _createBackup,
            ),
            const Divider(),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 4),
              child: Text(
                l10n.backupTitle,
                style: Theme.of(context).textTheme.titleSmall,
              ),
            ),
            if (backup.isWorking)
              const Padding(
                padding: EdgeInsets.all(16),
                child: Center(child: CircularProgressIndicator()),
              )
            else if (backup.backups.isEmpty)
                Padding(
                  padding: const EdgeInsets.all(16),
                  child: Text(
                    l10n.noBackups,
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                )
              else
                for (final file in backup.backups)
                  _BackupTile(
                    file: file,
                    onRestore: () => _restoreFromFile(file),
                    onDelete: () => _deleteBackup(file),
                  ),
          ],
        );
      },
    );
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

    final count = await backup.importProducts(File(pickedPath), replace: replace);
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

  Future<bool?> _askMergeOrReplace() {
    final l10n = AppLocalizations.of(context)!;
    return showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(l10n.importProducts),
        content: Text(l10n.importReplaceWarning),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(l10n.mergeData),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text(l10n.replaceData),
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
      builder: (context) => AlertDialog(
        title: Text(l10n.restoreBackup),
        content: Text(l10n.restoreWarning),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(l10n.cancel),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text(l10n.confirm),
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
      builder: (context) => AlertDialog(
        title: Text(l10n.deleteBackup),
        content: Text(l10n.deleteBackupConfirm),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(l10n.cancel),
          ),
          FilledButton(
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

class _BackupTile extends StatelessWidget {
  final File file;
  final VoidCallback onRestore;
  final VoidCallback onDelete;

  const _BackupTile({
    required this.file,
    required this.onRestore,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final name = p.basename(file.path);
    final modified = file.statSync().modified;

    return ListTile(
      leading: const Icon(AppIcons.save),
      title: Text(name, overflow: TextOverflow.ellipsis),
      subtitle: Text(
        '${modified.day}/${modified.month}/${modified.year} '
        '${modified.hour}:${modified.minute.toString().padLeft(2, '0')}',
        style: theme.textTheme.bodySmall,
      ),
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          IconButton(
            icon: const Icon(AppIcons.import),
            tooltip: l10n.restore,
            onPressed: onRestore,
          ),
          IconButton(
            icon: const Icon(AppIcons.delete),
            tooltip: l10n.deleteBackup,
            onPressed: onDelete,
          ),
        ],
      ),
    );
  }
}
