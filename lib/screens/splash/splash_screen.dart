import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';
import '../../core/utils/animation_utils.dart';
import '../../l10n/app_localizations.dart';

/// Professional branded splash shown while settings load (and before the PIN
/// gate / dashboard decide).
///
/// Motion timeline (all reduce-motion aware):
///  1. Soft brand gradient slowly drifts in the background.
///  2. Logo springs in with a scale + fade reveal.
///  3. A ring pulses outward from the logo on a loop.
///  4. Title slides up, then the tagline fades in.
///  5. Refined staggered loader dots sit near the bottom.
class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with TickerProviderStateMixin {
  late final AnimationController _intro;
  late final AnimationController _pulse;

  late final Animation<double> _logoScale;
  late final Animation<double> _logoFade;
  late final Animation<Offset> _titleSlide;
  late final Animation<double> _titleFade;
  late final Animation<double> _taglineFade;

  @override
  void initState() {
    super.initState();
    _intro = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1600),
    );
    _pulse = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2400),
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
    _titleSlide = Tween<Offset>(begin: const Offset(0, 0.3), end: Offset.zero)
        .animate(
      CurvedAnimation(
        parent: _intro,
        curve: const Interval(0.45, 0.7, curve: Curves.easeOutCubic),
      ),
    );
    _titleFade = Tween<double>(begin: 0, end: 1).animate(
      CurvedAnimation(
        parent: _intro,
        curve: const Interval(0.45, 0.65, curve: Curves.easeOut),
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
      _pulse.repeat();
    } else {
      _intro.value = 1;
      _pulse.value = 0.5;
    }
  }

  @override
  void dispose() {
    _intro.dispose();
    _pulse.dispose();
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
          return _AnimatedBackground(
            sweep: _pulse.value,
            child: SafeArea(
              child: Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    _LogoMark(
                      scale: _logoScale.value,
                      opacity: _logoFade.value,
                      pulse: _pulse.value,
                      ringColor: theme.colorScheme.primary,
                    ),
                    const SizedBox(height: 28),
                    SlideTransition(
                      position: _titleSlide,
                      child: FadeTransition(
                        opacity: _titleFade,
                        child: Text(
                          l10n.appTitle,
                          style: theme.textTheme.headlineMedium?.copyWith(
                            fontWeight: FontWeight.bold,
                            letterSpacing: 0.5,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 6),
                    FadeTransition(
                      opacity: _taglineFade,
                      child: Text(
                        l10n.splashTagline,
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: theme.colorScheme.onSurfaceVariant,
                          letterSpacing: 2,
                        ),
                      ),
                    ),
                    const SizedBox(height: 56),
                    const _DotLoader(),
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

/// Animated brand gradient backdrop.
class _AnimatedBackground extends StatelessWidget {
  final double sweep;
  final Widget child;

  const _AnimatedBackground({required this.sweep, required this.child});

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final angle = sweep * 2 * math.pi;
    final begin = Alignment(-0.9 + 0.4 * math.sin(angle), -1.0);
    final end = Alignment(0.9 + 0.4 * math.cos(angle), 1.0);

    return DecoratedBox(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: begin,
          end: end,
          colors: [
            scheme.surface,
            scheme.primaryContainer.withValues(alpha: 0.45),
            scheme.surface,
          ],
        ),
      ),
      child: child,
    );
  }
}

/// Logo mark with a scale/fade reveal and a repeating pulse ring behind it.
class _LogoMark extends StatelessWidget {
  final double scale;
  final double opacity;
  final double pulse;
  final Color ringColor;

  const _LogoMark({
    required this.scale,
    required this.opacity,
    required this.pulse,
    required this.ringColor,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    const size = 132.0;

    return Opacity(
      opacity: opacity,
      child: Transform.scale(
        scale: scale,
        child: SizedBox(
          width: size,
          height: size,
          child: Stack(
            alignment: Alignment.center,
            children: [
              CustomPaint(
                size: const Size.square(size),
                painter: _PulseRingPainter(color: ringColor, progress: pulse),
              ),
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: theme.colorScheme.surface.withValues(alpha: 0.85),
                  shape: BoxShape.circle,
                  boxShadow: [
                    BoxShadow(
                      color: AppColors.lightPrimary.withValues(alpha: 0.25),
                      blurRadius: 24,
                      offset: const Offset(0, 8),
                    ),
                  ],
                ),
                child: Image.asset(
                  'sellscan.png',
                  width: 88,
                  height: 88,
                  fit: BoxFit.contain,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Paints an expanding, fading ring based on [progress] (0..1).
class _PulseRingPainter extends CustomPainter {
  final Color color;
  final double progress;

  const _PulseRingPainter({required this.color, required this.progress});

  @override
  void paint(Canvas canvas, Size size) {
    final center = size.center(Offset.zero);
    final maxRadius = size.width * 0.48;
    final minRadius = size.width * 0.22;
    final radius =
        minRadius + (maxRadius - minRadius) * Curves.easeOut.transform(progress);
    final alpha = ((1 - progress) * 90).clamp(0, 255).toInt();

    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2
      ..color = color.withValues(alpha: alpha / 255.0);
    canvas.drawCircle(center, radius, paint);
  }

  @override
  bool shouldRepaint(covariant _PulseRingPainter old) =>
      old.progress != progress || old.color != color;
}

/// Three dots that bounce in sequence. Static when reduced motion is enabled.
class _DotLoader extends StatefulWidget {
  const _DotLoader();

  @override
  State<_DotLoader> createState() => _DotLoaderState();
}

class _DotLoaderState extends State<_DotLoader>
    with TickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1100),
    );
    if (!platformReduceMotion) _controller.repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final color = Theme.of(context).colorScheme.primary;

    if (platformReduceMotion) {
      return Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          for (var i = 0; i < 3; i++) ...[
            _dot(color, 1),
            if (i < 2) const SizedBox(width: 8),
          ],
        ],
      );
    }

    return AnimatedBuilder(
      animation: _controller,
      builder: (context, _) {
        return Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            for (var i = 0; i < 3; i++) ...[
              _dot(color, _bounce(i)),
              if (i < 2) const SizedBox(width: 8),
            ],
          ],
        );
      },
    );
  }

  double _bounce(int index) {
    final t = (_controller.value * 3 - index) % 1.0;
    final v = (1 - (2 * t - 1).abs());
    return 0.4 + 0.6 * v;
  }

  Widget _dot(Color color, double scale) {
    return Transform.scale(
      scale: scale,
      child: Container(
        width: 8,
        height: 8,
        decoration: BoxDecoration(color: color, shape: BoxShape.circle),
      ),
    );
  }
}
