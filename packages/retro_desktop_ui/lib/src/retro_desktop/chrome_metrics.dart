import 'dart:math' as math;

import 'package:flutter/widgets.dart';

import 'package:ui_core/ui_core.dart';

/// The least sizes of controls.
///
/// ```dart
/// SizedBox(height: RetroDesktopChromeMetrics.targetOf(context))
/// ```
abstract final class RetroDesktopChromeMetrics {
  /// The least height that can be pressed with a mouse.
  static const double target = 40;

  /// Whether the controls at [context] are used with a finger.
  static bool touchOf(BuildContext context) =>
      RawTapTargets.of(context).inputOn(RawPlatformScope.of(context)) ==
      RawInput.touch;

  /// The least size that can be pressed at [context].
  static double targetOf(BuildContext context) {
    final floors = RawTapTargets.of(context);
    return touchOf(context)
        ? floors.touch.height
        : math.max(target, floors.pointer.height);
  }
}
