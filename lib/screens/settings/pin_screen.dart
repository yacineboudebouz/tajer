import 'package:flutter/material.dart';

import '../../core/theme/app_icons.dart';
import '../../core/utils/animation_utils.dart';
import '../../l10n/app_localizations.dart';

/// A numeric keypad PIN entry screen used to gate the app on launch.
///
/// Verify mode: compares the entered 4 digits to [expectedPin] and calls
/// [onSuccess] on a match. A shake + error message is shown on mismatch.
class PinScreen extends StatefulWidget {
  final String expectedPin;
  final VoidCallback onSuccess;
  final String? title;

  const PinScreen({
    super.key,
    required this.expectedPin,
    required this.onSuccess,
    this.title,
  });

  @override
  State<PinScreen> createState() => _PinScreenState();
}

class _PinScreenState extends State<PinScreen>
    with SingleTickerProviderStateMixin {
  static const _length = 4;
  final StringBuffer _digits = StringBuffer();
  late final AnimationController _shake;
  bool _hasError = false;

  @override
  void initState() {
    super.initState();
    _shake = AnimationController(
      vsync: this,
      duration: AppDurations.medium,
    );
  }

  @override
  void dispose() {
    _shake.dispose();
    super.dispose();
  }

  void _addDigit(String d) {
    if (_digits.length >= _length) return;
    setState(() {
      _digits.write(d);
      _hasError = false;
    });
    if (_digits.length == _length) _verify();
  }

  void _deleteDigit() {
    if (_digits.isEmpty) return;
    setState(() {
      _digits.clear();
      _hasError = false;
    });
  }

  void _verify() {
    if (_digits.toString() == widget.expectedPin) {
      widget.onSuccess();
      return;
    }
    setState(() => _hasError = true);
    if (!context.reduceMotion) _shake.forward(from: 0);
    Future.delayed(const Duration(milliseconds: 600), () {
      if (mounted) setState(() => _digits.clear());
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);

    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 24),
          child: Column(
            children: [
              const Spacer(),
              Icon(AppIcons.lock, size: 48, color: theme.colorScheme.primary),
              const SizedBox(height: 12),
              Text(
                widget.title ?? l10n.enterPin,
                style: theme.textTheme.titleMedium,
              ),
              const SizedBox(height: 24),
              _Dots(length: _length, count: _digits.length, hasError: _hasError, shake: _shake),
              const Spacer(),
              _Keypad(onDigit: _addDigit, onDelete: _deleteDigit),
            ],
          ),
        ),
      ),
    );
  }
}

class _Dots extends StatelessWidget {
  final int length;
  final int count;
  final bool hasError;
  final Animation<double> shake;

  const _Dots({
    required this.length,
    required this.count,
    required this.hasError,
    required this.shake,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final color =
        hasError ? theme.colorScheme.error : theme.colorScheme.primary;

    Widget row = Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: List.generate(length, (i) {
        final filled = i < count;
        return Padding(
          padding: const EdgeInsets.symmetric(horizontal: 10),
          child: AnimatedContainer(
            duration: AppDurations.fast,
            curve: AppCurves.pop,
            width: 18,
            height: 18,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: filled ? color : Colors.transparent,
              border: Border.all(color: color, width: 2),
            ),
          ),
        );
      }),
    );

    if (context.reduceMotion) return row;

    return AnimatedBuilder(
      animation: shake,
      builder: (context, child) {
        final dx = 8 * (shake.value * 2 - 1) * (1 - shake.value);
        return Transform.translate(offset: Offset(dx, 0), child: child);
      },
      child: row,
    );
  }
}

class _Keypad extends StatelessWidget {
  final ValueChanged<String> onDigit;
  final VoidCallback onDelete;

  const _Keypad({required this.onDigit, required this.onDelete});

  @override
  Widget build(BuildContext context) {
    final keys = [
      '1', '2', '3',
      '4', '5', '6',
      '7', '8', '9',
      '', '0', 'back',
    ];

    return Column(
      children: [
        for (var r = 0; r < 4; r++)
          Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                for (var c = 0; c < 3; c++) _key(context, keys[r * 3 + c]),
              ],
            ),
          ),
      ],
    );
  }

  Widget _key(BuildContext context, String k) {
    final theme = Theme.of(context);
    if (k.isEmpty) return const SizedBox(width: 64, height: 64);

    final isBack = k == 'back';
    return SizedBox(
      width: 64,
      height: 64,
      child: Material(
        color: theme.colorScheme.surfaceContainerHighest,
        shape: const CircleBorder(),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: () => isBack ? onDelete() : onDigit(k),
          child: Center(
            child: isBack
                ? Icon(AppIcons.backspace, color: theme.colorScheme.onSurface)
                : Text(k,
                    style: theme.textTheme.headlineSmall?.copyWith(
                        fontWeight: FontWeight.w500)),
          ),
        ),
      ),
    );
  }
}
