import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/theme/app_icons.dart';
import '../../core/utils/animation_utils.dart';
import '../../data/models/cart_item.dart';
import '../../providers/cart_provider.dart';
import '../../providers/settings_provider.dart';

/// Wraps a [CartItemTile] in a grow/shrink + fade transition driven by the
/// [AnimatedList] animation, so items animate in on insert and out on remove.
class CartAnimatedTile extends StatelessWidget {
  final CartItem item;
  final Animation<double> animation;

  const CartAnimatedTile({
    super.key,
    required this.item,
    required this.animation,
  });

  @override
  Widget build(BuildContext context) {
    return SizeTransition(
      axisAlignment: -1,
      sizeFactor: animation,
      child: FadeTransition(
        opacity: animation,
        child: CartItemTile(item: item),
      ),
    );
  }
}

class CartItemTile extends StatelessWidget {
  final CartItem item;

  const CartItemTile({super.key, required this.item});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cartProvider = context.read<CartProvider>();
    final formatCurrency = context.read<SettingsProvider>().formatCurrency;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
      child: Row(
        children: [
          Icon(
            item.isManualPrice ? AppIcons.manualPrice : AppIcons.products,
            size: 20,
            color: item.isManualPrice
                ? theme.colorScheme.secondary
                : theme.colorScheme.primary,
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  item.productName,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    fontWeight: FontWeight.w500,
                  ),
                ),
                Text(
                  formatCurrency(item.unitPrice),
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: theme.colorScheme.secondary,
                  ),
                ),
              ],
            ),
          ),
          Text(
            formatCurrency(item.unitPrice * item.quantity),
            style: theme.textTheme.bodyMedium?.copyWith(
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(width: 8),
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              SizedBox(
                width: 32,
                height: 32,
                child: IconButton.filled(
                  padding: EdgeInsets.zero,
                  iconSize: 16,
                  icon: const Icon(AppIcons.minus),
                  onPressed: () {
                    if (item.quantity > 1) {
                      cartProvider.updateItemQuantity(item.id, item.quantity - 1);
                    } else {
                      cartProvider.removeItem(item.id);
                    }
                  },
                ),
              ),
              SizedBox(
                width: 36,
                child: AnimatedSwitcher(
                  duration:
                      context.reduceMotion ? Duration.zero : AppDurations.fast,
                  transitionBuilder: (child, anim) =>
                      ScaleTransition(scale: anim, child: child),
                  child: Text(
                    '${item.quantity}',
                    key: ValueKey(item.quantity),
                    style: theme.textTheme.titleSmall,
                    textAlign: TextAlign.center,
                  ),
                ),
              ),
              SizedBox(
                width: 32,
                height: 32,
                child: IconButton.filled(
                  padding: EdgeInsets.zero,
                  iconSize: 16,
                  icon: const Icon(AppIcons.add),
                  onPressed: () => cartProvider.updateItemQuantity(
                    item.id,
                    item.quantity + 1,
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
