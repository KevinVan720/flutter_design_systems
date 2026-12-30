// The places an app's shell offers and the act beside them: what the shell draws, and what every page under it reads.
import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

/// A page of the app's navigation.
class RetroDesktopNavItem {
  /// A page called [label].
  const RetroDesktopNavItem({
    required this.label,
    required this.short,
    required this.icon,
    this.onPressed,
    this.key,
    this.badgeLabel,
  });

  /// Its label.
  final String label;

  /// A shorter label for the bar at the bottom of a phone.
  final String short;

  /// A number or a state that a screen reader adds to the label.
  final String? badgeLabel;

  /// Its icon.
  final Widget icon;

  /// {@macro retro_desktop.onPressed}
  final VoidCallback? onPressed;

  /// What finds its button in a test.
  final Key? key;
}

/// The main action of an app: a button in the middle of a phone's bar, and an icon in the menu bar of a wide window.
class RetroDesktopAppAction with Diagnosticable {
  /// An action called [label].
  const RetroDesktopAppAction({
    required this.icon,
    required this.label,
    required this.onPressed,
    this.accent = false,
    this.key,
  });

  /// Its icon.
  final Widget icon;

  /// Its name, for a tooltip and a screen reader.
  final String label;

  /// Called when pressed.
  final VoidCallback onPressed;

  /// Whether the icon has the accent colour.
  final bool accent;

  /// What finds its button in a test.
  final Key? key;

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DiagnosticsProperty<Widget>('icon', icon))
      ..add(StringProperty('label', label))
      ..add(FlagProperty('accent', value: accent, ifTrue: 'accent'));
  }
}

/// A small fact at the end of the menu bar, such as whether the app is synced. A phone shows only the icon.
///
/// ```dart
/// RetroDesktopUtility('Synced 09:18', icon: Icon(RetroDesktopGlyphs.cloudCheck), highlighted: true)
/// ```
class RetroDesktopUtility {
  /// A fact that says [text].
  const RetroDesktopUtility(this.text, {this.icon, this.highlighted = false});

  /// Its text.
  final String text;

  /// Its icon.
  final Widget? icon;

  /// Whether the icon has the accent colour.
  final bool highlighted;
}
