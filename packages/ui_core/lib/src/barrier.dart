import 'package:flutter/widgets.dart';

/// Draws the barrier behind a dialog or a sheet, in place of a plain colour.
/// [animation] goes from 0 (closed) to 1 (open).
///
/// You only draw it: taps and the name for a screen reader still work.
///
/// {@category Overlays & routes}
typedef RawBarrierBuilder = Widget Function(
  BuildContext context,
  Animation<double> animation,
);
