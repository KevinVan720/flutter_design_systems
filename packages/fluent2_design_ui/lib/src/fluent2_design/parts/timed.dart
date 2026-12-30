import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

/// A motion of [time] on [curve]; none when [time] is zero.
RawMotion fluent2Timed(Duration time, Curve curve) => time == Duration.zero
    ? RawMotion.none
    : RawMotion.timed(duration: time, curve: curve);

/// Shows [child] only in the second half of [presence], so that it doesn't
/// overlap what it replaces.
Widget fluent2FadeThrough(Animation<double> presence, Widget child) =>
    FadeTransition(
      opacity: presence.drive(CurveTween(curve: const Interval(0.5, 1))),
      child: child,
    );
