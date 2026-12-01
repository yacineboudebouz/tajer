import 'package:flutter/material.dart';

import 'animation_utils.dart';

/// Page transitions that say what just happened.
///
/// Navigation depth is horizontal: going deeper moves the new page in from the
/// end of the reading direction while the page you came from drifts back and
/// dims. Things that are not depth — a workspace, a checkout step, a scanner,
/// a printed receipt — come up from the bottom, because that is where they come
/// from in the world.
///
/// Every route collapses to a plain fade when the platform asks for reduced
/// motion.

/// Builds the motion for a route.
typedef _TransitionBuilder =
    Widget Function(
      BuildContext context,
      Animation<double> animation,
      Animation<double> secondaryAnimation,
      Widget child,
    );

/// Drill-down: the new screen enters from the end side with a slight parallax,
/// while the screen you came from drifts the other way and dims.
///
/// Use for anything that has a back arrow: a product form, a sale detail, a
/// settings sub-page.
PageRoute<T> detailRoute<T extends Object?>(
  WidgetBuilder builder, {
  RouteSettings? settings,
  bool fullscreenDialog = false,
}) {
  return _AnimatedPageRoute<T>(
    pageBuilder: builder,
    settings: settings,
    fullscreenDialog: fullscreenDialog,
    transitionDuration: const Duration(milliseconds: 340),
    reverseTransitionDuration: const Duration(milliseconds: 280),
    transitions: (context, animation, secondaryAnimation, child) {
      final isRtl = Directionality.of(context) == TextDirection.rtl;
      final forward = isRtl ? -1.0 : 1.0;

      final enter = Tween<Offset>(
        begin: Offset(0.16 * forward, 0),
        end: Offset.zero,
      ).chain(CurveTween(curve: AppCurves.easeOut));

      // Runs when another page is pushed on top of this one: it steps back.
      final leave = Tween<Offset>(
        begin: Offset.zero,
        end: Offset(-0.06 * forward, 0),
      ).chain(CurveTween(curve: AppCurves.easeOut));

      final fade = CurvedAnimation(
        parent: animation,
        curve: const Interval(0.15, 1, curve: Curves.easeOut),
      );

      return SlideTransition(
        position: leave.animate(secondaryAnimation),
        child: SlideTransition(
          position: enter.animate(animation),
          child: FadeTransition(opacity: fade, child: child),
        ),
      );
    },
  );
}

/// A temporary workspace laid over the shop — currently the till.
///
/// It rises as its own layer: rounded off, slightly scaled, over a dimmed
/// backdrop, so the shop visibly recedes behind it.
PageRoute<T> workspaceRoute<T extends Object?>(
  WidgetBuilder builder, {
  RouteSettings? settings,
}) {
  return _AnimatedPageRoute<T>(
    pageBuilder: builder,
    settings: settings,
    transitionDuration: const Duration(milliseconds: 420),
    reverseTransitionDuration: const Duration(milliseconds: 300),
    transitions: (context, animation, secondaryAnimation, child) {
      final curve = CurvedAnimation(
        parent: animation,
        curve: AppCurves.decelerate,
      );

      return Stack(
        children: [
          Positioned.fill(
            child: IgnorePointer(
              child: FadeTransition(
                opacity: Tween<double>(begin: 0, end: 0.32).animate(curve),
                child: const ColoredBox(color: Colors.black),
              ),
            ),
          ),
          SlideTransition(
            position: Tween<Offset>(
              begin: const Offset(0, 0.12),
              end: Offset.zero,
            ).animate(curve),
            child: ScaleTransition(
              scale: Tween<double>(begin: 0.94, end: 1).animate(curve),
              alignment: Alignment.bottomCenter,
              child: child,
            ),
          ),
        ],
      );
    },
  );
}

