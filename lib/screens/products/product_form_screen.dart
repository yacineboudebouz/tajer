import 'package:flutter/material.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import 'package:provider/provider.dart';

import '../../core/theme/app_icons.dart';
import '../../core/utils/page_transitions.dart';
import '../../data/models/product.dart';
import '../../l10n/app_localizations.dart';
import '../../providers/category_provider.dart';
import '../../providers/product_provider.dart';
import '../../providers/settings_provider.dart';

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

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final currencySymbol =
        context.read<SettingsProvider>().settings.currencySymbol;

    return Scaffold(
      appBar: AppBar(
        title: Text(isEditing ? l10n.editProduct : l10n.addProduct),
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            TextFormField(
              controller: _nameController,
              decoration: InputDecoration(
                labelText: l10n.productName,
                hintText: l10n.productNameHint,
              ),
              validator: (value) {
                if (value == null || value.isEmpty) {
                  return l10n.requiredField;
                }
                return null;
              },
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: TextFormField(
                    controller: _priceController,
                    keyboardType: const TextInputType.numberWithOptions(
                      decimal: true,
                    ),
                    decoration: InputDecoration(
                      labelText: l10n.price,
                      hintText: l10n.priceHint,
                      prefixText: '$currencySymbol ',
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
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: TextFormField(
                    controller: _stockController,
                    keyboardType: TextInputType.number,
                    decoration: InputDecoration(
                      labelText: l10n.stock,
                      hintText: l10n.stockHint,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: TextFormField(
                    controller: _barcodeController,
                    decoration: InputDecoration(
                      labelText: l10n.barcode,
                      hintText: l10n.barcodeHint,
                    ),
                  ),
                ),
                IconButton(
                  icon: const Icon(AppIcons.scan),
                  onPressed: _openBarcodeScanner,
                ),
              ],
            ),
            const SizedBox(height: 16),
            DropdownButtonFormField<String>(
              initialValue: _selectedCategoryId,
              decoration: InputDecoration(labelText: l10n.category),
              items: [
                DropdownMenuItem(value: null, child: Text(l10n.noCategory)),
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
            const SizedBox(height: 16),
            TextFormField(
              controller: _descriptionController,
              decoration: InputDecoration(
                labelText: l10n.description,
                hintText: l10n.descriptionHint,
              ),
              maxLines: 3,
            ),
            const SizedBox(height: 24),
            FilledButton(onPressed: _saveProduct, child: Text(l10n.save)),
          ],
        ),
      ),
    );
  }

  void _saveProduct() {
    if (!_formKey.currentState!.validate()) return;

    final productProvider = context.read<ProductProvider>();
    final name = _nameController.text;
    final price = double.parse(_priceController.text);
    final barcode = _barcodeController.text.isEmpty
        ? null
        : _barcodeController.text;
    final stock = _stockController.text.isEmpty
        ? null
        : int.parse(_stockController.text);
    final description = _descriptionController.text.isEmpty
        ? null
        : _descriptionController.text;
    final categoryId = _selectedCategoryId ?? '';

    if (isEditing) {
      final updatedProduct = widget.product!.copyWith(
        name: name,
        price: price,
        barcode: barcode,
        stockQuantity: stock,
        description: description,
        categoryId: categoryId,
      );
      productProvider.updateProduct(updatedProduct);
    } else {
      productProvider.addProduct(
        name: name,
        price: price,
        barcode: barcode,
        description: description,
        categoryId: categoryId,
        stockQuantity: stock,
      );
    }

    Navigator.pop(context);
  }

  void _openBarcodeScanner() {
    Navigator.push(
      context,
      fadeSlideRoute((_) => _ProductBarcodeScanner(
            onBarcodeScanned: (barcode) {
              setState(() {
                _barcodeController.text = barcode;
              });
            },
          )),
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

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.scanBarcode),
        actions: [
          IconButton(
            icon: ValueListenableBuilder(
              valueListenable: _controller,
              builder: (context, state, child) {
                return Icon(
                  AppIcons.flash,
                  color: state.torchState == TorchState.on
                      ? Theme.of(context).colorScheme.primary
                      : null,
                );
              },
            ),
            onPressed: () => _controller.toggleTorch(),
          ),
        ],
      ),
      body: MobileScanner(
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
    );
  }
}
