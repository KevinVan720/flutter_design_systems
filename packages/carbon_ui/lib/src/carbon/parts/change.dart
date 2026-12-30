/// How one content changes to another.
library;

import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

/// [child] that only shows in the second half of [presence], so that the old
/// content is gone before the new one appears.
Widget carbonFadeThrough(Animation<double> presence, Widget child) =>
    AnimatedBuilder(
      animation: presence,
      child: child,
      builder: (context, child) => Opacity(
        opacity: (presence.value * 2 - 1).clamp(0.0, 1.0),
        child: child,
      ),
    );

/// A digit that rolls up or down to the next one, by whether the number goes
/// [isUp].
Widget carbonRoll(RawSwapDetails details, bool isUp, Widget child) {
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
