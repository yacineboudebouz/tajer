import 'package:flutter/material.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_icons.dart';
import '../../core/utils/animation_utils.dart';

/// A favorite toggle that pops (scale up then settle) whenever the
/// [isFavorite] state flips, with a crossfading icon. Disabled pop when
/// reduced motion is requested.
class FavoriteButton extends StatefulWidget {
  final bool isFavorite;
  final VoidCallback onTap;

  const FavoriteButton({
    super.key,
    required this.isFavorite,
    required this.onTap,
  });

  @override
  State<FavoriteButton> createState() => _FavoriteButtonState();
}

class _FavoriteButtonState extends State<FavoriteButton>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _scale;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: AppDurations.fast,
      value: 1,
    );
    _scale = Tween<double>(
      begin: 1,
      end: 1.35,
    ).animate(CurvedAnimation(parent: _controller, curve: AppCurves.pop));
  }

  @override
  void didUpdateWidget(covariant FavoriteButton oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.isFavorite != widget.isFavorite && !context.reduceMotion) {
      _controller.forward(from: 0);
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final color = widget.isFavorite
        ? AppColors.favorite
        : theme.colorScheme.onSurfaceVariant;

    return ScaleTransition(
      scale: _scale,
      child: IconButton(
        icon: AnimatedSwitcher(
          duration: AppDurations.fast,
          transitionBuilder: (child, animation) =>
              ScaleTransition(scale: animation, child: child),
          child: Icon(
            AppIcons.favorite,
            color: color,
            key: ValueKey(widget.isFavorite),
          ),
        ),
        onPressed: widget.onTap,
      ),
    );
  }
}
