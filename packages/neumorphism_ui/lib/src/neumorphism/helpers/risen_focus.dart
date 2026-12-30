// Keyboard focus is said once, by the part that has it.
import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

/// Tells the widgets inside a button, a row or a card that it shows the keyboard focus by itself, so that their
/// recessed surfaces don't change as well.
class NeumorphicRisenFocus extends InheritedWidget {
  /// Tells [child] whether the widget round it shows the keyboard focus.
  const NeumorphicRisenFocus({
    super.key,
    required this.risen,
    required super.child,
  });

  /// Whether the widget shows the keyboard focus.
  final bool risen;

  /// Whether the nearest widget round [context] shows the keyboard focus; false without one.
  static bool of(BuildContext context) =>
      context
          .dependOnInheritedWidgetOfExactType<NeumorphicRisenFocus>()
          ?.risen ??
      false;

  @override
  bool updateShouldNotify(NeumorphicRisenFocus oldWidget) =>
      oldWidget.risen != risen;

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(DiagnosticsProperty<bool>('risen', risen));
  }
}
