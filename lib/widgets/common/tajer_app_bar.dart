import 'package:flutter/material.dart';

import '../../core/theme/app_icons.dart';

/// The app's app bar: the same [AppBar], but with a back button of one fixed
/// size and colour that points the way the reader expects.
///
/// The implied button changes weight with the icon theme on each screen and
/// had no tooltip of its own. This one is always 22px, always labelled, and
/// mirrors in RTL through the icon's own `matchTextDirection`.
class TajerAppBar extends StatelessWidget implements PreferredSizeWidget {
  final Widget? title;
  final List<Widget>? actions;
  final PreferredSizeWidget? bottom;
  final Widget? leading;
  final bool automaticallyImplyLeading;
  final double? titleSpacing;

  const TajerAppBar({
    super.key,
    this.title,
    this.actions,
    this.bottom,
    this.leading,
    this.automaticallyImplyLeading = true,
    this.titleSpacing,
  });

  @override
  Widget build(BuildContext context) {
    final navigator = Navigator.of(context);
    final canPop = navigator.canPop();
    final showBack = automaticallyImplyLeading && canPop;

    return AppBar(
      title: title,
      actions: actions,
      bottom: bottom,
      titleSpacing: titleSpacing,
      // TajerAppBar alone decides the leading widget. Without this the inner
      // AppBar would imply its own back button whenever leading is null.
      automaticallyImplyLeading: false,
      leading: leading ?? (showBack ? const AppBackButton() : null),
    );
  }

  @override
  Size get preferredSize =>
      Size.fromHeight(kToolbarHeight + (bottom?.preferredSize.height ?? 0));
}

/// A back control that matches the rest of the icons and flips in RTL.
class AppBackButton extends StatelessWidget {
  final VoidCallback? onPressed;

  const AppBackButton({super.key, this.onPressed});

  @override
  Widget build(BuildContext context) {
    return IconButton(
      tooltip: MaterialLocalizations.of(context).backButtonTooltip,
      onPressed: onPressed ?? () => Navigator.maybePop(context),
      icon: const Icon(AppIcons.back, size: 22),
    );
  }
}
