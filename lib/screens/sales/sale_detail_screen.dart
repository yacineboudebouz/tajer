import 'package:flutter/material.dart';
import 'package:intl/intl.dart' show DateFormat;
import 'package:provider/provider.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_icons.dart';
import '../../core/utils/digits.dart';
import '../../data/models/enums.dart';
import '../../data/models/sale.dart';
import '../../data/models/sale_item.dart';
import '../../l10n/app_localizations.dart';
import '../../providers/settings_provider.dart';
import '../../services/receipt_share.dart';
import '../../widgets/common/paper_header.dart';
import '../../widgets/common/tajer_app_bar.dart';

class SaleDetailScreen extends StatelessWidget {
  final Sale sale;

  const SaleDetailScreen({super.key, required this.sale});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final paper = PaperPalette.of(context);
    final formatCurrency = context.read<SettingsProvider>().formatCurrency;
    final localeName = Localizations.localeOf(context).toLanguageTag();
    final totalQuantity = sale.items.fold<int>(
      0,
      (sum, item) => sum + item.quantity,
    );

    return Scaffold(
      backgroundColor: paper.bg,
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            _DetailHeader(paper: paper, title: l10n.saleDetails),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _HeaderCard(
                      paper: paper,
                      sale: sale,
                      localeName: localeName,
                    ),
                    const SizedBox(height: 20),
                    Text(
                      paperSmallCaps(
                        context,
                        '${l10n.saleItems} ($totalQuantity)',
                      ),
                      style: paperBodyStyle(
                        context,
                        size: 11,
                        weight: FontWeight.w600,
                        color: paper.muted,
                        letterSpacing: paperCapsSpacing(context),
                      ),
                    ),
                    const SizedBox(height: 8),
                    _ItemsCard(
                      paper: paper,
                      items: sale.items,
                      formatCurrency: formatCurrency,
                    ),
                    const SizedBox(height: 14),
                    _TotalsCard(
                      paper: paper,
                      sale: sale,
                      formatCurrency: formatCurrency,
                    ),
                    const SizedBox(height: 18),
                    _ShareButton(
                      paper: paper,
                      label: l10n.shareReceipt,
                      onTap: () => shareReceipt(context, sale),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _DetailHeader extends StatelessWidget {
  final PaperPalette paper;
  final String title;

  const _DetailHeader({required this.paper, required this.title});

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

BoxDecoration _cardDecoration(PaperPalette paper) => BoxDecoration(
  color: paper.card,
  border: Border.all(color: paper.border),
  borderRadius: BorderRadius.circular(18),
);

class _HeaderCard extends StatelessWidget {
  final PaperPalette paper;
  final Sale sale;
  final String localeName;

  const _HeaderCard({
    required this.paper,
    required this.sale,
    required this.localeName,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return Container(
      padding: const EdgeInsets.all(18),
      decoration: _cardDecoration(paper),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text(
                l10n.saleNumber(sale.saleNumber),
                style: paperDisplayStyle(
                  context,
                  size: 26,
                  weight: FontWeight.w600,
                  color: paper.ink,
                ),
              ),
              const Spacer(),
              _StatusChip(paper: paper, status: sale.status),
            ],
          ),
          const SizedBox(height: 14),
          Divider(height: 1, thickness: 1, color: paper.border),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: _InfoColumn(
                  paper: paper,
                  label: paperSmallCaps(context, l10n.saleDate),
                  value: Digits.toLatin(
                    DateFormat('dd/MM/yyyy').format(sale.createdAt),
                  ),
                ),
              ),
              Expanded(
                child: _InfoColumn(
                  paper: paper,
                  label: paperSmallCaps(context, l10n.saleTime),
                  value: Digits.toLatin(
                    DateFormat.Hm(localeName).format(sale.createdAt),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _InfoColumn extends StatelessWidget {
  final PaperPalette paper;
  final String label;
  final String value;

  const _InfoColumn({
    required this.paper,
    required this.label,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: paperBodyStyle(
            context,
            size: 10.5,
            weight: FontWeight.w600,
            color: paper.muted,
            letterSpacing: paperCapsSpacing(context),
          ),
        ),
        const SizedBox(height: 4),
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

class _StatusChip extends StatelessWidget {
  final PaperPalette paper;
  final SaleStatus status;

  const _StatusChip({required this.paper, required this.status});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final dark = Theme.of(context).brightness == Brightness.dark;

    final (String label, Color bg, Color fg) = switch (status) {
      SaleStatus.completed => (
        l10n.saleStatusCompleted,
        dark ? AppColors.navPillDark : AppColors.navPill,
        dark ? AppColors.inkDark : AppColors.ink,
      ),
      SaleStatus.refunded => (
        l10n.saleStatusRefunded,
        AppColors.chipAmber,
        AppColors.ink,
      ),
      SaleStatus.cancelled => (
        l10n.saleStatusCancelled,
        AppColors.chipGray,
        AppColors.ink,
      ),
    };

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(
        label,
        style: paperBodyStyle(
          context,
          size: 12.5,
          weight: FontWeight.w600,
          color: fg,
        ),
      ),
    );
  }
}

class _ItemsCard extends StatelessWidget {
  final PaperPalette paper;
  final List<SaleItem> items;
  final String Function(double) formatCurrency;

  const _ItemsCard({
    required this.paper,
    required this.items,
    required this.formatCurrency,
  });

  @override
  Widget build(BuildContext context) {
    final regularItems = items.where((item) => !item.isOtherAmount).toList();
    final otherItems = items.where((item) => item.isOtherAmount).toList();
    final rowCount = regularItems.length + (otherItems.isEmpty ? 0 : 1);

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 4),
      decoration: _cardDecoration(paper),
      child: Column(
        children: [
          for (var index = 0; index < rowCount; index++) ...[
            if (index == regularItems.length && otherItems.isNotEmpty)
              _OtherItemRow(
                paper: paper,
                items: otherItems,
                formatCurrency: formatCurrency,
              )
            else
              _ItemRow(
                paper: paper,
                item: regularItems[index],
                formatCurrency: formatCurrency,
              ),
            if (index < rowCount - 1)
              Divider(height: 1, thickness: 1, color: paper.border),
          ],
        ],
      ),
    );
  }
}

class _ItemRow extends StatelessWidget {
  final PaperPalette paper;
  final SaleItem item;
  final String Function(double) formatCurrency;

  const _ItemRow({
    required this.paper,
    required this.item,
    required this.formatCurrency,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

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
                    size: 15,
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
              size: 15,
              weight: FontWeight.w600,
              color: paper.ink,
            ).copyWith(fontFeatures: const [FontFeature.tabularFigures()]),
          ),
        ],
      ),
    );
  }
}

class _OtherItemRow extends StatelessWidget {
  final PaperPalette paper;
  final List<SaleItem> items;
  final String Function(double) formatCurrency;

  const _OtherItemRow({
    required this.paper,
    required this.items,
    required this.formatCurrency,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final dark = Theme.of(context).brightness == Brightness.dark;
    final total = items.fold<double>(0, (sum, item) => sum + item.subtotal);
    final equation = items
        .map((item) => formatCurrency(item.unitPrice))
        .join(' + ');

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 12),
      child: Row(
        children: [
          Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              color: dark ? AppColors.navPillDark : AppColors.navPill,
              borderRadius: BorderRadius.circular(11),
            ),
            child: Icon(
              AppIcons.calculator,
              size: 18,
              color: dark ? AppColors.inkDark : AppColors.ink,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  l10n.other,
                  style: paperBodyStyle(
                    context,
                    size: 15,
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
              size: 15,
              weight: FontWeight.w600,
              color: paper.ink,
            ).copyWith(fontFeatures: const [FontFeature.tabularFigures()]),
          ),
        ],
      ),
    );
  }
}

