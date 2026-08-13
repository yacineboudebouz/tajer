import 'package:flutter/material.dart';
import '../../core/utils/animation_utils.dart';

/// Wraps a child in a tactile "press to shrink" interaction.
///
/// On tap-down the child scales down to [scaleDown]; on release it springs
/// back. Disabled (no scale) when reduced motion is requested. The tap is
/// still routed to [onTap].
class PressableScale extends StatefulWidget {
  final Widget child;
  final VoidCallback? onTap;
  final double scaleDown;

  const PressableScale({
    super.key,
    required this.child,
    this.onTap,
    this.scaleDown = 0.95,
  });

  @override
  State<PressableScale> createState() => _PressableScaleState();
}

class _PressableScaleState extends State<PressableScale>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: AppDurations.fast,
      value: 1,
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _onTapDown(TapDownDetails _) {
    if (context.reduceMotion) return;
    _controller.animateTo(widget.scaleDown, curve: AppCurves.easeOut);
  }

  void _onTapUp(TapUpDetails _) {
    _controller.animateTo(1, curve: AppCurves.pop);
  }

  void _onTapCancel() {
    _controller.animateTo(1, curve: AppCurves.easeOut);
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: widget.onTap,
      onTapDown: _onTapDown,
      onTapUp: _onTapUp,
      onTapCancel: _onTapCancel,
      child: ScaleTransition(
        scale: _controller,
        child: widget.child,
      ),
    );
  }
}
