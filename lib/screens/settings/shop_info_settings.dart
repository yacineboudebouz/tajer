import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/theme/app_icons.dart';
import '../../l10n/app_localizations.dart';
import '../../providers/settings_provider.dart';
import 'shop_receipt_preview.dart';
import '../../widgets/common/tajer_app_bar.dart';

class ShopInfoScreen extends StatefulWidget {
  const ShopInfoScreen({super.key});

  @override
  State<ShopInfoScreen> createState() => _ShopInfoScreenState();
}

class _ShopInfoScreenState extends State<ShopInfoScreen> {
  late final TextEditingController _nameController;
  late final TextEditingController _addressController;
  late final TextEditingController _phoneController;
  late final TextEditingController _footerController;

  late String _initialName;
  late String _initialAddress;
  late String _initialPhone;
  late String _initialFooter;
  bool _hasChanges = false;
  bool _isSaving = false;
  bool _suppressChanges = false;

  @override
  void initState() {
    super.initState();
    final settings = context.read<SettingsProvider>().settings;
    _initialName = settings.shopName;
    _initialAddress = settings.shopAddress;
    _initialPhone = settings.shopPhone;
    _initialFooter = settings.receiptFooter;
    _nameController = TextEditingController(text: _initialName);
    _addressController = TextEditingController(text: _initialAddress);
    _phoneController = TextEditingController(text: _initialPhone);
    _footerController = TextEditingController(text: _initialFooter);
    for (final controller in _controllers) {
      controller.addListener(_onFieldChanged);
    }
  }

  List<TextEditingController> get _controllers => [
    _nameController,
    _addressController,
    _phoneController,
    _footerController,
  ];

  @override
  void dispose() {
    for (final controller in _controllers) {
      controller
        ..removeListener(_onFieldChanged)
        ..dispose();
    }
    super.dispose();
  }

  void _onFieldChanged() {
    if (_suppressChanges) return;
    final changed =
        _nameController.text != _initialName ||
        _addressController.text != _initialAddress ||
        _phoneController.text != _initialPhone ||
        _footerController.text != _initialFooter;
    setState(() => _hasChanges = changed);
  }

