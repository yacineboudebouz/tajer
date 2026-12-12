import 'package:flutter/material.dart';
import 'package:intl/intl.dart' show DateFormat;
import 'package:provider/provider.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_icons.dart';
import '../../core/utils/digits.dart';
import '../../data/models/sale.dart';
import '../../data/models/sale_item.dart';
import '../../l10n/app_localizations.dart';
import '../../providers/settings_provider.dart';
import '../../services/receipt_share.dart';
import '../../widgets/common/paper_header.dart';
import '../../widgets/common/tajer_app_bar.dart';
import '../settings/shop_receipt_preview.dart';

class ReceiptScreen extends StatelessWidget {
  final Sale sale;

  const ReceiptScreen({super.key, required this.sale});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final paper = PaperPalette.of(context);
    final settings = context.read<SettingsProvider>().settings;
    final formatCurrency = context.read<SettingsProvider>().formatCurrency;

    return Scaffold(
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
                    l10n.receipt,
                    style: paperDisplayStyle(
                      context,
                      size: 24,
                      weight: FontWeight.w600,
                      color: paper.ink,
                    ),
                  ),
                  const Spacer(),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 7,
                    ),
                    decoration: BoxDecoration(
                      color: paper.ink == AppColors.inkDark
                          ? AppColors.navPillDark
                          : AppColors.navPill,
                      borderRadius: BorderRadius.circular(999),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Icons.check_circle_outline,
                          size: 14,
                          color: paper.ink,
                        ),
                        const SizedBox(width: 5),
                        Text(
                          l10n.paymentSuccessful,
                          style: paperBodyStyle(
                            context,
                            size: 12.5,
                            weight: FontWeight.w600,
                            color: paper.ink,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(20, 14, 20, 20),
                child: Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 380),
                    child: _ReceiptCard(
                      sale: sale,
                      shopName: settings.shopName.isNotEmpty
                          ? settings.shopName
                          : l10n.appTitle,
                      shopAddress: settings.shopAddress,
                      shopPhone: settings.shopPhone,
                      footer: settings.receiptFooter,
                      formatCurrency: formatCurrency,
                      totalLabel: l10n.cartTotal,
                      receivedLabel: l10n.received,
                      changeLabel: l10n.change,
                      otherLabel: l10n.other,
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: _ReceiptBar(
        paper: paper,
        newSaleLabel: l10n.newSale,
        shareLabel: l10n.shareReceipt,
        onNewSale: () => Navigator.pop(context),
        onShare: () => shareReceipt(context, sale),
      ),
    );
  }
}

class _ReceiptCard extends StatelessWidget {
  final Sale sale;
  final String shopName;
  final String shopAddress;
  final String shopPhone;
  final String footer;
  final String Function(double) formatCurrency;
  final String totalLabel;
  final String receivedLabel;
  final String changeLabel;
  final String otherLabel;

