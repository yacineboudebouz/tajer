import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../l10n/app_localizations.dart';
import '../../providers/settings_provider.dart';

class ManualPriceDialog extends StatefulWidget {
  final void Function(String name, double price) onAdd;

  const ManualPriceDialog({super.key, required this.onAdd});

  @override
  State<ManualPriceDialog> createState() => _ManualPriceDialogState();
}

class _ManualPriceDialogState extends State<ManualPriceDialog> {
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
    final currencySymbol =
        context.read<SettingsProvider>().settings.currencySymbol;

    return AlertDialog(
      title: Text(l10n.addManualItem),
      content: Form(
        key: _formKey,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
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
        FilledButton(
          onPressed: () {
            if (_formKey.currentState!.validate()) {
              widget.onAdd(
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
