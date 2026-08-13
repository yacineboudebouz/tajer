import 'package:flutter/material.dart';
import 'animation_utils.dart';

/// A page route that fades in while gently sliding up from a small offset.
///
/// Collapses to a plain fade when the platform requests reduced motion.
PageRoute<T> fadeSlideRoute<T extends Object?>(
  WidgetBuilder builder, {
  RouteSettings? settings,
  bool fullscreenDialog = false,
}) {
  return PageRouteBuilder<T>(
    settings: settings,
    fullscreenDialog: fullscreenDialog,
    transitionDuration: AppDurations.slow,
    reverseTransitionDuration: AppDurations.medium,
    pageBuilder: (context, animation, secondaryAnimation) => builder(context),
    transitionsBuilder: (context, animation, secondaryAnimation, child) {
      final curved = CurvedAnimation(
        parent: animation,
        curve: AppCurves.easeOut,
        reverseCurve: AppCurves.easeInOut,
      );

      if (context.reduceMotion) {
        return FadeTransition(opacity: curved, child: child);
      }

      final slide = Tween<Offset>(
        begin: const Offset(0, 0.08),
        end: Offset.zero,
      ).animate(curved);

      return FadeTransition(
        opacity: curved,
        child: SlideTransition(position: slide, child: child),
      );
    },
  );
}
