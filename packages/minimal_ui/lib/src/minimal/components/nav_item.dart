// A place in Minimal's navigation, in a file of its own so a copy of the bar
// keeps the package's place.
import 'package:flutter/widgets.dart';

import '../ground.dart';
import 'nav_bar.dart';

/// A page of the app in its navigation, such as a [MinimalNavigationBar]: an icon
/// and a label.
@immutable
class MinimalNavItem {
  /// A page with [icon] and [label].
  const MinimalNavItem(this.icon, [this.label, this.key])
    : semanticLabel = null,
      background = MinimalBackground.surface,
      assert(
        label != null,
        'A tab needs words: pass its label, or use '
        'MinimalNavItem.iconOnly(icon, semanticLabel: ...).',
      );

  /// A page that shows only its icon; a screen reader reads [semanticLabel].
  const MinimalNavItem.iconOnly(
    this.icon, {
    required String this.semanticLabel,
    this.key,
    this.background = MinimalBackground.surface,
  }) : label = null;

  /// A page on a dark background, such as one with videos. While it is open,
  /// the navigation is dark too. The page itself needs `MinimalPage(background:
  /// MinimalBackground.media)`.
  ///
  /// ```dart
  /// MinimalNavItem.media(Icon(LucideIcons.play), 'Watch')
  /// ```
  const MinimalNavItem.media(this.icon, String this.label, [this.key])
    : semanticLabel = null,
      background = MinimalBackground.media;

  /// The icon.
  final Widget icon;

  /// The label; null only with [MinimalNavItem.iconOnly].
  final String? label;

  /// The key of its button.
  final Key? key;

  /// The name for a screen reader when there is no label.
  final String? semanticLabel;

  /// The background of its page, which the navigation has too while it is open.
  final MinimalBackground background;
}
