import 'package:flutter/material.dart';

import '../../core/theme/app_icons.dart';
import '../../widgets/common/paper_header.dart';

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
          _Key(label: keyValue, onPressed: () => onDigit(keyValue)),
        _Key(
          onPressed: onBackspace,
          child: const Icon(AppIcons.backspace, size: 20),
        ),
      ],
    );
  }
}

class _Key extends StatelessWidget {
  final String? label;
  final Widget? child;
  final VoidCallback onPressed;

  const _Key({this.label, this.child, required this.onPressed});

  @override
  Widget build(BuildContext context) {
    final paper = PaperPalette.of(context);

    return Material(
      color: paper.bg,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
        side: BorderSide(color: paper.border),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onPressed,
        child: Center(
          child:
              child ??
              Text(
                label!,
                style: paperBodyStyle(
                  context,
                  size: 20,
                  weight: FontWeight.w600,
                  color: paper.ink,
                ).copyWith(fontFeatures: const [FontFeature.tabularFigures()]),
              ),
        ),
      ),
    );
  }
}
