/// How a [TermScaffold] shows its pages in its bars.
library;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

/// Gives a bar the pages that a [TermScaffold] has built.
class TermShellDestinations extends InheritedWidget {
  /// Gives [child] the [destinations].
  const TermShellDestinations({
    super.key,
    required this.destinations,
    required super.child,
  });

  /// The pages, in their order.
  final List<Widget> destinations;

  /// The pages at [context]; null outside a [TermScaffold].
  static List<Widget>? maybeOf(BuildContext context) => context
      .dependOnInheritedWidgetOfExactType<TermShellDestinations>()
      ?.destinations;

  @override
  bool updateShouldNotify(TermShellDestinations oldWidget) =>
      !listEquals(destinations, oldWidget.destinations);
}

/// Tells a page's entry in a bar how it is drawn.
class TermShellDestinationBuilder extends InheritedWidget {
  /// Gives [child] the [builder].
  const TermShellDestinationBuilder({
    super.key,
    required this.builder,
    required super.child,
  });

  /// Builds the entry for its states.
  final Widget Function(BuildContext context, Set<WidgetState> states) builder;

  /// The entry at [context] for [states].
  static Widget build(BuildContext context, Set<WidgetState> states) {
    final scope = context
        .dependOnInheritedWidgetOfExactType<TermShellDestinationBuilder>();
    assert(scope != null, 'a shell destination outside its part');
    return scope?.builder(context, states) ?? const SizedBox.shrink();
  }

  @override
  bool updateShouldNotify(TermShellDestinationBuilder oldWidget) =>
      builder != oldWidget.builder;
}

/// Gives an entry the states of the control it is in, so that it doesn't handle
/// presses itself.
class TermPressableStates extends InheritedWidget {
  /// Gives [child] the [states].
  const TermPressableStates({
    super.key,
    required this.states,
    required super.child,
  });

  /// The states.
  final Set<WidgetState> states;

  /// The states at [context]; null for an entry that handles presses itself.
  static Set<WidgetState>? maybeOf(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<TermPressableStates>()?.states;

  @override
  bool updateShouldNotify(TermPressableStates oldWidget) =>
      !setEquals(states, oldWidget.states);
}
