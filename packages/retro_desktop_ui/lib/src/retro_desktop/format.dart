import 'package:flutter/widgets.dart' show BuildContext;
import 'package:ui_core/ui_core.dart' show RawWidgetsLocalizations;

/// Writes numbers and dates in the language of the app.
///
/// ```dart
/// Text(RetroDesktopFormat.number(context, 1200))
/// ```
abstract final class RetroDesktopFormat {
  /// A number, such as "1,234.5", or "1.234,5" in German.
  static String number(BuildContext context, num value) =>
      RawWidgetsLocalizations.of(context).formatDecimal(value);

  /// A whole number without separators, with zeros before it up to [digits], such as "07".
  static String integer(BuildContext context, int value, {int digits = 1}) {
    assert(digits > 0);
    final words = RawWidgetsLocalizations.of(context);
    final ascii = value.abs().toString().padLeft(digits, '0');
    final shown = StringBuffer(value < 0 ? '-' : '');
    for (final unit in ascii.codeUnits) {
      shown.write(words.formatDecimal(unit - 0x30));
    }
    return shown.toString();
  }

  /// A month and its year, such as "November 2026".
  static String monthYear(BuildContext context, DateTime value) =>
      RawWidgetsLocalizations.of(context).formatMonthYear(value);

  /// A full date, as a screen reader reads it.
  static String date(BuildContext context, DateTime value) =>
      RawWidgetsLocalizations.of(context).formatFullDate(value);

  /// A short date, such as "Oct 2, 2026".
  ///
  /// ```dart
  /// Text(RetroDesktopFormat.mediumDate(context, DateTime(2026, 10, 2)))
  /// ```
  static String mediumDate(BuildContext context, DateTime value) =>
      RawWidgetsLocalizations.of(context).formatMediumDate(value);

  /// A fraction as a percentage: 0.42 is "42%".
  static String percent(BuildContext context, double value) =>
      RawWidgetsLocalizations.of(context).formatPercent(value);
}
