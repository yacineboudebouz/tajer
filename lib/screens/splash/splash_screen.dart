import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';
import '../../core/utils/animation_utils.dart';
import '../../l10n/app_localizations.dart';

/// Splash shown while settings load (and before the PIN gate decides).
///
/// Deliberately plain: logo, name, tagline, and a quiet progress line. The
/// earlier version drifted a gradient, tracked the tagline out, and bounced
/// three dots — the stock "generated app" splash.
class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with TickerProviderStateMixin {
  late final AnimationController _intro;

  late final Animation<double> _logoScale;
  late final Animation<double> _logoFade;
  late final Animation<double> _taglineFade;

  @override
  void initState() {
    super.initState();
    _intro = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1600),
    );
    _logoScale = Tween<double>(begin: 0.7, end: 1).animate(
      CurvedAnimation(
        parent: _intro,
        curve: const Interval(0.0, 0.5, curve: Curves.easeOutBack),
      ),
    );
    _logoFade = Tween<double>(begin: 0, end: 1).animate(
      CurvedAnimation(
        parent: _intro,
        curve: const Interval(0.0, 0.4, curve: Curves.easeOut),
      ),
    );
    _taglineFade = Tween<double>(begin: 0, end: 1).animate(
      CurvedAnimation(
        parent: _intro,
        curve: const Interval(0.7, 0.95, curve: Curves.easeOut),
      ),
    );

    if (!platformReduceMotion) {
      _intro.forward();
    } else {
      _intro.value = 1;
    }
  }

  @override
  void dispose() {
    _intro.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context)!;

    return Scaffold(
      body: AnimatedBuilder(
        animation: _intro,
        builder: (context, _) {
          return _SplashBackground(
            child: SafeArea(
              child: Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    _LogoMark(
                      scale: _logoScale.value,
                      opacity: _logoFade.value,
                    ),
                    const SizedBox(height: 20),
                    FadeTransition(
                      opacity: _taglineFade,
                      child: Text(
                        l10n.splashTagline,
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: AppColors.warmMuted,
                        ),
                      ),
                    ),
                    const SizedBox(height: 48),
                    const _LoadingLine(),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

/// Fixed brand wash matching the logo artwork's own cream background, so
/// the lockup blends seamlessly in light and dark mode alike. No drifting:
/// a background that moves while nothing is loading is decoration
/// pretending to be progress.
class _SplashBackground extends StatelessWidget {
  final Widget child;

  const _SplashBackground({required this.child});

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: AlignmentDirectional.topCenter,
          end: AlignmentDirectional.bottomCenter,
          colors: [Color(0xFFFAF7F1), Color(0xFFF1EEE5)],
        ),
      ),
      child: child,
    );
  }
}

/// Logo artwork with a simple scale/fade reveal.
class _LogoMark extends StatelessWidget {
  final double scale;
  final double opacity;

  const _LogoMark({required this.scale, required this.opacity});

  @override
  Widget build(BuildContext context) {
    return Opacity(
      opacity: opacity,
      child: Transform.scale(
        scale: scale,
        child: Image.asset(
          'assets/logo/tajer_lockup.png',
          width: 210,
          fit: BoxFit.contain,
        ),
      ),
    );
  }
}

/// A slim, honest indeterminate line. It says "working", nothing more.
class _LoadingLine extends StatelessWidget {
  const _LoadingLine();

  @override
  Widget build(BuildContext context) {
    return const SizedBox(
      width: 96,
      child: ClipRRect(
        borderRadius: BorderRadius.all(Radius.circular(2)),
        child: LinearProgressIndicator(
          minHeight: 2,
          backgroundColor: AppColors.paperBorder,
          color: AppColors.ink,
        ),
      ),
    );
  }
}
