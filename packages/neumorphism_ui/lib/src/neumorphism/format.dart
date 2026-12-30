import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart' show RawWidgetsLocalizations;

import 'localizations.dart';

/// Writes numbers and dates in the language of the app.
abstract final class NeumorphicFormat {
  /// A number, such as "1,234.5" in English, with at most [maximumFractionDigits] digits after the point.
  static String number(
    BuildContext context,
    num value, {
    int maximumFractionDigits = 1,
  }) =>
      NeumorphicLocalizations.of(context)
          .formatNumber(value, maximumFractionDigits: maximumFractionDigits);

  /// A fraction as a percentage: 0.42 is "42%".
  static String percent(BuildContext context, num value) =>
      NeumorphicLocalizations.of(context).formatPercent(value);

  /// A full date, such as "Thursday, November 26, 2026".
  static String date(BuildContext context, DateTime value) =>
      NeumorphicLocalizations.of(context).formatFullDate(value);

  /// A short date, such as "Nov 26, 2026".
  static String mediumDate(BuildContext context, DateTime value) =>
      RawWidgetsLocalizations.of(context).formatMediumDate(value);

  /// A time with 24 hours, such as "16:05".
  static String time(BuildContext context, DateTime value) =>
      NeumorphicLocalizations.of(context).formatTime(value);
}
