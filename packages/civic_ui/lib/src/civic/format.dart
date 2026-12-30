/// Dates, times, amounts and numbers as text, in the app's language.
library;

import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

/// Writes dates, times, amounts and numbers in the app's language.
///
/// The month of a date is a word, so that it can't be confused with the day.
/// The order of day and month is the language's: "November 14, 2026" in
/// American English and "14 November 2026" for `Locale('en', 'GB')`.
///
/// Times in English are written as "5:30pm", "midday" and "midnight".
abstract final class CivicFormat {
  /// An amount, given in cents or another smallest unit: "€62.50" for 6250.
  /// Whole amounts have no decimals unless you set [cents].
  static String money(
    BuildContext context,
    int minorUnits, {
    required String symbol,
    bool cents = false,
  }) {
    final words = RawWidgetsLocalizations.of(context);
    final absolute = minorUnits.abs();
    final body = cents || absolute % 100 != 0
        ? words.formatDecimal(absolute / 100, fractionDigits: 2)
        : words.formatDecimal(absolute ~/ 100);
    return '${minorUnits < 0 ? '-' : ''}$symbol$body';
  }

  /// A number with its separators, such as "1,240".
  static String count(BuildContext context, int value) =>
      RawWidgetsLocalizations.of(context).formatDecimal(value);

  /// A number with a word: "1 permit" with [one], "3 permits" with [many].
  static String plural(BuildContext context, int n, String one, String many) =>
      '${count(context, n)} ${n == 1 ? one : many}';

  /// A date, such as "November 14, 2026"; with [weekday], "Saturday, November
  /// 14, 2026".
  static String dateOf(
    BuildContext context,
    DateTime d, {
    bool weekday = false,
  }) {
    final words = RawWidgetsLocalizations.of(context);
    return weekday
        ? words.formatFullDate(d)
        : _spelled(words, words.formatMediumDate(d), d);
  }

  /// A date without the year, such as "November 14".
  static String dayMonthOf(BuildContext context, DateTime d) {
    final words = RawWidgetsLocalizations.of(context);
    return _spelled(words, words.formatShortMonthDay(d), d);
  }

  /// Two dates, such as "November 3 to November 14, 2026". The year is given
  /// twice only when it is different.
  static String dateRangeOf(
    BuildContext context,
    DateTime start,
    DateTime end,
  ) {
    final to = _to(context);
    return start.year == end.year
        ? '${dayMonthOf(context, start)}$to${dateOf(context, end)}'
        : '${dateOf(context, start)}$to${dateOf(context, end)}';
  }

  /// A date as "today", "yesterday" or "tomorrow", seen from [now]. Any other
  /// day is written as a date, with the year when it isn't this year.
  ///
  /// "Yesterday" and "tomorrow" exist only in English; other languages get the
  /// date.
  static String relativeOf(
    BuildContext context,
    DateTime d, {
    required DateTime now,
  }) {
    final days = _daysApart(d, now);
    final english = _english(context);
    if (days == 0) {
      return english
          ? 'today'
          : RawWidgetsLocalizations.of(context).currentDateLabel;
    }
    if (english && days == -1) return 'yesterday';
    if (english && days == 1) return 'tomorrow';
    return d.year == now.year ? dayMonthOf(context, d) : dateOf(context, d);
  }

  /// The name of the month, such as "November".
  static String month(BuildContext context, DateTime d) =>
      RawWidgetsLocalizations.of(context).formatMonth(d);

  /// A time with 12 or 24 hours, as the device is set.
  static String time(BuildContext context, DateTime d) => clock(
    context,
    d,
    twentyFourHour: MediaQuery.alwaysUse24HourFormatOf(context),
  );

  /// A time, such as "9am" and "5:30pm", or "17:30" with [twentyFourHour]. To
  /// follow the device's setting, use [time].
  static String clock(
    BuildContext context,
    DateTime d, {
    required bool twentyFourHour,
  }) {
    if (!_english(context)) {
      return RawWidgetsLocalizations.of(context).formatTimeOfDay(
        RawTimeOfDay.fromDateTime(d),
        alwaysUse24HourFormat: twentyFourHour,
      );
    }
    if (twentyFourHour) return '${_two(d.hour)}:${_two(d.minute)}';
    if (d.minute == 0 && d.hour == 0) return 'midnight';
    if (d.minute == 0 && d.hour == 12) return 'midday';
    final hour = d.hour % 12 == 0 ? 12 : d.hour % 12;
    final minute = d.minute == 0 ? '' : ':${_two(d.minute)}';
    return '$hour$minute${d.hour < 12 ? 'am' : 'pm'}';
  }

  /// Two times, such as "9am to 5pm".
  static String clockRange(
    BuildContext context,
    DateTime start,
    DateTime end, {
    required bool twentyFourHour,
  }) =>
      '${clock(context, start, twentyFourHour: twentyFourHour)}'
      '${_to(context)}'
      '${clock(context, end, twentyFourHour: twentyFourHour)}';

  static bool _english(BuildContext context) =>
      (Localizations.maybeLocaleOf(context)?.languageCode ?? 'en') == 'en';

  static String _to(BuildContext context) => _english(context) ? ' to ' : ' – ';

  static String _two(int value) => value.toString().padLeft(2, '0');

  static int _daysApart(DateTime d, DateTime now) => DateTime.utc(
    d.year,
    d.month,
    d.day,
  ).difference(DateTime.utc(now.year, now.month, now.day)).inDays;

  // [text], a locale pattern's day with its month short, with the month in
  // full: the locale's month and year with the year taken away. A locale
  // whose pattern writes the month as a number keeps it.
  static String _spelled(
    RawWidgetsLocalizations words,
    String text,
    DateTime d,
  ) {
    final short = words.formatShortMonth(d);
    final full = words
        .formatMonthYear(d)
        .replaceFirst(words.formatYear(d), '')
        .trim();
    if (short.isEmpty || full.isEmpty || !text.contains(short)) return text;
    return text.replaceFirst(short, full);
  }
}
