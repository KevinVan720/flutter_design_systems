import 'package:flutter/widgets.dart';

/// Makes the buttons below it as wide as they can be.
class CivicButtonStretch extends InheritedWidget {
  /// Sets whether the buttons in [child] fill the width.
  const CivicButtonStretch({
    super.key,
    required this.stretch,
    required super.child,
  });

  /// Whether the buttons fill the width.
  final bool stretch;

  /// The setting above [context]; null when there is none.
  static bool? maybeOf(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<CivicButtonStretch>()?.stretch;

  @override
  bool updateShouldNotify(CivicButtonStretch oldWidget) =>
      oldWidget.stretch != stretch;
}