class _TotalsCard extends StatelessWidget {
  final PaperPalette paper;
  final Sale sale;
  final String Function(double) formatCurrency;

  const _TotalsCard({
    required this.paper,
    required this.sale,
    required this.formatCurrency,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return Container(
      padding: const EdgeInsets.all(18),
      decoration: _cardDecoration(paper),
      child: Column(
        children: [
          _MoneyRow(
            paper: paper,
            label: l10n.cartTotal,
            value: sale.totalAmount,
            formatCurrency: formatCurrency,
          ),
          const SizedBox(height: 10),
          _MoneyRow(
            paper: paper,
            label: l10n.received,
            value: sale.receivedAmount,
            formatCurrency: formatCurrency,
          ),
          const SizedBox(height: 12),
          Divider(height: 1, thickness: 1, color: paper.border),
          const SizedBox(height: 12),
          Row(
            children: [
              Text(
                l10n.change,
                style: paperBodyStyle(
                  context,
                  size: 15,
                  weight: FontWeight.w600,
                  color: paper.ink,
                ),
              ),
              const Spacer(),
              Text(
                formatCurrency(sale.changeAmount),
                style: paperDisplayStyle(
                  context,
                  size: 22,
                  weight: FontWeight.w600,
                  color: paper.ink,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _MoneyRow extends StatelessWidget {
  final PaperPalette paper;
  final String label;
  final double value;
  final String Function(double) formatCurrency;

  const _MoneyRow({
    required this.paper,
    required this.label,
    required this.value,
    required this.formatCurrency,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Text(
          label,
          style: paperBodyStyle(
            context,
            size: 13.5,
            weight: FontWeight.w400,
            color: paper.muted,
          ),
        ),
        const Spacer(),
        Text(
          formatCurrency(value),
          style: paperBodyStyle(
            context,
            size: 15,
            weight: FontWeight.w600,
            color: paper.ink,
          ).copyWith(fontFeatures: const [FontFeature.tabularFigures()]),
        ),
      ],
    );
  }
}

class _ShareButton extends StatelessWidget {
  final PaperPalette paper;
  final String label;
  final VoidCallback onTap;

  const _ShareButton({
    required this.paper,
    required this.label,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: paper.ink,
      borderRadius: BorderRadius.circular(999),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: SizedBox(
          height: 52,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(AppIcons.share, size: 17, color: paper.bg),
              const SizedBox(width: 8),
              Text(
                label,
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
    );
  }
}
