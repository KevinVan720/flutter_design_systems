import 'dart:ui' show Locale;

import 'package:ui_core/ui_core.dart' show upperCaseFor;

/// Formats amounts, dates and times in English, as in "−$1,326.44", "Mon, Oct
/// 26" and "In 4 days". Amounts are in US dollars.
///
/// It is for components that you copy. An app formats in the reader's language
/// with `RawWidgetsLocalizations`, such as with its `formatMediumDate` and
/// `formatDecimal`.
abstract final class FrostedFormat {
  /// The minus sign (U+2212), instead of a hyphen.
  static const String minus = '−';

  static const List<String> _monthNames = <String>[
    'January',
    'February',
    'March',
    'April',
    'May',
    'June',
    'July',
    'August',
    'September',
    'October',
    'November',
    'December',
  ];

  static const List<String> _weekdays = <String>[
    'Monday',
    'Tuesday',
    'Wednesday',
    'Thursday',
    'Friday',
    'Saturday',
    'Sunday',
  ];

  /// The three pieces of an amount: its sign, its whole dollars and its cents.
  /// `moneyParts(-1326.44)` is `(sign: '−', whole: '1,326', cents: '44')`. A
  /// positive amount has a "+" only with [sign].
  static ({String sign, String whole, String cents}) moneyParts(
    num amount, {
    bool sign = false,
  }) {
    final cents = (amount.abs() * 100).round();
    return (
      sign: _signOf(amount, sign),
      whole: _grouped(cents ~/ 100),
      cents: (cents % 100).toString().padLeft(2, '0'),
    );
  }

  /// An amount as text: "$6,248.30", or "+$3,412.50" with [sign]. Without
  /// [cents] it is rounded to whole dollars, and half a dollar to the nearest
  /// even one.
  static String money(num amount, {bool cents = true, bool sign = false}) {
    final lead = _signOf(amount, sign);
    if (!cents) return '$lead\$${_grouped(wholeDollars(amount))}';
    final parts = moneyParts(amount);
    return '$lead\$${parts.whole}.${parts.cents}';
  }

  /// An [amount] in whole dollars, without its sign. Half a dollar is rounded
  /// to the nearest even one: 2.50 is 2, and 3.50 is 4.
  static int wholeDollars(num amount) {
    final cents = (amount.abs() * 100).round();
    final dollars = cents ~/ 100;
    final rest = cents % 100;
    return rest > 50 || (rest == 50 && dollars.isOdd) ? dollars + 1 : dollars;
  }

  static String _signOf(num amount, bool sign) {
    if ((amount.abs() * 100).round() == 0) return '';
    if (amount < 0) return minus;
    return sign ? '+' : '';
  }

  /// A day as seen from [now]: "Today", "Yesterday" or "Mon, Oct 26", with the
  /// year when it is another.
  static String day(DateTime d, {required DateTime now}) {
    final days = _days(d, now);
    if (days == 0) return 'Today';
    if (days == -1) return 'Yesterday';
    final s = '${weekday(d)}, ${month(d, short: true)} ${d.day}';
    return d.year == now.year ? s : '$s, ${d.year}';
  }

  /// A day: "Nov 1", "Sun, Nov 1" with [weekday], or "Nov 1, 2026" with [year].
  static String date(DateTime d, {bool weekday = false, bool year = false}) {
    var s = '${month(d, short: true)} ${d.day}';
    if (weekday) s = '${FrostedFormat.weekday(d)}, $s';
    return year ? '$s, ${d.year}' : s;
  }

  /// A whole date: "Wednesday, October 28, 2026".
  static String longDate(DateTime d) =>
      '${weekday(d, short: false)}, ${month(d)} ${d.day}, ${d.year}';

  /// A month: "October", "Oct" with [short], or "October 2026" with [year].
  static String month(DateTime d, {bool short = false, bool year = false}) {
    final name = _monthNames[d.month - 1];
    final word = short ? name.substring(0, 3) : name;
    return year ? '$word ${d.year}' : word;
  }

