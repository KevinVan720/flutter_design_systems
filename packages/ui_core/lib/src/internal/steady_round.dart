import 'dart:ui';

import 'package:flutter/foundation.dart';

/// Whether [steadyRound] does anything: in a browser.
@visibleForTesting
bool debugSteadyRounds = kIsWeb;

/// [box] as a clip for which the web engine always has the same program.
///
/// It works a corner out from where it comes to lie. At most places of a page that
/// scrolls the four come out a millionth from each other, and it cuts by an oval; at
/// the others by a circle. For each it has a program of its own, once more for every
/// kind of drawing in the clip, and the page stands still while a browser compiles
/// it. Corners that differ by a five hundredth of a pixel are never taken for even
/// ones, and nobody sees it.
RRect steadyRound(RRect box) {
  if (!debugSteadyRounds) return box;
  final fits = box.scaleRadii(), r = fits.tlRadius;
  if (r.x <= 1 ||
      r.y <= 1 ||
      fits.trRadius != r ||
      fits.blRadius != r ||
      fits.brRadius != r) {
    return box;
  }
  final less = Radius.elliptical(r.x - 1 / 512, r.y);
  return RRect.fromRectAndCorners(
    fits.outerRect,
    topLeft: r,
    topRight: less,
    bottomLeft: r,
    bottomRight: less,
  );
}
