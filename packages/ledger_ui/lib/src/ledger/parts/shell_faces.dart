import 'package:flutter/widgets.dart';

/// The pages of a [LedgerAppShell], as buttons for the bar that shows them.
class LedgerShellDestinations extends InheritedWidget {
  /// Gives the bar in [child] the [destinations].
  const LedgerShellDestinations({
    required this.destinations,
    required super.child,
    super.key,
  });

  /// The buttons; the bar draws what is on them.
  final List<Widget> destinations;

  /// The buttons at [context]; null outside a [LedgerAppShell].
  static List<Widget>? maybeOf(BuildContext context) => context
      .dependOnInheritedWidgetOfExactType<LedgerShellDestinations>()
      ?.destinations;

  @override
  bool updateShouldNotify(LedgerShellDestinations oldWidget) =>
      !identical(destinations, oldWidget.destinations);
}

/// Draws the button of the page at [index] in [states].
typedef LedgerDestinationPainter = Widget Function(
  BuildContext context,
  int index,
  Set<WidgetState> states,
);

/// Tells the buttons of a bar how the bar draws them.
class LedgerDestinationFaces extends InheritedWidget {
  /// Draws the buttons in [child] with [paint].
  const LedgerDestinationFaces({
    required this.paint,
    required super.child,
    super.key,
  });

  /// What draws a button.
  final LedgerDestinationPainter paint;

  @override
  bool updateShouldNotify(LedgerDestinationFaces oldWidget) =>
      paint != oldWidget.paint;
}

/// What is on a button of a [LedgerShellDestinations]: the bar around it draws
/// it.
class LedgerShellDestination extends StatelessWidget {
  /// The button of the page at [index] in [states].
  const LedgerShellDestination({
    required this.index,
    required this.states,
    super.key,
  });

  /// The index of the page.
  final int index;

  /// The states of the button.
  final Set<WidgetState> states;

  @override
  Widget build(BuildContext context) => context
      .dependOnInheritedWidgetOfExactType<LedgerDestinationFaces>()!
      .paint(context, index, states);
}
