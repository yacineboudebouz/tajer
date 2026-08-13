import 'package:flutter/material.dart';

/// Centralized animation durations for a consistent feel across the app.
class AppDurations {
  const AppDurations._();

  /// Very short feedback (press, toggle).
  static const fast = Duration(milliseconds: 150);

  /// Standard UI transitions (cards, chips).
  static const medium = Duration(milliseconds: 250);

  /// Page transitions and slower reveals.
  static const slow = Duration(milliseconds: 400);

  /// Number counter rolls.
  static const counter = Duration(milliseconds: 650);
}

/// Centralized curves. [easeOut] is the default for most UI motion.
class AppCurves {
  const AppCurves._();

  static const easeOut = Curves.easeOutCubic;
  static const easeInOut = Curves.easeInOutCubic;
  static const decelerate = Curves.fastOutSlowIn;

  /// Slight overshoot — use for pops/scale micro-interactions only.
  static const pop = Curves.easeOutBack;
}

extension AnimationContext on BuildContext {
  /// True when the platform requests reduced motion (disable animations).
  /// All animated widgets should collapse to instant changes when this is set.
  ///
  /// Use this only in [Widget.build] / callbacks where [BuildContext] is valid.
  /// For [State.initState], use [platformReduceMotion] instead.
  bool get reduceMotion => MediaQuery.of(this).disableAnimations;
}

/// Platform reduce-motion flag that does not depend on [BuildContext], so it
/// is safe to read from [State.initState].
bool get platformReduceMotion =>
    WidgetsBinding.instance.platformDispatcher.accessibilityFeatures.disableAnimations;
