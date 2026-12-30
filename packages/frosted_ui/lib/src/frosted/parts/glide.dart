import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

import 'face.dart';

/// Moves a [child] to its place while [presence] goes from 0 to 1, from
/// [travel] at the side or from [rise] below, and fades it in. For Frosted's
/// own components.
class FrostedGlide extends StatelessWidget {
  /// Moves [child] to its place.
  const FrostedGlide({
    super.key,
    required this.presence,
    this.travel = 0,
    this.rise = 0,
    required this.child,
  });

  /// How far it has come, from 0 to 1.
  final Animation<double> presence;

  /// How far away it starts, towards the end of the line; a negative one is
  /// before it.
  final double travel;

  /// How far below its place it starts.
  final double rise;

  /// What moves.
  final Widget child;

  // Of two pieces passing each other the one going has all but cleared before
  // the one coming shows.
  static const Curve _clearing = Interval(.45, .85);

  // Once nothing fades: a blur can't be faded from above.
  static const Curve _forming = Interval(.85, 1);

  @override
  Widget build(BuildContext context) {
    final toEnd = Directionality.of(context) == TextDirection.ltr ? 1 : -1;
    // A page or a panel round it that is forming itself.
    final round = FrostedPresence.maybeOf(context) ?? 1;
    final face = FrostedPresence.faceOf(context) ?? 1;
    return AnimatedBuilder(
      animation: presence,
      child: child,
      builder: (context, child) {
        final there = presence.value.clamp(0.0, 1.0);
        return FrostedPresence(
          value: round * _forming.transform(there),
          face: face,
          child: Transform.translate(
            offset: Offset(toEnd * travel, rise) * (1 - there),
            child: Opacity(opacity: _clearing.transform(there), child: child),
          ),
        );
      },
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DiagnosticsProperty<Animation<double>>('presence', presence))
      ..add(DoubleProperty('travel', travel, defaultValue: 0.0))
      ..add(DoubleProperty('rise', rise, defaultValue: 0.0));
  }
}
