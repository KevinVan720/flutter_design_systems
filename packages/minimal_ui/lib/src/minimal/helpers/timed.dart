import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../theme.dart';

/// [time] on the theme's curve, for ui_core's parts; none where the theme has
/// turned its motion off.
RawMotion minimalTimed(MinimalThemeData t, Duration time) =>
    time == Duration.zero
    ? RawMotion.none
    : RawMotion.timed(duration: time, curve: t.motion.curve);

/// [child] seen only in the second half of its [presence], so of two pieces
/// changing places the old one is gone before the new one shows.
Widget minimalFadeThrough(Animation<double> presence, Widget child) =>
    FadeTransition(
      opacity: presence.drive(CurveTween(curve: const Interval(0.5, 1))),
      child: child,
    );
