import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/theme/app_colors.dart';
import '../../l10n/app_localizations.dart';
import '../../providers/settings_provider.dart';
import '../../widgets/common/paper_header.dart';
import '../../widgets/common/tajer_app_bar.dart';
import 'shop_receipt_preview.dart';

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
    final paper = PaperPalette.of(context);
    final discard = await showDialog<bool>(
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
        title: Text(l10n.discardChanges),
        content: Text(l10n.unsavedChanges),
        actions: [
          TextButton(
            style: TextButton.styleFrom(foregroundColor: paper.ink),
            onPressed: () => Navigator.pop(dialogContext, false),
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

  Widget _sectionLabel(PaperPalette paper, String text) {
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

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final paper = PaperPalette.of(context);

    return PopScope(
      canPop: !_hasChanges,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _confirmDiscard();
      },
      child: Scaffold(
        backgroundColor: paper.bg,
        body: SafeArea(
          bottom: false,
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsetsDirectional.fromSTEB(8, 8, 20, 4),
                child: Row(
                  children: [
                    const AppBackButton(),
                    const SizedBox(width: 2),
                    Text(
                      l10n.shopAndReceipt,
                      style: paperDisplayStyle(
                        context,
                        size: 24,
                        weight: FontWeight.w600,
                        color: paper.ink,
                      ),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: ListView(
                  keyboardDismissBehavior:
                      ScrollViewKeyboardDismissBehavior.onDrag,
                  padding: const EdgeInsets.fromLTRB(20, 14, 20, 20),
                  children: [
                    ShopReceiptPreview(
                      shopName: _nameController.text,
                      address: _addressController.text,
                      phone: _phoneController.text,
                      footer: _footerController.text,
                    ),
                    const SizedBox(height: 22),
                    _sectionLabel(paper, l10n.businessDetails),
                    const SizedBox(height: 10),
                    _ShopTextField(
                      controller: _nameController,
                      hint: l10n.shopNameHint,
                      textInputAction: TextInputAction.next,
                      autofillHints: const [AutofillHints.organizationName],
                    ),
                    const SizedBox(height: 12),
                    _ShopTextField(
                      controller: _addressController,
                      hint: l10n.shopAddressHint,
                      textInputAction: TextInputAction.next,
                      autofillHints: const [AutofillHints.fullStreetAddress],
                    ),
                    const SizedBox(height: 12),
                    _ShopTextField(
                      controller: _phoneController,
                      hint: l10n.shopPhoneHint,
                      keyboardType: TextInputType.phone,
                      textInputAction: TextInputAction.next,
                      autofillHints: const [AutofillHints.telephoneNumber],
                      mono: true,
                    ),
                    const SizedBox(height: 20),
                    Row(
                      children: [
                        _sectionLabel(paper, l10n.receiptFooter),
                        const Spacer(),
                        Text(
                          '${_footerController.text.length}/160',
                          style:
                              paperBodyStyle(
                                context,
                                size: 12,
                                weight: FontWeight.w400,
                                color: paper.muted,
                              ).copyWith(
                                fontFeatures: const [
                                  FontFeature.tabularFigures(),
                                ],
                              ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    _ShopTextField(
                      controller: _footerController,
                      hint: l10n.receiptFooterHint,
                      minLines: 3,
                      maxLines: 3,
                      maxLength: 160,
                      textInputAction: TextInputAction.done,
                    ),
                  ],
                ),
              ),
            ],
          ),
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

class _ShopTextField extends StatelessWidget {
  final TextEditingController controller;
  final String hint;
  final TextInputType? keyboardType;
  final TextInputAction? textInputAction;
  final Iterable<String>? autofillHints;
  final int maxLines;
  final int? minLines;
  final int? maxLength;
  final bool mono;

  const _ShopTextField({
    required this.controller,
    required this.hint,
    this.keyboardType,
    this.textInputAction,
    this.autofillHints,
    this.maxLines = 1,
    this.minLines,
    this.maxLength,
    this.mono = false,
  });

  @override
  Widget build(BuildContext context) {
    final paper = PaperPalette.of(context);
    final error = Theme.of(context).colorScheme.error;
    OutlineInputBorder borderOf(Color color) => OutlineInputBorder(
      borderRadius: BorderRadius.circular(14),
      borderSide: BorderSide(color: color),
    );

    return TextField(
      controller: controller,
      keyboardType: keyboardType,
      textInputAction: textInputAction,
      autofillHints: autofillHints,
      maxLines: maxLines,
      minLines: minLines,
      maxLength: maxLength,
      style: mono
          ? TextStyle(fontFamily: 'monospace', fontSize: 15, color: paper.ink)
          : paperBodyStyle(
              context,
              size: 15,
              weight: FontWeight.w400,
              color: paper.ink,
            ),
      decoration: InputDecoration(
        hintText: hint,
        hintStyle: paperBodyStyle(
          context,
          size: 14.5,
          weight: FontWeight.w400,
          color: paper.muted,
        ),
        filled: true,
        fillColor: paper.card,
        counterText: '',
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 14,
        ),
        border: borderOf(paper.border),
        enabledBorder: borderOf(paper.border),
        focusedBorder: borderOf(paper.ink.withValues(alpha: 0.35)),
        errorBorder: borderOf(error),
        focusedErrorBorder: borderOf(error),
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
    final paper = PaperPalette.of(context);
    final bg = enabled ? paper.ink : paper.ink.withValues(alpha: 0.15);
    final fg = enabled ? paper.bg : paper.muted;

    return Container(
      color: paper.bg,
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 10, 20, 14),
          child: Material(
            color: bg,
            borderRadius: BorderRadius.circular(999),
            clipBehavior: Clip.antiAlias,
            child: InkWell(
              onTap: enabled ? onSave : null,
              child: SizedBox(
                height: 52,
                child: Center(
                  child: isSaving
                      ? SizedBox.square(
                          dimension: 20,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: paper.bg,
                          ),
                        )
                      : Text(
                          l10n.saveChanges,
                          style: paperBodyStyle(
                            context,
                            size: 15,
                            weight: FontWeight.w600,
                            color: fg,
                          ),
                        ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
