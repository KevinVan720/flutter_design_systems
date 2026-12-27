import 'package:flutter/widgets.dart';

import '../material/metal.dart';
import '../material/part.dart';

/// How much smaller than `Metal.latch` draws it a latch stands on a page.
const double latchScale = 0.7;

/// The push-latch of a check box, 28 wide: latched in and lit with [on] 1, or,
/// with [on] 0.5, half way with a lit dash on a dark jewel, so it reads apart
/// from a checked one even in greyscale.
class LatchFace extends StatelessWidget {
  /// A latch in [states].
  const LatchFace({super.key, required this.on, required this.states});

  /// How far it is latched: 0, 0.5 or 1.
  final double on;

  /// The states ui_core reports.
  final Set<WidgetState> states;

  @override
  Widget build(BuildContext context) {
    final m = Metal.of(context);
    // The latch drawn at its own size and fitted: the pointer's place on it
    // scales with it.
    return SizedBox.square(
      dimension: 40 * latchScale,
      child: FittedBox(
        child: SizedBox.square(
          dimension: 40,
          child: MetalPart(
            states: states,
            on: on,
            onCurve: Curves.easeOutBack,
            paint: (c, s, v) => m.latch(
              c,
              s,
              v,
              v.on,
              lit: on == 0.5 ? 0 : v.on,
              mixed: on == 0.5 ? 1 : 0,
            ),
          ),
        ),
      ),
    );
  }
}
