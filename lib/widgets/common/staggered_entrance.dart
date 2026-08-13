import 'package:flutter/material.dart';
import '../../core/utils/animation_utils.dart';

/// A one-shot entrance animation (fade + slight slide up) intended for list
/// items. The delay grows with [index] to create a staggered cascade, capped
/// so long lists don't make late items wait.
///
/// Animates only on mount, so scrolling recycled items fade in once.
/// Collapses to no motion when reduced motion is requested.
class StaggeredEntrance extends StatefulWidget {
  final int index;
  final Widget child;

  const StaggeredEntrance({super.key, required this.index, required this.child});

  @override
  State<StaggeredEntrance> createState() => _StaggeredEntranceState();
}

class _StaggeredEntranceState extends State<StaggeredEntrance>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _fade;
  late final Animation<Offset> _slide;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: AppDurations.medium,
    );
    _fade = CurvedAnimation(parent: _controller, curve: AppCurves.easeOut);
    _slide = Tween<Offset>(
      begin: const Offset(0, 0.12),
      end: Offset.zero,
    ).animate(CurvedAnimation(parent: _controller, curve: AppCurves.easeOut));

    if (platformReduceMotion) {
      _controller.value = 1;
    } else {
      final delay = Duration(
        milliseconds: (widget.index.clamp(0, 6)) * 45,
      );
      Future.delayed(delay, () {
        if (mounted) _controller.forward();
      });
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return FadeTransition(
      opacity: _fade,
      child: SlideTransition(
        position: _slide,
        child: widget.child,
      ),
    );
  }
}
