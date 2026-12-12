import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_icons.dart';
import '../../l10n/app_localizations.dart';
import '../../widgets/common/paper_header.dart';

/// Groups a phone number for display: 0555 12 34 56.
String formatPhoneGrouped(String raw) {
  final digits = raw.replaceAll(RegExp(r'[^0-9]'), '');
  if (digits.isEmpty) return raw.trim();

  final groups = <String>[];
  var index = 0;
  for (final size in [4, 2, 2, 2]) {
    if (index >= digits.length) break;
    final end = index + size > digits.length ? digits.length : index + size;
    groups.add(digits.substring(index, end));
    index = end;
  }
  if (index < digits.length) groups.add(digits.substring(index));
  return groups.join(' ');
}

/// Live receipt preview: how the shop's identity and footer print on a
/// receipt, updating as the fields above change.
class ShopReceiptPreview extends StatelessWidget {
  final String shopName;
  final String address;
  final String phone;
  final String footer;

  const ShopReceiptPreview({
    super.key,
    required this.shopName,
    required this.address,
    required this.phone,
    required this.footer,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final paper = PaperPalette.of(context);
    final dark = Theme.of(context).brightness == Brightness.dark;

    final name = shopName.trim().isEmpty ? l10n.appTitle : shopName.trim();
    final contactParts = <String>[
      if (address.trim().isNotEmpty) address.trim(),
      if (phone.trim().isNotEmpty) formatPhoneGrouped(phone),
    ];
    final footerText = footer.trim().isEmpty
        ? l10n.receiptMessage
        : footer.trim();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          paperSmallCaps(context, l10n.receiptPreview),
          style: paperBodyStyle(
            context,
            size: 11,
            weight: FontWeight.w600,
            color: paper.muted,
            letterSpacing: paperCapsSpacing(context),
          ),
        ),
        const SizedBox(height: 10),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 22),
          decoration: BoxDecoration(
            color: paper.card,
            border: Border.all(color: paper.border),
            borderRadius: BorderRadius.circular(18),
          ),
          child: Column(
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: dark ? AppColors.navPillDark : AppColors.navPill,
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  AppIcons.shop,
                  size: 20,
                  color: dark ? AppColors.inkDark : AppColors.ink,
                ),
              ),
              const SizedBox(height: 12),
              Text(
                name,
                textAlign: TextAlign.center,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: paperDisplayStyle(
                  context,
                  size: 24,
                  weight: FontWeight.w600,
                  color: paper.ink,
                ),
              ),
              if (contactParts.isNotEmpty) ...[
                const SizedBox(height: 6),
                Text(
                  contactParts.join(' · '),
                  textAlign: TextAlign.center,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontFamily: 'monospace',
                    fontSize: 12.5,
                    color: paper.muted,
                  ),
                ),
              ],
              const SizedBox(height: 14),
              _ReceiptRule(color: paper.border),
              const SizedBox(height: 12),
              Text(
                footerText,
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontFamily: paperDisplayFont(context),
                  fontStyle: FontStyle.italic,
                  fontSize: 14.5,
                  color: paper.muted,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _ReceiptRule extends StatelessWidget {
  final Color color;

  const _ReceiptRule({required this.color});

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final count = (constraints.maxWidth / 9).floor();
        return Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            for (var i = 0; i < count; i++)
              SizedBox(width: 4, child: Divider(color: color)),
          ],
        );
      },
    );
  }
}
