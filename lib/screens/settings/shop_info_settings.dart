import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../l10n/app_localizations.dart';
import '../../providers/settings_provider.dart';

/// Edits the shop information printed on receipts (name, address, phone,
/// thank-you footer). Saved to [SettingsProvider].
class ShopInfoSection extends StatefulWidget {
  const ShopInfoSection({super.key});

  @override
  State<ShopInfoSection> createState() => _ShopInfoSectionState();
}

class _ShopInfoSectionState extends State<ShopInfoSection> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _name;
  late final TextEditingController _address;
  late final TextEditingController _phone;
  late final TextEditingController _footer;

  @override
  void initState() {
    super.initState();
    final s = context.read<SettingsProvider>().settings;
    _name = TextEditingController(text: s.shopName);
    _address = TextEditingController(text: s.shopAddress);
    _phone = TextEditingController(text: s.shopPhone);
    _footer = TextEditingController(text: s.receiptFooter);
  }

  @override
  void dispose() {
    _name.dispose();
    _address.dispose();
    _phone.dispose();
    _footer.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return Form(
      key: _formKey,
      child: Column(
        children: [
          TextFormField(
            controller: _name,
            decoration: InputDecoration(
              labelText: l10n.shopName,
              hintText: l10n.shopNameHint,
            ),
          ),
          const SizedBox(height: 12),
          TextFormField(
            controller: _address,
            decoration: InputDecoration(
              labelText: l10n.shopAddress,
              hintText: l10n.shopAddressHint,
            ),
          ),
          const SizedBox(height: 12),
          TextFormField(
            controller: _phone,
            keyboardType: TextInputType.phone,
            decoration: InputDecoration(
              labelText: l10n.shopPhone,
              hintText: l10n.shopPhoneHint,
            ),
          ),
          const SizedBox(height: 12),
          TextFormField(
            controller: _footer,
            decoration: InputDecoration(
              labelText: l10n.receiptFooter,
              hintText: l10n.receiptFooterHint,
            ),
            maxLines: 2,
          ),
          const SizedBox(height: 12),
          FilledButton(
            onPressed: _save,
            child: Text(l10n.save),
          ),
        ],
      ),
    );
  }

  void _save() {
    final provider = context.read<SettingsProvider>();
    provider
      ..setShopName(_name.text.trim())
      ..setShopAddress(_address.text.trim())
      ..setShopPhone(_phone.text.trim())
      ..setReceiptFooter(_footer.text.trim());

    final l10n = AppLocalizations.of(context)!;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(l10n.success)),
    );
  }
}
