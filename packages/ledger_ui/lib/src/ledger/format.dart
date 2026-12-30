import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart' show RawTimeOfDay;
import 'package:ui_core/ui_core.dart' show RawWidgetsLocalizations;
import 'package:ui_core/ui_core.dart' show upperCaseFor;
import 'package:intl/intl.dart' show Intl, NumberFormat;

import 'components/host.dart' show LedgerHost;

/// Amounts, dates, times and numbers as text, in the language of the app.
///
/// An amount is in [LedgerHost.currency]. Nothing here asks for the time of
/// day: give the date yourself.
///
/// ```dart
/// Text(LedgerFormat.money(context, -1326.44), style: t.amount)
/// ```
abstract final class LedgerFormat {
  /// The minus sign of every negative amount (U+2212).
  static const String minus = '−';

  /// An amount in its pieces: sign, symbol, whole units, decimal separator and
  /// cents.
  ///
  /// The sign is empty for a positive amount if [showSign] is false. [currency]
  /// is an ISO 4217 code; null takes [LedgerHost.currency]. In a currency
  /// without cents, the last two are empty.
  static ({
    String sign,
    String symbol,
    String whole,
    String decimalSeparator,
    String cents,
  })
  moneyParts(
    BuildContext context,
    num amount, {
    bool showSign = false,
    String? currency,
  }) {
    final format = _currencyFormat(context, currency);
    final digits = format.decimalDigits ?? 2;
    var unit = 1;
    for (var i = 0; i < digits; i++) {
      unit *= 10;
    }
    final minor = (amount.abs() * unit).round();
    final locale = format.locale;
    return (
      sign: _signOf(amount, showSign, unit),
      symbol: format.currencySymbol,
      whole: NumberFormat.decimalPattern(locale).format(minor ~/ unit),
      decimalSeparator: digits == 0 ? '' : format.symbols.DECIMAL_SEP,
      cents: digits == 0
          ? ''
          : NumberFormat('0' * digits, locale).format(minor % unit),
    );
  }

  /// An amount as text, such as "$6,248.30".
  ///
  /// [showSign] writes a "+" before a positive amount. Without [showCents] the
  /// amount is rounded to whole units, a half to the even one. [currency] is an
  /// ISO 4217 code; null takes [LedgerHost.currency].
  static String money(
    BuildContext context,
    num amount, {
    bool showCents = true,
    bool showSign = false,
    String? currency,
  }) {
    final format = _currencyFormat(
      context,
      currency,
      decimalDigits: showCents ? null : 0,
    );
    final digits = format.decimalDigits ?? 2;
    var unit = 1;
    for (var i = 0; i < digits; i++) {
      unit *= 10;
    }
    final size = digits == 0
        ? wholeDollars(amount)
        : (amount.abs() * unit).round() / unit;
    final lead = _signOf(amount, showSign, unit);
    return '$lead${format.format(size)}';
  }

  /// The number format for [currency] in the app's language.
  static NumberFormat _currencyFormat(
    BuildContext context,
    String? currency, {
    int? decimalDigits,
  }) {
    final code = currency ?? LedgerHost.currencyOf(context);
    final tag = Localizations.maybeLocaleOf(context)?.toString() ?? 'en';
    final locale = Intl.verifiedLocale(
      tag,
      NumberFormat.localeExists,
      onFailure: (_) => 'en',
    );
    final natural = NumberFormat.simpleCurrency(locale: locale, name: code);
    if (decimalDigits == null || (natural.decimalDigits ?? 2) == 0) {
      return natural;
    }
    return NumberFormat.simpleCurrency(
      locale: locale,
      name: code,
      decimalDigits: decimalDigits,
    );
  }

  /// [words] as text that never breaks into two lines, such as an amount in a
  /// sentence.
  ///
  /// ```dart
  /// Text('The Wren Card balance of ${LedgerFormat.unbroken(LedgerFormat.money(context, -1326.44))} is netted out.')
  /// ```
  static String unbroken(String words) => words
      .replaceAll(' ', '\u00A0')
      .runes
      .map(String.fromCharCode)
      .join('\u2060');

  /// [figure] as text that is always written from left to right, such as
  /// "+$73.42" in Arabic.
  ///
  /// ```dart
  /// Text('${LedgerFormat.isolated('+3.86%')} since September')
  /// ```
  static String isolated(String figure) => '\u2066$figure\u2069';

