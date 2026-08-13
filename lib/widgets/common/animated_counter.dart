import 'package:flutter/material.dart';
import '../../core/utils/animation_utils.dart';

/// Smoothly rolls a numeric value toward [value] whenever it changes,
/// formatting the intermediate value with [formatter].
///
/// Collapses to an instant update when reduced motion is requested.
class AnimatedCounter extends StatelessWidget {
  final double value;
  final String Function(double value) formatter;
  final TextStyle? style;
  final Duration? duration;

  const AnimatedCounter({
    super.key,
    required this.value,
    required this.formatter,
    this.style,
    this.duration,
  });

  @override
  Widget build(BuildContext context) {
    final dur = context.reduceMotion
        ? Duration.zero
        : (duration ?? AppDurations.counter);

    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: value),
      duration: dur,
      curve: AppCurves.decelerate,
      builder: (context, current, _) {
        return RepaintBoundary(
          child: Text(formatter(current), style: style),
        );
      },
    );
  }
}
