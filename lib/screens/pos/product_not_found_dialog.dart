import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../l10n/app_localizations.dart';
import '../../providers/settings_provider.dart';

class ProductNotFoundDialog extends StatefulWidget {
  final String barcode;
  final void Function(String name, double price) onAddToCart;
  final VoidCallback onAddAsProduct;

  const ProductNotFoundDialog({
    super.key,
    required this.barcode,
    required this.onAddToCart,
    required this.onAddAsProduct,
  });

  @override
  State<ProductNotFoundDialog> createState() => _ProductNotFoundDialogState();
}

class _ProductNotFoundDialogState extends State<ProductNotFoundDialog> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _priceController = TextEditingController();

  @override
  void dispose() {
    _nameController.dispose();
    _priceController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final currencySymbol =
        context.read<SettingsProvider>().settings.currencySymbol;

    return AlertDialog(
      title: Text(l10n.unknownBarcode),
      content: Form(
        key: _formKey,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              widget.barcode,
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.secondary,
              ),
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _nameController,
              decoration: InputDecoration(
                labelText: l10n.itemName,
                hintText: l10n.itemNameHint,
              ),
              validator: (v) =>
                  (v == null || v.isEmpty) ? l10n.requiredField : null,
            ),
            const SizedBox(height: 8),
            TextFormField(
              controller: _priceController,
              keyboardType: const TextInputType.numberWithOptions(
                decimal: true,
              ),
              decoration: InputDecoration(
                labelText: l10n.price,
                hintText: l10n.priceHint,
                prefixText: '$currencySymbol ',
              ),
              validator: (v) {
                if (v == null || v.isEmpty) return l10n.requiredField;
                if (double.tryParse(v) == null) return l10n.invalidPrice;
                return null;
              },
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text(l10n.cancel),
        ),
        TextButton(
          onPressed: () {
            Navigator.pop(context);
            widget.onAddAsProduct();
          },
          child: Text(l10n.addProduct),
        ),
        FilledButton(
          onPressed: () {
            if (_formKey.currentState!.validate()) {
              widget.onAddToCart(
                _nameController.text,
                double.parse(_priceController.text),
              );
              Navigator.pop(context);
            }
          },
          child: Text(l10n.add),
        ),
      ],
    );
  }
}
