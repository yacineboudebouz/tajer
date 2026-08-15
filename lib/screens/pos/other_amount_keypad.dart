import 'package:flutter/material.dart';

import '../../core/theme/app_icons.dart';

class OtherAmountKeypad extends StatelessWidget {
  final ValueChanged<String> onDigit;
  final VoidCallback onBackspace;

  const OtherAmountKeypad({
    super.key,
    required this.onDigit,
    required this.onBackspace,
  });

  static const _keys = ['1', '2', '3', '4', '5', '6', '7', '8', '9', '00', '0'];

  @override
  Widget build(BuildContext context) {
    return GridView.count(
      crossAxisCount: 3,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      mainAxisSpacing: 8,
      crossAxisSpacing: 8,
      childAspectRatio: 2.15,
      children: [
        for (final keyValue in _keys)
          _NumberKey(label: keyValue, onPressed: () => onDigit(keyValue)),
        _BackspaceKey(onPressed: onBackspace),
      ],
    );
  }
}

class _NumberKey extends StatelessWidget {
  final String label;
  final VoidCallback onPressed;

  const _NumberKey({required this.label, required this.onPressed});

  @override
  Widget build(BuildContext context) {
    return FilledButton.tonal(
      onPressed: onPressed,
      style: FilledButton.styleFrom(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
      child: Text(
        label,
        style: Theme.of(
          context,
        ).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w600),
      ),
    );
  }
}

class _BackspaceKey extends StatelessWidget {
  final VoidCallback onPressed;

  const _BackspaceKey({required this.onPressed});

  @override
  Widget build(BuildContext context) {
    return OutlinedButton(
      onPressed: onPressed,
      style: OutlinedButton.styleFrom(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
      child: const Icon(AppIcons.backspace),
    );
  }
}
