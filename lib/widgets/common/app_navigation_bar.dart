import 'package:flutter/material.dart';

/// The app's bottom navigation.
///
/// Owns three decisions that were previously spread between the theme and the
/// dashboard screen:
///
/// * **No tap ripple.** Each destination is a single rectangular ink well, so
///   any splash it draws is a slab of grey across the whole cell. The
///   selection state changes on the same tap — ink colour and label weight —
///   and that is the feedback.
/// * **No shadow.** A permanent elevation under a bar that never moves reads as
///   dirt against the list above it; a hairline does the separation instead.
/// * **Monochrome.** No tinted indicator; the active destination is simply the
///   darkest ink in the bar (colours come from `NavigationBarThemeData`).
class AppNavigationBar extends StatelessWidget {
  final int selectedIndex;
  final ValueChanged<int> onDestinationSelected;
  final List<NavigationDestination> destinations;

  const AppNavigationBar({
    super.key,
    required this.selectedIndex,
    required this.onDestinationSelected,
    required this.destinations,
  });

  /// The press feedback this bar uses: none. Exposed so tests can assert it.
  static const InteractiveInkFeatureFactory splashFactory =
      NoSplash.splashFactory;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Theme(
      data: theme.copyWith(
        splashFactory: splashFactory,
        splashColor: Colors.transparent,
        highlightColor: Colors.transparent,
      ),
      child: DecoratedBox(
        decoration: BoxDecoration(
          border: Border(
            top: BorderSide(color: theme.colorScheme.outlineVariant),
          ),
        ),
        child: NavigationBar(
          selectedIndex: selectedIndex,
          onDestinationSelected: onDestinationSelected,
          destinations: destinations,
        ),
      ),
    );
  }
}
