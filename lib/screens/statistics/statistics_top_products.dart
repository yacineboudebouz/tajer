import 'package:flutter/material.dart';

import '../../data/models/sales_summary.dart';
import '../../l10n/app_localizations.dart';

class StatisticsTopProducts extends StatelessWidget {
  final List<TopSellingProduct> products;

  const StatisticsTopProducts({super.key, required this.products});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: theme.colorScheme.surface,
        border: Border.all(color: theme.colorScheme.outlineVariant),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            l10n.topProducts,
            style: theme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 20),
          if (products.isEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 32),
              child: Text(
                l10n.noSalesData,
                textAlign: TextAlign.center,
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
            )
          else
            _ProductRows(products: products),
        ],
      ),
    );
  }
}

class _ProductRows extends StatelessWidget {
  final List<TopSellingProduct> products;

  const _ProductRows({required this.products});

  @override
  Widget build(BuildContext context) {
    final maximum = products
        .map((product) => product.quantity)
        .reduce((a, b) => a > b ? a : b)
        .clamp(1, 1 << 31);

    return Column(
      children: [
        for (var index = 0; index < products.length; index++) ...[
          _ProductRow(
            rank: index + 1,
            product: products[index],
            fraction: products[index].quantity / maximum,
          ),
          if (index != products.length - 1) const SizedBox(height: 18),
        ],
      ],
    );
  }
}

class _ProductRow extends StatelessWidget {
  final int rank;
  final TopSellingProduct product;
  final double fraction;

  const _ProductRow({
    required this.rank,
    required this.product,
    required this.fraction,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          width: 28,
          child: Text(
            rank.toString().padLeft(2, '0'),
            style: theme.textTheme.labelMedium?.copyWith(
              color: colors.onSurfaceVariant,
              fontWeight: FontWeight.w700,
              fontFeatures: const [FontFeature.tabularFigures()],
            ),
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      product.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.bodyMedium?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Text(
                    l10n.soldCount(product.quantity),
                    style: theme.textTheme.labelMedium?.copyWith(
                      color: colors.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              ClipRRect(
                borderRadius: BorderRadius.circular(2),
                child: LinearProgressIndicator(
                  value: fraction.clamp(0, 1),
                  minHeight: 4,
                  backgroundColor: colors.surfaceContainerHighest,
                  color: colors.primary,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
