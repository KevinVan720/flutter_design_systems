/// The animations for a value that changes.
library;

import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

/// Shows [child] only in the second half of [presence], after the old one is
/// gone.
Widget civicFadeThrough(Animation<double> presence, Widget child) =>
    AnimatedBuilder(
      animation: presence,
      child: child,
      builder: (context, child) => Opacity(
        opacity: (presence.value * 2 - 1).clamp(0.0, 1.0),
        child: child,
      ),
    );

/// Rolls a digit out and the next one in.
Widget civicRoll(RawSwapDetails details, bool isUp, Widget child) {
  final from = isUp == details.isLeaving ? -1.0 : 1.0;
  return ClipRect(
    child: AnimatedBuilder(
      animation: details.presence,
      child: child,
      builder: (context, child) => FractionalTranslation(
        translation: Offset(0, from * (1 - details.presence.value)),
        child: child,
      ),
    ),
  );
}
