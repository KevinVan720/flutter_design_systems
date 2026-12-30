// Gloss: days as its parts show them. A day shown takes one format, with its
// year.

import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

/// How Gloss writes values.
abstract final class GlossFormat {
  /// [value] as Gloss's date fields write it, in the reader's language: "Nov
  /// 26, 2026" in American English, "26 nov. 2026" in French.
  ///
  /// ```dart
  /// GlossFormat.mediumDate(context, DateTime(2026, 11, 26))
  /// ```
  static String mediumDate(BuildContext context, DateTime value) =>
      RawWidgetsLocalizations.of(context).formatMediumDate(value);
}
