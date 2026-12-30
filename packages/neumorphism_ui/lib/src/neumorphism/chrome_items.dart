// What the chrome shows of the app: its name and its places. The host's scope carries them to every page and the
// chrome draws them; they stand in a file of their own so a copied chrome.dart and the host share one type.
import 'package:flutter/widgets.dart';

/// The app's name and logo in its navigation.
class NeumorphicBrand {
  /// The app's [name].
  const NeumorphicBrand({this.name, this.mark});

  /// The logo; null shows a small round mark.
  final Widget? mark;

  /// The app's name; null shows only the [mark].
  final Widget? name;
}

/// A destination in the navigation of a [NeumorphicAppShell].
///
/// ```dart
/// NeumorphicDestination(label: Text('Books'), icon: Icon(NeumorphicGlyphs.house))
/// ```
@immutable
class NeumorphicDestination {
  /// A destination with [icon] and [label].
  const NeumorphicDestination({
    required this.label,
    required this.icon,
    this.selectedIcon,
    this.enabled = true,
  });

  /// Its name.
  final Widget label;

  /// The icon.
  final Widget icon;

  /// The icon while its page shows; null uses [icon].
  final Widget? selectedIcon;

  /// Whether it can be used.
  final bool enabled;
}

/// A destination in a navigation bar or a sidebar.
class NeumorphicNavItem {
  /// A destination with [label] and [icon].
  const NeumorphicNavItem({
    required this.label,
    required this.icon,
    this.short,
    this.count,
    this.badge,
    this.badgeLabel,
    this.onPressed,
    this.key,
  });

  /// The label. If it is too long for the bar, use [short] too.
  final Widget label;

  /// A shorter label for the bar at the bottom.
  final Widget? short;

  /// The icon.
  final Widget icon;

  /// A number at the end of its row in the sidebar; null shows none.
  final Widget? count;

  /// What waits for the user, such as a number, on the accent colour. It shows in the sidebar and on the icon in the
  /// bar.
  final Widget? badge;

  /// What a screen reader reads for the [badge], such as "3 new".
  final String? badgeLabel;

  /// Called when pressed; null disables it.
  final VoidCallback? onPressed;

  /// A key for the button itself, to find it in a test.
  final Key? key;
}
