import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart' show RawPopoverSide;

import '../theme.dart';

/// The surface's rise: a fade and 8 of travel from the side it opens on, by
/// the overlay's spring.
Widget fluent2Rise(
  Animation<double> animation,
  RawPopoverSide side,
  Widget child,
) => AnimatedBuilder(
  animation: animation,
  builder: (context, surface) {
    final p = animation.value.clamp(0.0, 1.0);
    final d = (1 - p) * Fluent2Spacing.s;
    final rtl = Directionality.of(context) == TextDirection.rtl;
    return Opacity(
      opacity: p,
      child: Transform.translate(
        offset: switch (side) {
          RawPopoverSide.below => Offset(0, -d),
          RawPopoverSide.above => Offset(0, d),
          RawPopoverSide.start => Offset(rtl ? -d : d, 0),
          RawPopoverSide.end => Offset(rtl ? d : -d, 0),
        },
        child: surface,
      ),
    );
  },
  child: child,
);