  /// [amount] in whole units and without its sign, a half rounded to the even
  /// one: 2.50 is 2, and 3.50 is 4.
  static int wholeDollars(num amount) {
    final cents = (amount.abs() * 100).round();
    final dollars = cents ~/ 100;
    final rest = cents % 100;
    return rest > 50 || (rest == 50 && dollars.isOdd) ? dollars + 1 : dollars;
  }

  static String _signOf(num amount, bool sign, int unit) {
    if ((amount.abs() * unit).round() == 0) return '';
    if (amount < 0) return minus;
    return sign ? '+' : '';
  }

  /// A date, such as "Nov 1", with its weekday or its year if asked for.
  static String date(
    BuildContext context,
    DateTime d, {
    bool showWeekday = false,
    bool showYear = false,
  }) {
    final words = RawWidgetsLocalizations.of(context);
    final day = showYear
        ? words.formatMediumDate(d)
        : words.formatShortMonthDay(d);
    if (!showWeekday) return day;
    // ui_core names a weekday only as a calendar's head ("Su"); in English
    // Ledger writes the statement's three letters.
    final weekday = _inEnglish(context)
        ? _englishWeekdays[d.weekday - 1]
        : words.formatShortWeekday(d.weekday);
    return '$weekday${words.listSeparator}$day';
  }

  /// A date in full, such as "Wednesday, October 28, 2026".
  static String longDate(BuildContext context, DateTime d) =>
      RawWidgetsLocalizations.of(context).formatFullDate(d);

  /// A month, such as "October", or "Oct" if [short].
  static String month(
    BuildContext context,
    DateTime d, {
    bool short = false,
    bool showYear = false,
  }) {
    final words = RawWidgetsLocalizations.of(context);
    if (showYear && !short) return words.formatMonthYear(d);
    final name = short ? words.formatShortMonth(d) : words.formatMonth(d);
    return showYear ? '$name ${words.formatYear(d)}' : name;
  }

  /// A time of day, such as "8:12 AM" or "20:12".
  ///
  /// [alwaysUse24HourFormat] null takes the device's setting.
  static String time(
    BuildContext context,
    DateTime d, {
    bool? alwaysUse24HourFormat,
  }) {
    final h24 =
        alwaysUse24HourFormat ??
        MediaQuery.maybeAlwaysUse24HourFormatOf(context) ??
        false;
    if (!h24 && _inEnglish(context)) {
      // The statement's clock: a plain space before the AM or PM.
      final hour = d.hour % 12 == 0 ? 12 : d.hour % 12;
      final minute = d.minute.toString().padLeft(2, '0');
      return '$hour:$minute ${d.hour < 12 ? 'AM' : 'PM'}';
    }
    return RawWidgetsLocalizations.of(context).formatTimeOfDay(
      RawTimeOfDay(hour: d.hour, minute: d.minute),
      alwaysUse24HourFormat: h24,
    );
  }

  static bool _inEnglish(BuildContext context) =>
      (Localizations.maybeLocaleOf(context)?.languageCode ?? 'en') == 'en';

  static const List<String> _englishWeekdays = <String>[
    'Mon',
    'Tue',
    'Wed',
    'Thu',
    'Fri',
    'Sat',
    'Sun',
  ];

  /// The initials of [name]: of its first and its last word, or its first two
  /// letters if it is one word.
  ///
  /// They are in capitals; [locale] says of which language.
  static String initials(String name, {Locale? locale}) {
    final words = name
        .replaceAll('&', ' ')
        .split(RegExp(r'\s+'))
        .where((w) => w.isNotEmpty && _alnum.hasMatch(w[0]))
        .toList();
    if (words.isEmpty) return '';
    if (words.length > 1) {
      return upperCaseFor(words.first[0], locale) +
          upperCaseFor(words.last[0], locale);
    }
    final w = words.first;
    return upperCaseFor(w.substring(0, w.length < 2 ? w.length : 2), locale);
  }

  static final RegExp _alnum = RegExp(r'[\p{L}\p{N}]', unicode: true);

  /// [part] of [whole] in whole percent, a half rounded to the even number; 0
  /// if [whole] is 0.
  static int percent(num part, num whole) {
    if (whole == 0 || !part.isFinite || !whole.isFinite) return 0;
    final v = 100 * part / whole;
    final floor = v.floor();
    final rest = v - floor;
    if (rest > 0.5 || (rest == 0.5 && floor.isOdd)) return floor + 1;
    return floor;
  }

  /// A whole number with its separators, such as "14,880".
  static String count(BuildContext context, int value) =>
      RawWidgetsLocalizations.of(context).formatDecimal(value);
}
