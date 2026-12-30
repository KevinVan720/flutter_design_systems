import 'dart:math' as math;

import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import 'theme.dart';

/// The smallest sizes of the controls.
abstract final class NeumorphicChromeMetrics {
  /// The smallest area that can be pressed at [context], however small the control looks: 40 by 40, unless the app sets
  /// another in a `RawTapTargetScope`.
  static Size targetOf(BuildContext context) => RawTapTargets.of(context).touch;

  /// The height of a button, a field or a row at [context], so that controls side by side have the same height: 48 at
  /// the standard density, 44 at the comfortable and 40 at the compact one.
  static double lineOf(BuildContext context) => math.max(
    NeumorphicTheme.of(context).density.height(48),
    targetOf(context).height,
  );
}
