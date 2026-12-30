/// How something appears and goes: it grows and fades, and the digits of a
/// counter slide.
library;

import 'dart:math' as math;

import 'package:flutter/widgets.dart';

/// [child] going in the first half of a change and appearing in the second, so
/// that one of two is seen at a time.
class GlossRising extends StatelessWidget {
  /// [child], visible as far as [presence].
  const GlossRising({
    super.key,
    required this.presence,
    this.covered,
    this.from = .88,
    required this.child,
  });

  /// How visible it is, 0 to 1.
  final Animation<double> presence;

  /// How far a newer one covers it, 0 to 1.
  final ValueGetter<double>? covered;

  /// Its size when it starts.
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

/// [child] sliding in at one edge and out at the other.
class GlossSliding extends StatelessWidget {
  /// [child], in place as far as [presence].
  const GlossSliding({
    super.key,
    required this.presence,
    required this.isAhead,
    required this.covered,
    required this.isUp,
    required this.child,
  });

  /// How far it is in place, 0 to 1.
  final Animation<double> presence;

  /// Whether it is the new one.
  final bool isAhead;

  /// How far a newer one covers it, 0 to 1.
  final ValueGetter<double> covered;

  /// Whether it slides up.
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