  const _ReceiptCard({
    required this.sale,
    required this.shopName,
    required this.shopAddress,
    required this.shopPhone,
    required this.footer,
    required this.formatCurrency,
    required this.totalLabel,
    required this.receivedLabel,
    required this.changeLabel,
    required this.otherLabel,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final paper = PaperPalette.of(context);
    final locale = Localizations.localeOf(context).toLanguageTag();
    final dateTime = Digits.toLatin(
      '${DateFormat('dd/MM/yyyy').format(sale.createdAt)} '
      '${DateFormat.Hm(locale).format(sale.createdAt)}',
    );
    final contactParts = <String>[
      if (shopAddress.trim().isNotEmpty) shopAddress.trim(),
      if (shopPhone.trim().isNotEmpty) formatPhoneGrouped(shopPhone),
    ];
    final regularItems = sale.items.where((item) => !item.isOtherAmount);
    final otherItems = sale.items.where((item) => item.isOtherAmount).toList();
    final itemRows = <Widget>[];
    for (final item in regularItems) {
      if (itemRows.isNotEmpty) {
        itemRows.add(Divider(height: 1, thickness: 1, color: paper.border));
      }
      itemRows.add(_ItemLine(item: item, formatCurrency: formatCurrency));
    }
    if (otherItems.isNotEmpty) {
      if (itemRows.isNotEmpty) {
        itemRows.add(Divider(height: 1, thickness: 1, color: paper.border));
      }
      itemRows.add(
        _OtherItemLine(
          items: otherItems,
          label: otherLabel,
          formatCurrency: formatCurrency,
        ),
      );
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 24),
      decoration: BoxDecoration(
        color: paper.card,
        border: Border.all(color: paper.border),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            shopName,
            textAlign: TextAlign.center,
            style: paperDisplayStyle(
              context,
              size: 28,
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
          const SizedBox(height: 8),
          Text(
            '${l10n.saleNumber(sale.saleNumber)} · $dateTime',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontFamily: 'monospace',
              fontSize: 12.5,
              color: paper.muted,
            ),
          ),
          const SizedBox(height: 16),
          _DashedRule(color: paper.border),
          const SizedBox(height: 6),
          ...itemRows,
          const SizedBox(height: 10),
          _DashedRule(color: paper.border),
          const SizedBox(height: 14),
          Row(
            children: [
              Text(
                totalLabel,
                style: paperBodyStyle(
                  context,
                  size: 15.5,
                  weight: FontWeight.w600,
                  color: paper.ink,
                ),
              ),
              const Spacer(),
              Text(
                formatCurrency(sale.totalAmount),
                style: paperDisplayStyle(
                  context,
                  size: 24,
                  weight: FontWeight.w600,
                  color: paper.ink,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          _TotalLine(
            paper: paper,
            label: receivedLabel,
            value: formatCurrency(sale.receivedAmount),
          ),
          const SizedBox(height: 5),
          _TotalLine(
            paper: paper,
            label: changeLabel,
            value: formatCurrency(sale.changeAmount),
          ),
          if (footer.isNotEmpty) ...[
            const SizedBox(height: 14),
            _DashedRule(color: paper.border),
            const SizedBox(height: 12),
            Text(
              footer,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontFamily: paperDisplayFont(context),
                fontStyle: FontStyle.italic,
                fontSize: 14.5,
                color: paper.muted,
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _ItemLine extends StatelessWidget {
  final SaleItem item;
  final String Function(double) formatCurrency;

  const _ItemLine({required this.item, required this.formatCurrency});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final paper = PaperPalette.of(context);

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 12),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  item.productName,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: paperBodyStyle(
                    context,
                    size: 15.5,
                    weight: FontWeight.w600,
                    color: paper.ink,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  l10n.unitPriceLine(
                    item.quantity,
                    formatCurrency(item.unitPrice),
                  ),
                  style: TextStyle(
                    fontFamily: 'monospace',
                    fontSize: 12,
                    color: paper.muted,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 10),
          Text(
            formatCurrency(item.subtotal),
            style: paperBodyStyle(
              context,
              size: 15.5,
              weight: FontWeight.w600,
              color: paper.ink,
            ).copyWith(fontFeatures: const [FontFeature.tabularFigures()]),
          ),
        ],
      ),
    );
  }
}

class _OtherItemLine extends StatelessWidget {
  final List<SaleItem> items;
  final String label;
  final String Function(double) formatCurrency;

  const _OtherItemLine({
    required this.items,
    required this.label,
    required this.formatCurrency,
  });

  @override
  Widget build(BuildContext context) {
    final paper = PaperPalette.of(context);
    final total = items.fold<double>(0, (sum, item) => sum + item.subtotal);
    final equation = items
        .map((item) => formatCurrency(item.unitPrice))
        .join(' + ');

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 12),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: paperBodyStyle(
                    context,
                    size: 15.5,
                    weight: FontWeight.w600,
                    color: paper.ink,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  equation,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontFamily: 'monospace',
                    fontSize: 12,
                    color: paper.muted,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 10),
          Text(
            formatCurrency(total),
            style: paperBodyStyle(
              context,
              size: 15.5,
              weight: FontWeight.w600,
              color: paper.ink,
            ).copyWith(fontFeatures: const [FontFeature.tabularFigures()]),
          ),
        ],
      ),
    );
  }
}

class _TotalLine extends StatelessWidget {
  final PaperPalette paper;
  final String label;
  final String value;

  const _TotalLine({
    required this.paper,
    required this.label,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Text(
          label,
          style: paperBodyStyle(
            context,
            size: 14,
            weight: FontWeight.w400,
            color: paper.muted,
          ),
        ),
        const Spacer(),
        Text(
          value,
          style: paperBodyStyle(
            context,
            size: 14.5,
            weight: FontWeight.w500,
            color: paper.ink,
          ).copyWith(fontFeatures: const [FontFeature.tabularFigures()]),
        ),
      ],
    );
  }
}

class _DashedRule extends StatelessWidget {
  final Color color;

  const _DashedRule({required this.color});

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

class _ReceiptBar extends StatelessWidget {
  final PaperPalette paper;
  final String newSaleLabel;
  final String shareLabel;
  final VoidCallback onNewSale;
  final VoidCallback onShare;

  const _ReceiptBar({
    required this.paper,
    required this.newSaleLabel,
    required this.shareLabel,
    required this.onNewSale,
    required this.onShare,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: paper.bg,
        border: Border(top: BorderSide(color: paper.border)),
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 10, 20, 14),
          child: Row(
            children: [
              Material(
                color: paper.card,
                shape: StadiumBorder(side: BorderSide(color: paper.border)),
                clipBehavior: Clip.antiAlias,
                child: InkWell(
                  onTap: onNewSale,
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 22),
                    child: SizedBox(
                      height: 52,
                      child: Center(
                        child: Text(
                          newSaleLabel,
                          style: paperBodyStyle(
                            context,
                            size: 15,
                            weight: FontWeight.w600,
                            color: paper.ink,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                flex: 2,
                child: Material(
                  color: paper.ink,
                  borderRadius: BorderRadius.circular(999),
                  clipBehavior: Clip.antiAlias,
                  child: InkWell(
                    onTap: onShare,
                    child: SizedBox(
                      height: 52,
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(AppIcons.share, size: 17, color: paper.bg),
                          const SizedBox(width: 8),
                          Text(
                            shareLabel,
                            style: paperBodyStyle(
                              context,
                              size: 15,
                              weight: FontWeight.w600,
                              color: paper.bg,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
