import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../surface/surface.dart';

/// The motion of something that takes the place of something else.
const RawMotion antChangeMotion = RawMotion.timed(
  duration: antMid,
  curve: antEaseOut,
  reverseCurve: FlippedCurve(antEaseOut),
);

/// Fades [child] in while it moves up to its place.
class AntRise extends StatelessWidget {
  /// Fades [child] in.
  const AntRise({
    super.key,
    required this.presence,
    required this.rise,
    required this.child,
  });

  /// How visible it is, from 0 to 1.
  final Animation<double> presence;

  /// How far below its place it starts; less than 0 is above it.
  final double rise;

  /// The widget that appears.
  final Widget child;

  // Two pieces in one place are hardly ever both to be seen.
  static const Curve _clearing = Interval(0.4, 0.85);

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: presence,
    child: child,
    builder: (context, child) {
      final there = presence.value.clamp(0.0, 1.0);
      return Transform.translate(
        offset: Offset(0, rise * (1 - there)),
        child: Opacity(opacity: _clearing.transform(there), child: child),
      );
    },
  );
}
