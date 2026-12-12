import 'package:flutter/material.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import 'package:provider/provider.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_icons.dart';
import '../../core/utils/page_transitions.dart';
import '../../data/models/product.dart';
import '../../l10n/app_localizations.dart';
import '../../providers/category_provider.dart';
import '../../providers/product_provider.dart';
import '../../providers/settings_provider.dart';
import '../../widgets/common/paper_header.dart';
import '../../widgets/common/tajer_app_bar.dart';

class ProductFormScreen extends StatefulWidget {
  final Product? product;
  final String? initialBarcode;

  const ProductFormScreen({super.key, this.product, this.initialBarcode});

  @override
  State<ProductFormScreen> createState() => _ProductFormScreenState();
}

class _ProductFormScreenState extends State<ProductFormScreen> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _nameController;
  late TextEditingController _priceController;
  late TextEditingController _barcodeController;
  late TextEditingController _stockController;
  late TextEditingController _descriptionController;
  String? _selectedCategoryId;
  bool _isSaving = false;

  bool get isEditing => widget.product != null;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.product?.name ?? '');
    _priceController = TextEditingController(
      text: widget.product?.price.toString() ?? '',
    );
    _barcodeController = TextEditingController(
      text: widget.product?.barcode ?? widget.initialBarcode ?? '',
    );
    _stockController = TextEditingController(
      text: widget.product?.stockQuantity?.toString() ?? '',
    );
    _descriptionController = TextEditingController(
      text: widget.product?.description ?? '',
    );
    final catId = widget.product?.categoryId;
    _selectedCategoryId = (catId == null || catId.isEmpty) ? null : catId;
  }

  @override
  void dispose() {
    _nameController.dispose();
    _priceController.dispose();
    _barcodeController.dispose();
    _stockController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  TextStyle _fieldTextStyle(PaperPalette paper) => paperBodyStyle(
    context,
    size: 15,
    weight: FontWeight.w400,
    color: paper.ink,
  );

  InputDecoration _fieldDecoration(PaperPalette paper, {String? hintText}) {
    final error = Theme.of(context).colorScheme.error;
    OutlineInputBorder borderOf(Color color) => OutlineInputBorder(
      borderRadius: BorderRadius.circular(14),
      borderSide: BorderSide(color: color),
    );

    return InputDecoration(
      hintText: hintText,
      hintStyle: paperBodyStyle(
        context,
        size: 14.5,
        weight: FontWeight.w400,
        color: paper.muted,
      ),
      filled: true,
      fillColor: paper.card,
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      border: borderOf(paper.border),
      enabledBorder: borderOf(paper.border),
      focusedBorder: borderOf(paper.ink.withValues(alpha: 0.35)),
      errorBorder: borderOf(error),
      focusedErrorBorder: borderOf(error),
    );
  }

  Widget _fieldLabel(PaperPalette paper, String text) {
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
    final currencySymbol = context
        .read<SettingsProvider>()
        .settings
        .currencySymbol;

    return Scaffold(
      backgroundColor: paper.bg,
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            _FormHeader(
              paper: paper,
              title: isEditing ? l10n.editProduct : l10n.addProduct,
            ),
            Expanded(
              child: Form(
                key: _formKey,
                child: ListView(
                  keyboardDismissBehavior:
                      ScrollViewKeyboardDismissBehavior.onDrag,
                  padding: const EdgeInsets.fromLTRB(20, 14, 20, 20),
                  children: [
                    _fieldLabel(paper, l10n.productName),
                    const SizedBox(height: 8),
                    TextFormField(
                      controller: _nameController,
                      style: _fieldTextStyle(paper),
                      decoration: _fieldDecoration(
                        paper,
                        hintText: l10n.productNameHint,
                      ),
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return l10n.requiredField;
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 18),
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              _fieldLabel(
                                paper,
                                '${l10n.price} ($currencySymbol)',
                              ),
                              const SizedBox(height: 8),
                              TextFormField(
                                controller: _priceController,
                                keyboardType:
                                    const TextInputType.numberWithOptions(
                                      decimal: true,
                                    ),
                                style: _fieldTextStyle(paper),
                                decoration: _fieldDecoration(
                                  paper,
                                  hintText: l10n.priceHint,
                                ),
                                validator: (value) {
                                  if (value == null || value.isEmpty) {
                                    return l10n.requiredField;
                                  }
                                  if (double.tryParse(value) == null) {
                                    return l10n.invalidPrice;
                                  }
                                  return null;
                                },
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              _fieldLabel(
                                paper,
                                isEditing ? l10n.stock : l10n.initialStock,
                              ),
                              const SizedBox(height: 8),
                              TextFormField(
                                controller: _stockController,
                                keyboardType: TextInputType.number,
                                style: _fieldTextStyle(paper),
                                decoration: _fieldDecoration(
                                  paper,
                                  hintText: l10n.stockHint,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 18),
                    _fieldLabel(paper, l10n.barcode),
                    const SizedBox(height: 8),
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: TextFormField(
                            controller: _barcodeController,
                            style: TextStyle(
                              fontFamily: 'monospace',
                              fontSize: 15,
                              color: paper.ink,
                            ),
                            decoration: _fieldDecoration(
                              paper,
                              hintText: l10n.barcodeHint,
                            ),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Material(
                          color: AppColors.navPill,
                          borderRadius: BorderRadius.circular(14),
                          clipBehavior: Clip.antiAlias,
                          child: InkWell(
                            onTap: _openBarcodeScanner,
                            child: const SizedBox(
                              width: 48,
                              height: 48,
                              child: Icon(
                                AppIcons.scan,
                                size: 20,
                                color: AppColors.ink,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 18),
                    _fieldLabel(paper, l10n.category),
                    const SizedBox(height: 8),
                    DropdownButtonFormField<String>(
                      initialValue: _selectedCategoryId,
                      style: _fieldTextStyle(paper),
                      icon: Icon(
                        Icons.keyboard_arrow_down,
                        size: 20,
                        color: paper.muted,
                      ),
                      decoration: _fieldDecoration(paper),
                      items: [
                        DropdownMenuItem(
                          value: null,
                          child: Text(l10n.noCategory),
                        ),
                        ...context.read<CategoryProvider>().categories.map(
                          (category) => DropdownMenuItem(
                            value: category.id,
                            child: Text(category.name),
                          ),
                        ),
                      ],
                      onChanged: (value) {
                        setState(() {
                          _selectedCategoryId = value;
                        });
                      },
                    ),
                    const SizedBox(height: 18),
                    _fieldLabel(paper, l10n.notesOptional),
                    const SizedBox(height: 8),
                    TextFormField(
                      controller: _descriptionController,
                      style: _fieldTextStyle(paper),
                      decoration: _fieldDecoration(
                        paper,
                        hintText: l10n.notesHint,
                      ),
                      minLines: 3,
                      maxLines: 3,
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: _SaveBar(
        paper: paper,
        label: l10n.saveProduct,
        isSaving: _isSaving,
        onTap: _isSaving ? null : _saveProduct,
      ),
    );
  }

  Future<void> _saveProduct() async {
    if (_isSaving) return;
    if (!_formKey.currentState!.validate()) return;

    final productProvider = context.read<ProductProvider>();
    final messenger = ScaffoldMessenger.of(context);
    final navigator = Navigator.of(context);
    final l10n = AppLocalizations.of(context)!;
    final name = _nameController.text.trim();
    final price = double.parse(_priceController.text);
    final trimmedBarcode = _barcodeController.text.trim();
    final barcode = trimmedBarcode.isEmpty ? null : trimmedBarcode;
    final stock = _stockController.text.isEmpty
        ? null
        : int.parse(_stockController.text);
    final description = _descriptionController.text.isEmpty
        ? null
        : _descriptionController.text;
    final categoryId = _selectedCategoryId ?? '';

    setState(() => _isSaving = true);

    final saved = isEditing
        ? await productProvider.updateProduct(
            widget.product!.copyWith(
              name: name,
              price: price,
              barcode: barcode,
              stockQuantity: stock,
              description: description,
              categoryId: categoryId,
            ),
          )
        : await productProvider.addProduct(
            name: name,
            price: price,
            barcode: barcode,
            description: description,
            categoryId: categoryId,
            stockQuantity: stock,
          );

    if (!mounted) return;

    if (!saved) {
      // Keep the form open and say what happened. Silently popping here made a
      // failed save look identical to a successful one.
      setState(() => _isSaving = false);
      messenger.showSnackBar(
        SnackBar(
          content: Text(l10n.saveFailed),
          backgroundColor: Theme.of(context).colorScheme.error,
        ),
      );
      return;
    }

    navigator.pop();
  }

  void _openBarcodeScanner() {
    FocusManager.instance.primaryFocus?.unfocus();
    Navigator.push(
      context,
      scannerRoute(
        (_) => _ProductBarcodeScanner(
          onBarcodeScanned: (barcode) {
            setState(() {
              _barcodeController.text = barcode;
            });
          },
        ),
      ),
    );
  }
}

class _FormHeader extends StatelessWidget {
  final PaperPalette paper;
  final String title;

  const _FormHeader({required this.paper, required this.title});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsetsDirectional.fromSTEB(8, 8, 20, 4),
      child: Row(
        children: [
          const AppBackButton(),
          const SizedBox(width: 2),
          Text(
            title,
            style: paperDisplayStyle(
              context,
              size: 24,
              weight: FontWeight.w600,
              color: paper.ink,
            ),
          ),
        ],
      ),
    );
  }
}

class _SaveBar extends StatelessWidget {
  final PaperPalette paper;
  final String label;
  final bool isSaving;
  final VoidCallback? onTap;

  const _SaveBar({
    required this.paper,
    required this.label,
    required this.isSaving,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      color: paper.bg,
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 10, 20, 14),
          child: Material(
            color: paper.ink,
            borderRadius: BorderRadius.circular(999),
            clipBehavior: Clip.antiAlias,
            child: InkWell(
              onTap: onTap,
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
                          label,
                          style: paperBodyStyle(
                            context,
                            size: 15,
                            weight: FontWeight.w600,
                            color: paper.bg,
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

class _ProductBarcodeScanner extends StatefulWidget {
  final ValueChanged<String> onBarcodeScanned;

  const _ProductBarcodeScanner({required this.onBarcodeScanned});

  @override
  State<_ProductBarcodeScanner> createState() => _ProductBarcodeScannerState();
}

class _ProductBarcodeScannerState extends State<_ProductBarcodeScanner> {
  final MobileScannerController _controller = MobileScannerController(
    detectionSpeed: DetectionSpeed.normal,
    facing: CameraFacing.back,
  );
  bool _handled = false;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final paper = PaperPalette.of(context);
    final dark = Theme.of(context).brightness == Brightness.dark;
    final mintBg = dark ? AppColors.navPillDark : AppColors.navPill;
    final mintFg = dark ? AppColors.inkDark : AppColors.ink;

    return Scaffold(
      backgroundColor: paper.bg,
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsetsDirectional.fromSTEB(8, 8, 12, 4),
              child: Row(
                children: [
                  const AppBackButton(),
                  const SizedBox(width: 2),
                  Text(
                    l10n.scanBarcode,
                    style: paperDisplayStyle(
                      context,
                      size: 24,
                      weight: FontWeight.w600,
                      color: paper.ink,
                    ),
                  ),
                  const Spacer(),
                  ValueListenableBuilder(
                    valueListenable: _controller,
                    builder: (context, state, child) {
                      final torchOn = state.torchState == TorchState.on;
                      return IconButton(
                        icon: const Icon(AppIcons.flash, size: 20),
                        color: torchOn ? mintFg : paper.ink,
                        tooltip: l10n.flashlight,
                        onPressed: () => _controller.toggleTorch(),
                        style: IconButton.styleFrom(
                          shape: const CircleBorder(),
                          backgroundColor: torchOn
                              ? mintBg
                              : Colors.transparent,
                          padding: EdgeInsets.zero,
                          fixedSize: const Size(40, 40),
                        ),
                      );
                    },
                  ),
                ],
              ),
            ),
            Expanded(
              child: MobileScanner(
                controller: _controller,
                onDetect: (capture) {
                  if (_handled) return;
                  final barcodes = capture.barcodes;
                  for (final barcode in barcodes) {
                    if (barcode.rawValue != null) {
                      _handled = true;
                      widget.onBarcodeScanned(barcode.rawValue!);
                      Navigator.pop(context);
                      break;
                    }
                  }
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
