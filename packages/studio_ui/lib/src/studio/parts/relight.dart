/// How the old and the new content change places in [StudioSwap] and [StudioCounter].
library;

import 'dart:math' as math;

import 'package:flutter/widgets.dart';

/// Fades [child] out in the first half of a change and in in the second half, so that only one of two widgets shows at
/// a time.
class StudioRelit extends StatelessWidget {
  /// [child], shown as far as [presence].
  const StudioRelit({
    super.key,
    required this.presence,
    this.covered,
    required this.child,
  });

  /// How much of it shows, from 0 to 1.
  final Animation<double> presence;

  /// How much a newer widget covers it, from 0 to 1.
  final ValueGetter<double>? covered;

  /// The widget that comes or goes.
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

/// Rolls [child] in at one edge and out at the other, as a digit of a counter.
class StudioDrum extends StatelessWidget {
  /// [child], shown as far as [presence].
  const StudioDrum({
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

  /// How much a newer widget covers it, from 0 to 1.
  final ValueGetter<double> covered;

  /// Whether it rolls up.
  final bool isUp;

  /// The widget that comes or goes.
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
