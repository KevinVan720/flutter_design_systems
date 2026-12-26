/// How a thing comes and goes in Gloss: it rises out of the porcelain and sinks
/// into it, and a counter's digits slide on under a lens.
library;

import 'dart:math' as math;

import 'package:flutter/widgets.dart';

/// [child] sinking away in the first half of a change and rising in the second,
/// so that one of two pieces is up at a time.
class GlossRising extends StatelessWidget {
  /// [child], up as far as [presence].
  const GlossRising({
    super.key,
    required this.presence,
    this.covered,
    this.from = .88,
    required this.child,
  });

  /// How far it is there, 0 to 1.
  final Animation<double> presence;

  /// How far a newer piece has come over it, 0 to 1.
  final ValueGetter<double>? covered;

  /// Its size at its deepest.
  final double from;

  /// What comes or goes.
  final Widget child;

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: presence,
    builder: (context, child) {
      final there = math.min(presence.value, 1 - (covered?.call() ?? 0.0));
      final up = math.max(0.0, there * 2 - 1);
      return Opacity(
        opacity: math.min(1, up),
        child: Transform.scale(scale: from + (1 - from) * up, child: child),
      );
    },
    child: child,
  );
}

/// [child] sliding in from under one edge of its place and away over the other,
/// and a little past it before it settles.
class GlossSliding extends StatelessWidget {
  /// [child], there as far as [presence].
  const GlossSliding({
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

  /// Whether the digits slide up.
  final bool isUp;

  /// What comes or goes.
  final Widget child;

  @override
  Widget build(BuildContext context) => ClipRect(
    child: AnimatedBuilder(
      animation: presence,
      builder: (context, child) {
        final way = isAhead
            ? 1 - presence.value
            : -math.max(1 - presence.value, covered());
        return FractionalTranslation(
          translation: Offset(0, isUp ? way : -way),
          child: Opacity(opacity: (1 - way.abs()).clamp(0, 1), child: child),
        );
      },
      child: child,
    ),
  );
}
