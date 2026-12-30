/// The space that the bar of an `ExpressiveAppShell` needs.
library;

import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart' show RawShellInsets;

import '../chrome_metrics.dart';

/// The height at the bottom that a page keeps free for the bar of an
/// `ExpressiveAppShell`.
///
/// An `ExpressiveScaffold` does this by itself.
abstract final class ExpressiveShellInsets {
  /// The height to keep free at [context]; 0 outside an `ExpressiveAppShell`,
  /// on a page that is pushed and in a sheet.
  static double of(BuildContext context) => RawShellInsets.of(context);

  /// The height to keep free, with the space for the system's bar in
  /// [systemInset].
  static double allowance({
    required double systemInset,
    bool action = false,
    double accessory = 0,
  }) =>
      ExpressiveChromeMetrics.navBarHeight +
      systemInset +
      accessory +
      (action ? ExpressiveChromeMetrics.fabClearance : 0);
}
