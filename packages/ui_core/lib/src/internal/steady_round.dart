import 'dart:ui';

import 'package:flutter/foundation.dart';

/// Whether [steadyRound] does anything: in a browser.
@visibleForTesting
bool debugSteadyRounds = kIsWeb;

/// [box] with corners that differ by a five hundredth of a pixel, for a clip.
///
/// The web engine has one shader program for a clip with four equal round corners and
/// another for one with different corners. Where a clip lies between two pixels, its
/// equal corners come out different by a rounding error, so a page that scrolls needs
/// both, for each kind of thing in the clip. The page stops while they are compiled.
/// With this it always needs the second one. You can't see the difference.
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
