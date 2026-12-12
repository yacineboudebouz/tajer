import 'package:flutter/material.dart';
import '../../core/theme/app_colors.dart';
import '../../core/utils/animation_utils.dart';

/// A single shimmering rounded box. Used to compose loading placeholders.
class ShimmerBox extends StatelessWidget {
  final double width;
  final double height;
  final double radius;

  const ShimmerBox({
    super.key,
    this.width = double.infinity,
    required this.height,
    this.radius = 8,
  });

  @override
  Widget build(BuildContext context) {
    final dark = Theme.of(context).brightness == Brightness.dark;
    final base = dark ? AppColors.shimmerBaseDark : AppColors.shimmerBase;
    final highlight = dark
        ? AppColors.shimmerHighlightDark
        : AppColors.shimmerHighlight;

    return _ShimmerSweep(
      baseColor: base,
      highlightColor: highlight,
      child: Container(
        width: width,
        height: height,
        decoration: BoxDecoration(
          color: base,
          borderRadius: BorderRadius.circular(radius),
        ),
      ),
    );
  }
}

/// Animates a sweeping highlight across its child via a [ShaderMask].
/// Collapses to a static box when reduced motion is requested.
class _ShimmerSweep extends StatefulWidget {
  final Widget child;
  final Color baseColor;
  final Color highlightColor;

  const _ShimmerSweep({
    required this.child,
    required this.baseColor,
    required this.highlightColor,
  });

  @override
  State<_ShimmerSweep> createState() => _ShimmerSweepState();
}

class _ShimmerSweepState extends State<_ShimmerSweep>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1200),
    );
    if (!platformReduceMotion) {
      _controller.repeat();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (context.reduceMotion) {
      return widget.child;
    }

    final gradient = LinearGradient(
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
      colors: [widget.baseColor, widget.highlightColor, widget.baseColor],
      stops: const [0.0, 0.5, 1.0],
    );

    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) {
        return ShaderMask(
          blendMode: BlendMode.srcATop,
          shaderCallback: (bounds) {
            final dx = bounds.width * 1.5;
            final offset = dx * _controller.value - dx * 0.5;
            return gradient.createShader(
              Rect.fromLTWH(offset, 0, dx, bounds.height),
            );
          },
          child: child,
        );
      },
      child: widget.child,
    );
  }
}

/// A list of shimmering row placeholders matching the redesigned flat
/// product/sale rows: name + subline bars, price bar, trailing circle.
class ShimmerCardList extends StatelessWidget {
  final int itemCount;

  const ShimmerCardList({super.key, this.itemCount = 6});

  @override
  Widget build(BuildContext context) {
    final border = Theme.of(context).brightness == Brightness.dark
        ? AppColors.paperBorderDark
        : AppColors.paperBorder;

    return ListView.builder(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      physics: const NeverScrollableScrollPhysics(),
      itemCount: itemCount,
      itemBuilder: (context, index) {
        return Column(
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 13),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: const [
                        ShimmerBox(height: 14, width: 150),
                        SizedBox(height: 9),
                        ShimmerBox(height: 11, width: 100),
                      ],
                    ),
                  ),
                  const SizedBox(width: 12),
                  const ShimmerBox(height: 15, width: 52),
                  const SizedBox(width: 14),
                  const ShimmerBox(height: 34, width: 34, radius: 17),
                ],
              ),
            ),
            if (index < itemCount - 1)
              Divider(height: 1, thickness: 1, color: border),
          ],
        );
      },
    );
  }
}
