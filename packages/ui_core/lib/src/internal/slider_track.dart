/// Calculations that the sliders, [RawProgress] and [RawMeter] share.
library;

import 'package:flutter/widgets.dart';

import '../progress.dart' show RawMeter, RawProgress;

/// [value] limited to [min] and [max], and with [divisions] moved to the
/// nearest step.
double rawSliderSnap(double value, double min, double max, int? divisions) {
  final c = value.clamp(min, max);
  final range = max - min;
  if (divisions == null || divisions <= 0 || range == 0) return c;
  final unit = range / divisions;
  return min + ((c - min) / unit).round() * unit;
}

/// Where [value] is between [min] and [max], from 0 to 1; 0 when the two are
/// equal.
double rawSliderFraction(double value, double min, double max) {
  final range = max - min;
  return range == 0 ? 0 : ((value - min) / range).clamp(0.0, 1.0);
}

/// Where the point [at] is on a track, from 0 to 1. The track is [length] long
/// and its thumb [extent]. With [reversed] the track starts at the right or at
/// the bottom.
double rawSliderFractionAt(
  double at,
  double length,
  double extent, {
  bool reversed = false,
}) {
  final run = length - extent;
  var f = run <= 0 ? 0.0 : (at - extent / 2) / run;
  f = f.clamp(0.0, 1.0);
  return reversed ? 1 - f : f;
}

/// The mouse cursor over the track of a slider, or over its [thumb]. Null for
/// [given] uses a grabbing hand over the thumb and the click cursor over the
/// track.
MouseCursor rawSliderCursor({
  required MouseCursor? given,
  required bool enabled,
  required bool dragging,
  required bool thumb,
}) {
  if (given != null) {
    return WidgetStateProperty.resolveAs<MouseCursor>(given, {
      if (!enabled) WidgetState.disabled,
      if (enabled && dragging) WidgetState.dragged,
    });
  }
  if (!enabled) return SystemMouseCursors.basic;
  if (dragging) return SystemMouseCursors.grabbing;
  return thumb ? SystemMouseCursors.grab : SystemMouseCursors.click;
}
