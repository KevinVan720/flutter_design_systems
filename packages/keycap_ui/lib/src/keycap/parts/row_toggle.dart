import 'package:flutter/widgets.dart';

/// Tells the row in it that it is a switch, so that a screen reader reads
/// whether it is on or off, and doesn't read a button.
class KeycapRowToggle extends InheritedWidget {
  /// Marks the row in it as a switch with [value].
  const KeycapRowToggle({super.key, required this.value, required super.child});

  /// Whether the switch is on.
  final bool value;

  /// Whether the switch of the row round [context] is on; null if the row isn't
  /// a switch.
  static bool? of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<KeycapRowToggle>()?.value;

  @override
  bool updateShouldNotify(KeycapRowToggle oldWidget) =>
      oldWidget.value != value;
}
