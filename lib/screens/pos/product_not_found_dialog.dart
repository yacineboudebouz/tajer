import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../l10n/app_localizations.dart';
import '../../providers/settings_provider.dart';
import '../../widgets/common/paper_header.dart';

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

  void _submitAndClose(BuildContext dialogContext) {
    if (_formKey.currentState!.validate()) {
      widget.onAddToCart(
        _nameController.text,
        double.parse(_priceController.text),
      );
      Navigator.pop(dialogContext);
    }
  }

  InputDecoration _fieldDecoration(
    PaperPalette paper, {
    String? hintText,
    String? suffixText,
  }) {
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
      suffixText: suffixText,
      suffixStyle: paperBodyStyle(
        context,
        size: 14,
        weight: FontWeight.w500,
        color: paper.muted,
      ),
      filled: true,
      fillColor: paper.bg,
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
    final fieldStyle = paperBodyStyle(
      context,
      size: 15,
      weight: FontWeight.w400,
      color: paper.ink,
    );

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
      title: Text(l10n.unknownBarcode),
      content: Form(
        key: _formKey,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              widget.barcode,
              style: TextStyle(
                fontFamily: 'monospace',
                fontSize: 13,
                color: paper.muted,
              ),
            ),
            const SizedBox(height: 16),
            _fieldLabel(paper, l10n.itemName),
            const SizedBox(height: 8),
            TextFormField(
              controller: _nameController,
              style: fieldStyle,
              autofocus: true,
              textInputAction: TextInputAction.next,
              decoration: _fieldDecoration(paper, hintText: l10n.itemNameHint),
              validator: (v) =>
                  (v == null || v.isEmpty) ? l10n.requiredField : null,
            ),
            const SizedBox(height: 16),
            _fieldLabel(paper, l10n.price),
            const SizedBox(height: 8),
            TextFormField(
              controller: _priceController,
              keyboardType: const TextInputType.numberWithOptions(
                decimal: true,
              ),
              style: fieldStyle.copyWith(
                fontFeatures: const [FontFeature.tabularFigures()],
              ),
              textInputAction: TextInputAction.done,
              onFieldSubmitted: (_) => _submitAndClose(context),
              decoration: _fieldDecoration(
                paper,
                hintText: l10n.priceHint,
                suffixText: currencySymbol,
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
          style: TextButton.styleFrom(foregroundColor: paper.ink),
          onPressed: () => Navigator.pop(context),
          child: Text(l10n.cancel),
        ),
        TextButton(
          style: TextButton.styleFrom(
            foregroundColor: paper.ink,
            textStyle: paperBodyStyle(
              context,
              size: 15,
              weight: FontWeight.w600,
              color: paper.ink,
            ),
          ),
          onPressed: () {
            Navigator.pop(context);
            widget.onAddAsProduct();
          },
          child: Text(l10n.addProduct),
        ),
        FilledButton(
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
          onPressed: () => _submitAndClose(context),
          child: Text(l10n.add),
        ),
      ],
    );
  }
}
