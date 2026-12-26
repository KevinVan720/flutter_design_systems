/// How a thing comes and goes behind Studio's glass: it lights up and goes dark,
/// and a counter's digits roll on a drum.
library;

import 'dart:math' as math;

import 'package:flutter/widgets.dart';

/// [child] going dark in the first half of a change and coming on in the
/// second, so that one of two pieces is lit at a time.
class StudioRelit extends StatelessWidget {
  /// [child], lit as far as [presence].
  const StudioRelit({
    super.key,
    required this.presence,
    this.covered,
    required this.child,
  });

  /// How far it is there, 0 to 1.
  final Animation<double> presence;

  /// How far a newer piece has come over it, 0 to 1.
  final ValueGetter<double>? covered;

  /// What comes or goes.
  final Widget child;

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: presence,
    builder: (context, child) {
      final there = math.min(presence.value, 1 - (covered?.call() ?? 0.0));
      return Opacity(opacity: (there * 2 - 1).clamp(0, 1), child: child);
    },
    child: child,
  );
}

/// [child] on a drum in a window: it rolls in from under one edge and away over
/// the other, darker where it turns away.
class StudioDrum extends StatelessWidget {
  /// [child], there as far as [presence].
  const StudioDrum({
    super.key,
    required this.presence,
    required this.isAhead,
    required this.covered,
    required this.isUp,
    required this.child,
  });

  /// How far it is there, 0 to 1.
  final Animation<double> presence;

  /// Whether it is the one that comes.
  final bool isAhead;

  /// How far a newer piece has come over it, 0 to 1.
  final ValueGetter<double> covered;

  /// Whether the drum rolls up.
  final bool isUp;

  /// What comes or goes.
  final Widget child;

  @override
  Widget build(BuildContext context) => ClipRect(
    child: AnimatedBuilder(
      animation: presence,
      builder: (context, child) {
        final there = presence.value.clamp(0.0, 1.0);
        final way = isAhead ? 1 - there : -math.max(1 - there, covered());
        return Opacity(
          opacity: math.cos(way * math.pi / 2).clamp(0, 1),
          child: FractionalTranslation(
            translation: Offset(0, isUp ? way : -way),
            child: child,
          ),
        );
      },
      child: child,
    ),
  );
}
