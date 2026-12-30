import 'package:flutter/widgets.dart';

import '../barrier.dart';

/// Draws what [paint] builds behind [barrier], which takes the taps.
Widget paintedBarrier(
  RawBarrierBuilder paint,
  Animation<double> animation,
  Widget barrier,
) => Stack(
  fit: StackFit.expand,
  children: [
    IgnorePointer(
      child: ExcludeSemantics(
        child: Builder(builder: (context) => paint(context, animation)),
      ),
    ),
    barrier,
  ],
);
