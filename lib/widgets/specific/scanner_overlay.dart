import 'package:flutter/material.dart';
import '../../core/utils/animation_utils.dart';

/// A framed scan target with an animated horizontal scan line sweeping top to
/// bottom. The sweep is disabled (line rests in the center) when reduced
/// motion is requested.
class ScannerOverlay extends StatefulWidget {
  final double size;
  final double? height;
  final Color color;

  const ScannerOverlay({
    super.key,
    this.size = 220,
    this.height,
    required this.color,
  });

  double get effectiveHeight => height ?? size;

  @override
  State<ScannerOverlay> createState() => _ScannerOverlayState();
}

class _ScannerOverlayState extends State<ScannerOverlay>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1600),
    );
    if (!platformReduceMotion) {
      _controller.repeat(reverse: true);
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final frameHeight = widget.effectiveHeight;
    final lineY = frameHeight * 0.5;

    return SizedBox(
      width: widget.size,
      height: frameHeight,
      child: Stack(
        children: [
          // Frame corners
          ..._buildCorners(),
          // Scan line
          if (context.reduceMotion)
            Positioned(
              left: 12,
              right: 12,
              top: lineY,
              child: _ScanLine(color: widget.color),
            )
          else
            AnimatedBuilder(
              animation: _controller,
              builder: (context, _) {
                final y = 12 + (frameHeight - 24) * _controller.value;
                return Positioned(
                  left: 12,
                  right: 12,
                  top: y,
                  child: _ScanLine(color: widget.color),
                );
              },
            ),
        ],
      ),
    );
  }

  List<Widget> _buildCorners() {
    const len = 28.0;
    const thick = 3.0;
    final c = widget.color;
    final r = Radius.circular(6);

    return [
      Positioned(
        top: 0,
        left: 0,
        child: _Corner(
          len: len,
          thick: thick,
          color: c,
          corner: _CornerKind.topLeft,
          radius: r,
        ),
      ),
      Positioned(
        top: 0,
        right: 0,
        child: _Corner(
          len: len,
          thick: thick,
          color: c,
          corner: _CornerKind.topRight,
          radius: r,
        ),
      ),
      Positioned(
        bottom: 0,
        left: 0,
        child: _Corner(
          len: len,
          thick: thick,
          color: c,
          corner: _CornerKind.bottomLeft,
          radius: r,
        ),
      ),
      Positioned(
        bottom: 0,
        right: 0,
        child: _Corner(
          len: len,
          thick: thick,
          color: c,
          corner: _CornerKind.bottomRight,
          radius: r,
        ),
      ),
    ];
  }
}

class _ScanLine extends StatelessWidget {
  final Color color;
  const _ScanLine({required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 2,
      decoration: BoxDecoration(
        color: color,
        boxShadow: [
          BoxShadow(color: color.withValues(alpha: 0.6), blurRadius: 8),
        ],
      ),
    );
  }
}

enum _CornerKind { topLeft, topRight, bottomLeft, bottomRight }

class _Corner extends StatelessWidget {
  final double len;
  final double thick;
  final Color color;
  final _CornerKind corner;
  final Radius radius;

  const _Corner({
    required this.len,
    required this.thick,
    required this.color,
    required this.corner,
    required this.radius,
  });

  @override
  Widget build(BuildContext context) {
    final (vertical, horizontal, vAlign, hAlign) = switch (corner) {
      _CornerKind.topLeft => (true, true, null, null),
      _CornerKind.topRight => (true, false, null, null),
      _CornerKind.bottomLeft => (false, true, null, null),
      _CornerKind.bottomRight => (false, false, null, null),
    };

    final v = Container(
      width: thick,
      height: len,
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.vertical(
          top: vertical ? radius : Radius.zero,
          bottom: vertical ? Radius.zero : radius,
        ),
      ),
    );
    final h = Container(
      width: len,
      height: thick,
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.horizontal(
          left: horizontal ? radius : Radius.zero,
          right: horizontal ? Radius.zero : radius,
        ),
      ),
    );

    return SizedBox(
      width: len,
      height: len,
      child: Stack(
        children: [
          if (corner == _CornerKind.topLeft || corner == _CornerKind.topRight)
            Positioned(top: 0, left: 0, child: h)
          else
            Positioned(bottom: 0, left: 0, child: h),
          if (corner == _CornerKind.topLeft || corner == _CornerKind.bottomLeft)
            Positioned(left: 0, top: 0, child: v)
          else
            Positioned(right: 0, top: 0, child: v),
        ],
      ),
    );
  }
}
