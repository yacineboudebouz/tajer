import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_icons.dart';
import '../../core/utils/animation_utils.dart';
import '../../data/models/cart_item.dart';
import '../../l10n/app_localizations.dart';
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
      alignment: Alignment.topCenter,
      sizeFactor: animation,
      child: FadeTransition(
        opacity: animation,
        child: CartItemTile(item: item),
      ),
    );
  }
}

bool _isAr(BuildContext context) =>
    Localizations.localeOf(context).languageCode == 'ar';

String _bodyFont(BuildContext context) => _isAr(context) ? 'Cairo' : 'Inter';

TextStyle _rowStyle(
  BuildContext context, {
  required double size,
  required FontWeight weight,
  required Color color,
}) => TextStyle(
  fontFamily: _bodyFont(context),
  fontSize: size,
  fontWeight: weight,
  color: color,
  fontFeatures: const [FontFeature.tabularFigures()],
);

class CartItemTile extends StatelessWidget {
  final CartItem item;

  const CartItemTile({super.key, required this.item});

  @override
  Widget build(BuildContext context) {
    final dark = Theme.of(context).brightness == Brightness.dark;
    final ink = dark ? AppColors.inkDark : AppColors.ink;
    final muted = dark ? AppColors.warmMutedDark : AppColors.warmMuted;
    final l10n = AppLocalizations.of(context)!;
    final cartProvider = context.read<CartProvider>();
    final formatCurrency = context.read<SettingsProvider>().formatCurrency;

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 13),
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
                  style: _rowStyle(
                    context,
                    size: 16,
                    weight: FontWeight.w600,
                    color: ink,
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
                    color: muted,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          Text(
            formatCurrency(item.subtotal),
            style: _rowStyle(
              context,
              size: 16,
              weight: FontWeight.w600,
              color: ink,
            ),
          ),
          const SizedBox(width: 12),
          _QuantityStepper(
            quantity: item.quantity,
            onDecrease: () {
              if (item.quantity > 1) {
                cartProvider.updateItemQuantity(item.id, item.quantity - 1);
              } else {
                cartProvider.removeItem(item.id);
              }
            },
            onIncrease: () =>
                cartProvider.updateItemQuantity(item.id, item.quantity + 1),
          ),
        ],
      ),
    );
  }
}

class _QuantityStepper extends StatelessWidget {
  final int quantity;
  final VoidCallback onDecrease;
  final VoidCallback onIncrease;

  const _QuantityStepper({
    required this.quantity,
    required this.onDecrease,
    required this.onIncrease,
  });

  @override
  Widget build(BuildContext context) {
    final dark = Theme.of(context).brightness == Brightness.dark;
    final track = dark ? AppColors.stepperTrackDark : AppColors.stepperTrack;
    final buttonBg = dark ? AppColors.paperCardDark : Colors.white;
    final buttonBorder = dark
        ? AppColors.paperBorderDark
        : AppColors.paperBorder;
    final ink = dark ? AppColors.inkDark : AppColors.ink;
    final l10n = AppLocalizations.of(context)!;

    return Container(
      padding: const EdgeInsets.all(3),
      decoration: BoxDecoration(
        color: track,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          _StepperButton(
            ink: ink,
            background: buttonBg,
            border: buttonBorder,
            icon: AppIcons.minus,
            tooltip: quantity > 1 ? l10n.decreaseQuantity : l10n.removeItem,
            onPressed: onDecrease,
          ),
          SizedBox(
            width: 28,
            child: AnimatedSwitcher(
              duration: context.reduceMotion
                  ? Duration.zero
                  : AppDurations.fast,
              transitionBuilder: (child, animation) =>
                  ScaleTransition(scale: animation, child: child),
              child: Text(
                '$quantity',
                key: ValueKey(quantity),
                style: _rowStyle(
                  context,
                  size: 15,
                  weight: FontWeight.w600,
                  color: ink,
                ),
                textAlign: TextAlign.center,
              ),
            ),
          ),
          _StepperButton(
            ink: ink,
            background: buttonBg,
            border: buttonBorder,
            icon: AppIcons.add,
            tooltip: l10n.increaseQuantity,
            onPressed: onIncrease,
          ),
        ],
      ),
    );
  }
}

class _StepperButton extends StatelessWidget {
  final Color ink;
  final Color background;
  final Color border;
  final IconData icon;
  final String tooltip;
  final VoidCallback onPressed;

  const _StepperButton({
    required this.ink,
    required this.background,
    required this.border,
    required this.icon,
    required this.tooltip,
    required this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    return IconButton(
      onPressed: onPressed,
      tooltip: tooltip,
      icon: Icon(icon),
      iconSize: 16,
      color: ink,
      padding: EdgeInsets.zero,
      style: IconButton.styleFrom(
        backgroundColor: background,
        foregroundColor: ink,
        side: BorderSide(color: border),
        shape: const CircleBorder(),
        fixedSize: const Size(34, 34),
      ),
    );
  }
}
