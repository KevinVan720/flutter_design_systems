import 'package:flutter/widgets.dart';

/// Marks what is in a card that can be pressed.
class ExpressiveCardTaps extends InheritedWidget {
  /// Marks [child] as the content of a card that can be pressed.
  const ExpressiveCardTaps({required super.child, super.key});

  /// Whether [context] is in a card that can be pressed.
  static bool of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<ExpressiveCardTaps>() != null;

  @override
  bool updateShouldNotify(ExpressiveCardTaps oldWidget) => false;
}