  Future<void> _save() async {
    if (!_hasChanges || _isSaving) return;
    setState(() => _isSaving = true);
    final values = _ShopInfoValues.fromControllers(
      name: _nameController,
      address: _addressController,
      phone: _phoneController,
      footer: _footerController,
    );
    final saved = await context.read<SettingsProvider>().setShopInformation(
      name: values.name,
      address: values.address,
      phone: values.phone,
      receiptFooter: values.footer,
    );
    if (!mounted) return;

    if (saved) {
      _acceptSavedValues(values);
    } else {
      setState(() => _isSaving = false);
    }
    final l10n = AppLocalizations.of(context)!;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(saved ? l10n.shopInformationSaved : l10n.error)),
    );
  }

  void _acceptSavedValues(_ShopInfoValues values) {
    _suppressChanges = true;
    _nameController.text = values.name;
    _addressController.text = values.address;
    _phoneController.text = values.phone;
    _footerController.text = values.footer;
    _initialName = values.name;
    _initialAddress = values.address;
    _initialPhone = values.phone;
    _initialFooter = values.footer;
    _suppressChanges = false;
    setState(() {
      _hasChanges = false;
      _isSaving = false;
    });
  }

  Future<void> _confirmDiscard() async {
    final l10n = AppLocalizations.of(context)!;
    final discard = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(l10n.discardChanges),
        content: Text(l10n.unsavedChanges),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: Text(l10n.cancel),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: Text(l10n.discardChanges),
          ),
        ],
      ),
    );
    if (discard != true || !mounted) return;
    setState(() => _hasChanges = false);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) Navigator.pop(context);
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return PopScope(
      canPop: !_hasChanges,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _confirmDiscard();
      },
      child: Scaffold(
        appBar: TajerAppBar(title: Text(l10n.shopAndReceipt)),
        body: ListView(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
          children: [
            Text(
              l10n.shopInfoSubtitle,
              style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                color: Theme.of(context).colorScheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 16),
            ShopReceiptPreview(
              shopName: _nameController.text,
              address: _addressController.text,
              phone: _phoneController.text,
              footer: _footerController.text,
            ),
            const SizedBox(height: 20),
            _FormSection(
              title: l10n.businessDetails,
              icon: AppIcons.shop,
              child: Column(
                children: [
                  _ShopTextField(
                    controller: _nameController,
                    label: l10n.shopName,
                    hint: l10n.shopNameHint,
                    icon: AppIcons.shop,
                    textInputAction: TextInputAction.next,
                    autofillHints: const [AutofillHints.organizationName],
                  ),
                  const SizedBox(height: 12),
                  _ShopTextField(
                    controller: _addressController,
                    label: l10n.shopAddress,
                    hint: l10n.shopAddressHint,
                    icon: AppIcons.location,
                    textInputAction: TextInputAction.next,
                    autofillHints: const [AutofillHints.fullStreetAddress],
                  ),
                  const SizedBox(height: 12),
                  _ShopTextField(
                    controller: _phoneController,
                    label: l10n.shopPhone,
                    hint: l10n.shopPhoneHint,
                    icon: AppIcons.phone,
                    keyboardType: TextInputType.phone,
                    textInputAction: TextInputAction.next,
                    autofillHints: const [AutofillHints.telephoneNumber],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            _FormSection(
              title: l10n.receiptMessage,
              icon: AppIcons.receiptFooter,
              child: _ShopTextField(
                controller: _footerController,
                label: l10n.receiptFooter,
                hint: l10n.receiptFooterHint,
                icon: AppIcons.receiptFooter,
                maxLines: 3,
                maxLength: 160,
                textInputAction: TextInputAction.done,
              ),
            ),
          ],
        ),
        bottomNavigationBar: _SaveBar(
          enabled: _hasChanges && !_isSaving,
          isSaving: _isSaving,
          onSave: _save,
        ),
      ),
    );
  }
}

class _ShopInfoValues {
  final String name;
  final String address;
  final String phone;
  final String footer;

  const _ShopInfoValues({
    required this.name,
    required this.address,
    required this.phone,
    required this.footer,
  });

  factory _ShopInfoValues.fromControllers({
    required TextEditingController name,
    required TextEditingController address,
    required TextEditingController phone,
    required TextEditingController footer,
  }) {
    return _ShopInfoValues(
      name: name.text.trim(),
      address: address.text.trim(),
      phone: phone.text.trim(),
      footer: footer.text.trim(),
    );
  }
}

class _FormSection extends StatelessWidget {
  final String title;
  final IconData icon;
  final Widget child;

  const _FormSection({
    required this.title,
    required this.icon,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Icon(icon, size: 20, color: theme.colorScheme.primary),
                const SizedBox(width: 8),
                Text(
                  title,
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            child,
          ],
        ),
      ),
    );
  }
}

class _ShopTextField extends StatelessWidget {
  final TextEditingController controller;
  final String label;
  final String hint;
  final IconData icon;
  final TextInputType? keyboardType;
  final TextInputAction? textInputAction;
  final Iterable<String>? autofillHints;
  final int maxLines;
  final int? maxLength;

  const _ShopTextField({
    required this.controller,
    required this.label,
    required this.hint,
    required this.icon,
    this.keyboardType,
    this.textInputAction,
    this.autofillHints,
    this.maxLines = 1,
    this.maxLength,
  });

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: controller,
      keyboardType: keyboardType,
      textInputAction: textInputAction,
      autofillHints: autofillHints,
      maxLines: maxLines,
      maxLength: maxLength,
      decoration: InputDecoration(
        labelText: label,
        hintText: hint,
        prefixIcon: Icon(icon),
        alignLabelWithHint: maxLines > 1,
      ),
    );
  }
}

class _SaveBar extends StatelessWidget {
  final bool enabled;
  final bool isSaving;
  final VoidCallback onSave;

  const _SaveBar({
    required this.enabled,
    required this.isSaving,
    required this.onSave,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);

    return SafeArea(
      child: Container(
        padding: const EdgeInsets.fromLTRB(16, 10, 16, 12),
        decoration: BoxDecoration(
          color: theme.colorScheme.surface,
          border: Border(
            top: BorderSide(color: theme.colorScheme.outlineVariant),
          ),
        ),
        child: FilledButton.icon(
          onPressed: enabled ? onSave : null,
          icon: isSaving
              ? const SizedBox.square(
                  dimension: 18,
                  child: CircularProgressIndicator(strokeWidth: 2),
                )
              : const Icon(AppIcons.save),
          label: Text(l10n.saveChanges),
        ),
      ),
    );
  }
}