  /// A weekday: "Wed", or "Wednesday" without [short].
  static String weekday(DateTime d, {bool short = true}) {
    final name = _weekdays[d.weekday - 1];
    return short ? name.substring(0, 3) : name;
  }

  /// A time: "8:12 AM". For one in the reader's language use `formatTimeOfDay`
  /// of `RawWidgetsLocalizations`.
  static String time(DateTime d) {
    final hour = d.hour % 12 == 0 ? 12 : d.hour % 12;
    final minute = d.minute.toString().padLeft(2, '0');
    return '$hour:$minute ${d.hour < 12 ? 'AM' : 'PM'}';
  }

  /// The number of days from [now] to [d].
  static int daysUntil(DateTime d, {required DateTime now}) => _days(d, now);

  /// A day in the future as seen from [now]: "Today", "Tomorrow" or "In 4
  /// days".
  static String inDays(DateTime d, {required DateTime now}) {
    final n = _days(d, now);
    if (n == 0) return 'Today';
    if (n == 1) return 'Tomorrow';
    return 'In $n days';
  }

  /// A greeting: "Good morning, Maren" before 12, "Good afternoon" before 5 PM
  /// and "Good evening" after that.
  static String greeting(String first, {required DateTime now}) {
    final part = now.hour < 12
        ? 'morning'
        : now.hour < 17
        ? 'afternoon'
        : 'evening';
    return 'Good $part, $first';
  }

  /// A day and a time: "Wed, Oct 28 · 7:42 PM".
  static String nowLabel(DateTime now) =>
      '${date(now, weekday: true)} · ${time(now)}';

  /// The initials of a name, for an avatar: "BF" for "Blue Fern Café", and "CL"
  /// for "Cloudbox". They are capitals as [locale] has them.
  static String initials(String name, {Locale? locale}) {
    final words = name
        .replaceAll('&', ' ')
        .split(RegExp(r'\s+'))
        .where((w) => w.isNotEmpty && _alnum.hasMatch(w[0]))
        .toList();
    if (words.isEmpty) return '';
    if (words.length > 1) {
      return upperCaseFor(words[0][0], locale) +
          upperCaseFor(words[1][0], locale);
    }
    final w = words.first;
    return upperCaseFor(w.substring(0, w.length < 2 ? w.length : 2), locale);
  }

  static final RegExp _alnum = RegExp(r'[\p{L}\p{N}]', unicode: true);

  /// A share as a whole percentage, with a half rounded to the nearest even
  /// number: `percent(2840, 4000)` is 71.
  static int percent(num part, num whole) {
    final v = 100 * part / whole;
    final floor = v.floor();
    final rest = v - floor;
    if (rest > 0.5 || (rest == 0.5 && floor.isOdd)) return floor + 1;
    return floor;
  }

  /// A number with separators: "14,880".
  static String count(int value) =>
      '${value < 0 ? '-' : ''}${_grouped(value.abs())}';

  /// A number with a noun: "1 bill" or "3 bills". Give [many] for an irregular
  /// plural.
  static String plural(int n, String one, [String? many]) =>
      '${count(n)} ${n == 1 ? one : (many ?? '${one}s')}';

  /// The number of days from [now] to [d], counted in UTC, because a day on
  /// which the clocks change isn't 24 hours long.
  static int _days(DateTime d, DateTime now) => DateTime.utc(
    d.year,
    d.month,
    d.day,
  ).difference(DateTime.utc(now.year, now.month, now.day)).inDays;

  /// A number with separators, without the package intl.
  static String _grouped(int value) {
    final digits = value.toString();
    final buffer = StringBuffer();
    for (var index = 0; index < digits.length; index += 1) {
      final fromEnd = digits.length - index;
      if (index > 0 && fromEnd % 3 == 0) buffer.write(',');
      buffer.write(digits[index]);
    }
    return buffer.toString();
  }
}
