import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../surface/surface.dart';

/// How a piece takes another's place: one movement, so that the old one is as
/// far gone as the new one is there. Not exported.
const RawMotion spectrumChangeMotion = RawMotion.timed(
  duration: Duration(milliseconds: 200),
  curve: spectrumEaseOut,
  reverseCurve: FlippedCurve(spectrumEaseOut),
);

/// [child] coming up to its place as [presence] runs from 0 to 1: from [rise]
/// under it (below 0: from over it), and clear before it stands. Not exported.
class SpectrumRise extends StatelessWidget {
  /// [child], as far there as [presence] says.
  const SpectrumRise({
    super.key,
    required this.presence,
    required this.rise,
    required this.child,
  });

  /// How far it is there.
  final Animation<double> presence;

  /// How far under its place it starts.
  final double rise;

  /// What comes.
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
