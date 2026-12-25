/// How the parts for change move in Carbon: a short fade in place, no travel.
library;

import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

/// [child] seen only in the second half of its [presence], so of two pieces
/// changing places the old one is gone before the new one shows.
Widget carbonFadeThrough(Animation<double> presence, Widget child) =>
    AnimatedBuilder(
      animation: presence,
      child: child,
      builder: (context, child) => Opacity(
        opacity: (presence.value * 2 - 1).clamp(0.0, 1.0),
        child: child,
      ),
    );

/// A digit moving out of its place and the next one in behind it: from below
/// as the number grows, from above as it falls.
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
