import 'package:flutter/widgets.dart';

import '../theme.dart';

/// Lets the list in [child] stop only at whole lines.
Widget termSnapLines(BuildContext context, Widget child) {
  final lh = context.termGrid.lineHeight;
  return NotificationListener<ScrollEndNotification>(
    onNotification: (end) {
      final m = end.metrics;
      final at = end.context;
      if (m.axis != Axis.vertical || at == null) return false;
      final line = (m.pixels / lh).round() * lh;
      final to = line.clamp(m.minScrollExtent, m.maxScrollExtent);
      if ((to - m.pixels).abs() < 0.5) return false;
      Scrollable.maybeOf(at)?.position.animateTo(
        to,
        duration: context.termTheme.motion.screen,
        curve: Curves.easeOut,
      );
      return false;
    },
    child: child,
  );
}
