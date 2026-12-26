/// How a thing comes and goes in Keycap: down like a key that is pressed and up
/// like one let go, and a counter's digits on a thumb wheel.
library;

import 'dart:math' as math;

import 'package:flutter/widgets.dart';

/// [child] going down in the first half of a change and coming up in the
/// second, so that one of two pieces is up at a time.
class KeycapStroke extends StatelessWidget {
  /// [child], up as far as [presence].
  const KeycapStroke({
    super.key,
    required this.presence,
    this.covered,
    this.travel = 3,
    required this.child,
  });

  /// How far it is there, 0 to 1.
  final Animation<double> presence;

  /// How far a newer piece has come over it, 0 to 1.
  final ValueGetter<double>? covered;

  /// How far down it goes.
  final double travel;

  /// What comes or goes.
  final Widget child;

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: presence,
    builder: (context, child) {
      final there = math.min(presence.value, 1 - (covered?.call() ?? 0.0));
      final up = (there * 2 - 1).clamp(0.0, 1.0);
      return Opacity(
        opacity: up,
        child: Transform.translate(
          offset: Offset(0, travel * (1 - up)),
          child: child,
        ),
      );
    },
    child: child,
  );
}

/// [child] on the rim of a wheel behind a window: it turns in from one edge and
/// away over the other, flatter the further it has turned.
class KeycapThumbWheel extends StatelessWidget {
  /// [child], there as far as [presence].
  const KeycapThumbWheel({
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

  /// Whether the wheel turns up.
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
        final angle = (isUp ? way : -way) * math.pi / 2;
        final flat = math.max(0.0, math.cos(angle));
        return Opacity(
          opacity: flat,
          child: FractionalTranslation(
            translation: Offset(0, math.sin(angle) * .62),
            child: Transform.scale(scaleY: flat, child: child),
          ),
        );
      },
      child: child,
    ),
  );
}
