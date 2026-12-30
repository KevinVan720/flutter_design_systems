import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import 'theme.dart';

/// The sizes of Brutalism's pages and controls, for your own components beside them.
///
/// ```dart
/// SizedBox(height: BrutalChromeMetrics.field, child: child)
/// ```
abstract final class BrutalChromeMetrics {
  /// The smallest tap target for the pointer.
  static const double pointerTarget = 24;

  /// The smallest tap target for a finger. [BrutalThemeData.tapTargets] uses it.
  static const double touchTarget = 40;

  /// The smallest tap target at [context], for a finger or the pointer.
  static double targetOf(BuildContext context) =>
      RawTapTargets.of(context).sizeOn().shortestSide;

  /// The height of a control and of a field with one line at the standard density.
  static const double field = BrutalMetrics.controlHeight;

  /// The greatest width of a form, a dialog or a column of text.
  static const double readingWidth = BrutalMetrics.readingWidth;

  /// The least width of a window for the layout of a tablet, as with a navigation rail.
  static const double tablet = 600;

  /// The least width of a window for the layout of a desktop, as with a sidebar.
  static const double desktop = 1024;
}
