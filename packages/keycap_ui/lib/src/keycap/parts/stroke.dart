/// How a widget appears and disappears: up and down like a button, or with the
/// turn of a wheel.
library;

import 'dart:math' as math;

import 'package:flutter/widgets.dart';

/// Moves [child] down as it disappears, and up as it appears. Of two widgets
/// that change places, one shows at a time.
class KeycapStroke extends StatelessWidget {
  /// [child], shown as far as [presence].
  const KeycapStroke({
    super.key,
    required this.presence,
    this.covered,
    this.travel = 3,
    required this.child,
  });

  /// How much of it shows, from 0 to 1.
  final Animation<double> presence;

  /// How much of a newer widget shows, from 0 to 1; null if there is none.
  final ValueGetter<double>? covered;

  /// How far down it goes.
  final double travel;

  /// The widget that appears or disappears.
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

/// Turns [child] in on one side and out on the other, like a digit on a wheel,
/// such as in a counter.
class KeycapThumbWheel extends StatelessWidget {
  /// [child], shown as far as [presence].
  const KeycapThumbWheel({
    super.key,
    required this.presence,
    required this.isAhead,
    required this.covered,
    required this.isUp,
    required this.child,
  });

  /// How much of it shows, from 0 to 1.
  final Animation<double> presence;

  /// Whether it is the new one.
  final bool isAhead;

  /// How much of a newer widget shows, from 0 to 1.
  final ValueGetter<double> covered;

  /// Whether the wheel turns upwards.
  final bool isUp;

  /// The widget that appears or disappears.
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
