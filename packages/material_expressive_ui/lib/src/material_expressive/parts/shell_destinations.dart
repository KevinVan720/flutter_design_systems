import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

/// Gives the pages of an app shell to its navigation bar or rail.
class ExpressiveShellDestinations extends InheritedWidget {
  /// Gives [child] the [destinations].
  const ExpressiveShellDestinations({
    required this.destinations,
    required this.group,
    required super.child,
    super.key,
  });

  /// The buttons of the pages, in their order.
  final List<Widget> destinations;

  /// Tells a screen reader that the buttons belong together.
  final Widget Function(Widget destinations) group;

  /// The nearest one above [context]; null outside of an app shell.
  static ExpressiveShellDestinations? maybeOf(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<ExpressiveShellDestinations>();

  @override
  bool updateShouldNotify(ExpressiveShellDestinations oldWidget) =>
      !identical(destinations, oldWidget.destinations);

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(
      ObjectFlagProperty<Widget Function(Widget destinations)>.has(
        'group',
        group,
      ),
    );
  }
}

/// Draws the button of the page at [index] in [states].
typedef ExpressiveDestinationPainter = Widget Function(
  BuildContext context,
  int index,
  Set<WidgetState> states,
);

/// Tells the buttons of the pages how to draw themselves.
class ExpressiveDestinationStyle extends InheritedWidget {
  /// Draws the buttons in [child] with [paint].
  const ExpressiveDestinationStyle({
    required this.paint,
    required super.child,
    super.key,
  });

  /// Draws a button.
  final ExpressiveDestinationPainter paint;

  @override
  bool updateShouldNotify(ExpressiveDestinationStyle oldWidget) =>
      paint != oldWidget.paint;

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(
      ObjectFlagProperty<ExpressiveDestinationPainter>.has('paint', paint),
    );
  }
}

/// The button of a page in an app shell.
class ExpressiveShellDestination extends StatelessWidget {
  /// The button of the page at [index] in [states].
  const ExpressiveShellDestination({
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
      .dependOnInheritedWidgetOfExactType<ExpressiveDestinationStyle>()!
      .paint(context, index, states);

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(IntProperty('index', index))
      ..add(IterableProperty<WidgetState>('states', states));
  }
}