/// A step within the current task — the payment tray.
///
/// Shorter travel and a firmer curve than the workspace, and no backdrop of its
/// own: you never left the flow, you are one step further in it.
PageRoute<T> sheetRoute<T extends Object?>(
  WidgetBuilder builder, {
  RouteSettings? settings,
}) {
  return _AnimatedPageRoute<T>(
    pageBuilder: builder,
    settings: settings,
    transitionDuration: const Duration(milliseconds: 300),
    reverseTransitionDuration: const Duration(milliseconds: 240),
    transitions: (context, animation, secondaryAnimation, child) {
      final curve = CurvedAnimation(
        parent: animation,
        curve: Curves.easeOutQuart,
      );

      return SlideTransition(
        position: Tween<Offset>(
          begin: const Offset(0, 0.08),
          end: Offset.zero,
        ).animate(curve),
        child: FadeTransition(
          opacity: CurvedAnimation(
            parent: animation,
            curve: const Interval(0, 0.5, curve: Curves.easeOut),
          ),
          child: child,
        ),
      );
    },
  );
}

/// The receipt feeds out of the printer: it starts under the bottom edge, rises
/// quickly, then settles the last millimetre.
///
/// This is the end of a sale, so it gets a motion nothing else in the app uses.
PageRoute<T> receiptRoute<T extends Object?>(
  WidgetBuilder builder, {
  RouteSettings? settings,
}) {
  return _AnimatedPageRoute<T>(
    pageBuilder: builder,
    settings: settings,
    transitionDuration: const Duration(milliseconds: 520),
    reverseTransitionDuration: const Duration(milliseconds: 260),
    transitions: (context, animation, secondaryAnimation, child) {
      final curve = CurvedAnimation(
        parent: animation,
        curve: Curves.easeOutQuart,
      );

      // Settles by relaxing a hair of scale rather than overshooting the
      // position, which would lift the page and flash the screen behind it.
      final settle = Tween<double>(
        begin: 1.012,
        end: 1,
      ).chain(CurveTween(curve: Curves.easeOut));

      return ClipRect(
        child: SlideTransition(
          position: Tween<Offset>(
            begin: const Offset(0, 0.22),
            end: Offset.zero,
          ).animate(curve),
          child: ScaleTransition(
            scale: settle.animate(animation),
            child: FadeTransition(
              opacity: CurvedAnimation(
                parent: animation,
                curve: const Interval(0, 0.2, curve: Curves.easeOut),
              ),
              child: child,
            ),
          ),
        ),
      );
    },
  );
}

/// The camera comes up over a darkening backdrop, the way a viewfinder is
/// pulled into place.
PageRoute<T> scannerRoute<T extends Object?>(
  WidgetBuilder builder, {
  RouteSettings? settings,
}) {
  return _AnimatedPageRoute<T>(
    pageBuilder: builder,
    settings: settings,
    transitionDuration: const Duration(milliseconds: 320),
    reverseTransitionDuration: const Duration(milliseconds: 240),
    transitions: (context, animation, secondaryAnimation, child) {
      final curve = CurvedAnimation(
        parent: animation,
        curve: AppCurves.decelerate,
      );

      return Stack(
        children: [
          Positioned.fill(
            child: IgnorePointer(
              child: FadeTransition(
                opacity: Tween<double>(begin: 0, end: 0.55).animate(curve),
                child: const ColoredBox(color: Colors.black),
              ),
            ),
          ),
          SlideTransition(
            position: Tween<Offset>(
              begin: const Offset(0, 0.2),
              end: Offset.zero,
            ).animate(curve),
            child: child,
          ),
        ],
      );
    },
  );
}

/// Shared plumbing: a [PageRouteBuilder] that swaps every transition above for
/// a plain fade when the platform requests reduced motion.
class _AnimatedPageRoute<T> extends PageRouteBuilder<T> {
  _AnimatedPageRoute({
    required WidgetBuilder pageBuilder,
    required super.transitionDuration,
    required super.reverseTransitionDuration,
    required _TransitionBuilder transitions,
    super.settings,
    super.fullscreenDialog,
  }) : super(
         pageBuilder: (context, animation, secondaryAnimation) =>
             pageBuilder(context),
         transitionsBuilder: (context, animation, secondaryAnimation, child) {
           if (context.reduceMotion) {
             return FadeTransition(opacity: animation, child: child);
           }
           return transitions(
             context,
             animation,
             secondaryAnimation,
             child,
           );
         },
       );
}
