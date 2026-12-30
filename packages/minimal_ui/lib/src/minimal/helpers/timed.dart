import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../theme.dart';

/// A motion of [time] on the theme's curve; none when [time] is zero.
RawMotion minimalTimed(MinimalThemeData t, Duration time) =>
    time == Duration.zero
    ? RawMotion.none
    : RawMotion.timed(duration: time, curve: t.motion.curve);

/// [child] that appears in the second half of [presence], after what it
/// replaces is gone.
Widget minimalFadeThrough(Animation<double> presence, Widget child) =>
    FadeTransition(
      opacity: presence.drive(CurveTween(curve: const Interval(0.5, 1))),
      child: child,
    );
