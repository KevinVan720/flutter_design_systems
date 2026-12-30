// What the chrome's scope carries: the app's name and its places. They live apart from the chrome that draws them, so a
// copied-out top bar or tab bar still reads the places the package's own scope holds.
import 'package:flutter/widgets.dart';

/// The name of an app, for the bars around its pages.
class ComicBrand {
  /// An app with [name].
  const ComicBrand({required this.name});

  /// The name.
  final String name;
}

/// A destination of an app, for the navigation.
class ComicNavItem {
  /// A destination with [icon] and [label].
  const ComicNavItem({
    this.labelWidget,
    required this.label,
    required this.short,
    required this.icon,
    this.selectedIcon,
    this.onPressed,
    this.key,
    this.badge,
    this.badgeLabel,
  });

  /// The label as a widget, shown in place of [label]. A screen reader still
  /// reads [label].
  final Widget? labelWidget;

  /// The label in the rail, in the drawer and at the top of a desktop.
  ///
  /// {@template comic.label}
  /// The label, also the name for a screen reader.
  /// {@endtemplate}
  final String label;

  /// A shorter label for the bar at the bottom of a phone.
  final String short;

  /// The icon.
  final Widget icon;

  /// The icon while it is selected; [icon] when null.
  final Widget? selectedIcon;

  /// {@macro comic.onPressed}
  final VoidCallback? onPressed;

  /// The key of its button.
  final Key? key;

  /// A number on the icon, or an empty text for a dot; null for none.
  final String? badge;

  /// The number for a screen reader, such as "3 new".
  final String? badgeLabel;
}
