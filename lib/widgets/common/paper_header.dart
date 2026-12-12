import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_icons.dart';
import '../../l10n/app_localizations.dart';
import 'pressable_scale.dart';

/// The warm editorial palette of the redesigned screens: cream paper, warm
/// ink, hairline borders. Resolved per brightness so dark mode keeps the
/// same character.
class PaperPalette {
  final Color bg;
  final Color card;
  final Color border;
  final Color ink;
  final Color muted;

  const PaperPalette({
    required this.bg,
    required this.card,
    required this.border,
    required this.ink,
    required this.muted,
  });

  factory PaperPalette.of(BuildContext context) =>
      Theme.of(context).brightness == Brightness.dark ? _dark : _light;

  static const _light = PaperPalette(
    bg: AppColors.paper,
    card: AppColors.paperCard,
    border: AppColors.paperBorder,
    ink: AppColors.ink,
    muted: AppColors.warmMuted,
  );

  static const _dark = PaperPalette(
    bg: AppColors.paperDark,
    card: AppColors.paperCardDark,
    border: AppColors.paperBorderDark,
    ink: AppColors.inkDark,
    muted: AppColors.warmMutedDark,
  );
}

bool paperIsAr(BuildContext context) =>
    Localizations.localeOf(context).languageCode == 'ar';

String paperDisplayFont(BuildContext context) =>
    paperIsAr(context) ? 'Cairo' : 'PlayfairDisplay';

String paperBodyFont(BuildContext context) =>
    paperIsAr(context) ? 'Cairo' : 'Inter';

String paperSmallCaps(BuildContext context, String text) =>
    paperIsAr(context) ? text : text.toUpperCase();

/// Letter-spacing for small-caps labels. Zero in Arabic: spacing breaks the
/// joined script apart.
double paperCapsSpacing(BuildContext context) => paperIsAr(context) ? 0 : 1.4;

TextStyle paperDisplayStyle(
  BuildContext context, {
  required double size,
  required FontWeight weight,
  required Color color,
}) => TextStyle(
  fontFamily: paperDisplayFont(context),
  fontSize: size,
  fontWeight: weight,
  color: color,
  height: 1.05,
);

TextStyle paperBodyStyle(
  BuildContext context, {
  required double size,
  required FontWeight weight,
  required Color color,
  double? letterSpacing,
}) => TextStyle(
  fontFamily: paperBodyFont(context),
  fontSize: size,
  fontWeight: weight,
  color: color,
  letterSpacing: letterSpacing,
);

/// The shared screen header of the redesigned app: serif shop wordmark, the
/// "shift open" pill, and the register (POS) button at the end.
class PaperHeader extends StatelessWidget {
  final VoidCallback onOpenPos;

  const PaperHeader({super.key, required this.onOpenPos});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final paper = PaperPalette.of(context);

    return Row(
      children: [
        Text(
          l10n.appTitle,
          style: paperDisplayStyle(
            context,
            size: 27,
            weight: FontWeight.w600,
            color: paper.ink,
          ),
        ),
        const SizedBox(width: 10),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
          decoration: BoxDecoration(
            color: paper.card,
            border: Border.all(color: paper.border),
            borderRadius: BorderRadius.circular(999),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 7,
                height: 7,
                decoration: BoxDecoration(
                  color: paper.ink,
                  shape: BoxShape.circle,
                ),
              ),
              const SizedBox(width: 6),
              Text(
                l10n.shiftOpen,
                style: paperBodyStyle(
                  context,
                  size: 12,
                  weight: FontWeight.w500,
                  color: paper.ink.withValues(alpha: 0.72),
                ),
              ),
            ],
          ),
        ),
        const Spacer(),
        PressableScale(
          onTap: onOpenPos,
          child: Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: paper.card,
              border: Border.all(color: paper.border),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(AppIcons.pos, size: 19, color: paper.ink),
          ),
        ),
      ],
    );
  }
}
