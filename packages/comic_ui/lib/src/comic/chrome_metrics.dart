import 'package:flutter/widgets.dart';

import 'press.dart';

/// The sizes of Comic's pages and controls.
abstract final class ComicChromeMetrics {
  /// The smallest area to press at [context], as [comicTargetOf].
  static double targetOf(BuildContext context) => comicTargetOf(context);

  /// The height of a text field with one line.
  static const double field = 48;

  /// The least height of a text field with several lines.
  static const double area = 92;

  /// The window width from which a page has the layout for a desktop.
  static const double desktop = 1024;

  /// The margin of a page on a phone.
  static const double margin = 16;
}
