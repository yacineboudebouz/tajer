import 'package:flutter/material.dart';

import '../../core/theme/app_icons.dart';
import '../../core/utils/page_transitions.dart';
import '../../l10n/app_localizations.dart';
import '../../screens/pos/pos_screen.dart';

/// Opens the point of sale from any tab. The till used to be reachable only
/// from the home tab's floating button, which left a cashier stuck whenever
/// they were looking at products or reports.
class PosActionButton extends StatelessWidget {
  const PosActionButton({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return IconButton(
      icon: const Icon(AppIcons.pos),
      tooltip: l10n.pos,
      onPressed: () =>
          Navigator.push(context, workspaceRoute((_) => const PosScreen())),
    );
  }
}
