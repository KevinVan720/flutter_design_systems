/// English formats for amounts, numbers, dates and times.
library;

import 'package:flutter/widgets.dart';

/// English formats for amounts, numbers, dates and times.
abstract final class ExpressiveDisplayFormat {
  static const List<String> _months = <String>[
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

  /// An amount of money from its smallest unit, such as cents: "$12.00".
  ///
  /// Set [cents] to false to round it to whole units.
  static String money(
    int minorUnits, {
    String symbol = r'$',
    bool cents = true,
  }) {
    final negative = minorUnits < 0;
    final absolute = minorUnits.abs();
    final whole = absolute ~/ 100;
    final remainder = absolute % 100;
    final body = cents
        ? '${_grouped(whole)}.${remainder.toString().padLeft(2, '0')}'
        : _grouped(remainder >= 50 ? whole + 1 : whole);
    return '${negative ? '-' : ''}$symbol$body';
  }

  /// A number with separators: "1,240".
  static String count(int value) =>
      '${value < 0 ? '-' : ''}${_grouped(value.abs())}';

  /// A date: "28 Aug 2026".
  static String date(DateTime d) => '${d.day} ${month(d)} ${d.year}';

  /// A date without the year: "28 Aug".
  static String dayMonth(DateTime d) => '${d.day} ${month(d)}';

  /// A month: "Aug", or "August" with `short: false`.
  static String month(DateTime d, {bool short = true}) {
    final name = _months[d.month - 1];
    return short ? name.substring(0, 3) : name;
  }

  /// A day of the week: "Fri", or "Friday" with `short: false`.
  static String weekday(DateTime d, {bool short = true}) {
    final name = _weekdays[d.weekday - 1];
    return short ? name.substring(0, 3) : name;
  }

  /// A time on a 12-hour or a 24-hour clock, as the device is set: "7:05 AM" or
  /// "07:05".
  static String time(BuildContext context, DateTime d) =>
      clock(d, twentyFourHour: MediaQuery.alwaysUse24HourFormatOf(context));

  /// A time on a 24-hour clock ("07:05"), or on a 12-hour one ("7:05 AM").
  static String clock(DateTime d, {required bool twentyFourHour}) {
    final minute = _two(d.minute);
    if (twentyFourHour) return '${_two(d.hour)}:$minute';
    final hour = d.hour % 12 == 0 ? 12 : d.hour % 12;
    return '$hour:$minute ${d.hour < 12 ? 'AM' : 'PM'}';
  }

  /// A date that sorts as text: "2026-06-02".
  static String isoDate(DateTime d) =>
      '${d.year.toString().padLeft(4, '0')}-${_two(d.month)}-${_two(d.day)}';

  /// A day in relation to [now]: "Today", "Yesterday", "3 days ago", "In 2
  /// days". From a week on, it is the date.
  static String relative(DateTime d, {required DateTime now}) {
    // Calendar days compared as UTC dates: two LOCAL midnights across a
    // daylight-saving change are 23 or 25 hours apart, and `inDays` would
    // floor the short one to zero — tomorrow would read "Today", and the
    // answer would hang on the machine's time zone.
    final days = DateTime.utc(
      d.year,
      d.month,
      d.day,
    ).difference(DateTime.utc(now.year, now.month, now.day)).inDays;
    if (days == 0) return 'Today';
    if (days == -1) return 'Yesterday';
    if (days == 1) return 'Tomorrow';
    if (days < -1 && days > -7) return '${-days} days ago';
    if (days > 1 && days < 7) return 'In $days days';
    return dayMonth(d);
  }

  static String _two(int value) => value.toString().padLeft(2, '0');

  /// A number with separators.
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
