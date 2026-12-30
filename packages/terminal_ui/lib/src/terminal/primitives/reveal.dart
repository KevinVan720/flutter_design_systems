/// The animation of menus and tooltips.
library;

import 'package:flutter/widgets.dart';

/// Shows [child] line by line.
class TermReveal extends StatelessWidget {
  /// Shows [child] with [presence].
  const TermReveal({
    super.key,
    required this.presence,
    required this.above,
    this.maxHeight = double.infinity,
    required this.child,
  });

  /// How far it has opened, from 0 to 1.
  final Animation<double> presence;

  /// Whether it is above what opened it.
  final bool above;

  /// Its greatest height. Leave it out for a menu or a popover, which has a
  /// limit already.
  final double maxHeight;

  /// What is shown.
  final Widget child;

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: presence,
    builder: (context, child) {
      // A spring only nears 1: within a hair of it, it is open.
      final v = presence.value;
      final t = v >= 0.995 ? 1.0 : v.clamp(0.0, 1.0);
      return ClipRect(
        clipBehavior: t >= 1 ? Clip.none : Clip.hardEdge,
        child: Align(
          alignment: above
              ? AlignmentDirectional.bottomStart
              : AlignmentDirectional.topStart,
          widthFactor: 1,
          heightFactor: t,
          child: child,
        ),
      );
    },
    child: ConstrainedBox(
      constraints: BoxConstraints(maxHeight: maxHeight),
      child: child,
    ),
  );
}
