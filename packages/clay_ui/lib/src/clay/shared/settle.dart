/// Clay giving way: a piece sinks into the page as it goes and swells back up
/// as it comes.
library;

import 'package:flutter/widgets.dart';

/// [child] swelling up into its place as [presence] runs from 0 to 1, from
/// [from] of its size. It is there to see only in the second half, so of two
/// pieces changing places one has sunk before the other rises. On a spring
/// that passes 1 it swells a little over its size and settles.
class ClaySettle extends StatelessWidget {
  /// [child], sunk while it isn't there.
  const ClaySettle({
    super.key,
    required this.presence,
    required this.child,
    this.from = 0.8,
    this.alignment = Alignment.center,
  });

  /// How far it is there.
  final Animation<double> presence;

  /// Its size where it is sunk.
  final double from;

  /// The point it swells from.
  final AlignmentGeometry alignment;

  /// What swells.
  final Widget child;

  static const Curve _showing = Interval(0.5, 0.8);

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: presence,
    child: child,
    builder: (context, child) {
      final there = presence.value;
      // The half it shows in is the half it swells in.
      final risen = (2 * there - 1).clamp(0.0, 1.2);
      return Opacity(
        opacity: _showing.transform(there.clamp(0.0, 1.0)),
        child: Transform.translate(
          offset: Offset(0, 3 * (1 - risen)),
          child: Transform.scale(
            scale: from + (1 - from) * risen,
            alignment: alignment,
            child: child,
          ),
        ),
      );
    },
  );
}
