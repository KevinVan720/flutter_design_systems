import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

/// How a surface replaces another one.
const RawMotion nothingChangeMotion = RawMotion.timed(
  duration: Duration(milliseconds: 220),
  curve: Curves.easeOutCubic,
  reverseCurve: FlippedCurve(Curves.easeOutCubic),
);

/// Moves [child] up to its place and fades it in, as [presence] goes from 0 to
/// 1.
class NothingRise extends StatelessWidget {
  /// Shows [child] as far as [presence] says.
  const NothingRise({
    super.key,
    required this.presence,
    required this.rise,
    required this.child,
  });

  /// How far it is there.
  final Animation<double> presence;

  /// How far below its place it starts; a negative number is above it.
  final double rise;

  /// What appears.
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
