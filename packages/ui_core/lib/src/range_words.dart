import 'package:flutter/widgets.dart';

import 'localizations.dart' show RawWidgetsLocalizations;

/// The text of a range, such as two dates, for a field.
///
/// At a text size of 150 % a range needs two lines on a phone. The first line
/// ends after the dash, not inside a date. Let the text have as many lines as it
/// needs ([Text.maxLines]).
///
/// Above 250 % one date can be wider than the field, so a line can end at any
/// space. For a screen reader use [RawWidgetsLocalizations.chartRangeLabel].
///
/// ```dart
/// Text(
///   rangeWords(
///     context,
///     words.formatMediumDate(range.start),
///     words.formatMediumDate(range.end!),
///   ),
/// )
/// ```
///
/// {@category Localization}
String rangeWords(BuildContext context, String start, String end) {
  final size = MediaQuery.textScalerOf(context).scale(10) / 10;
  return size < 1.5 || size > 2.5
      ? '$start – $end'
      : '${_unbroken(start)} – ${_unbroken(end)}';
}

// [words] in one piece: with spaces that keep them together, and a word joiner
// beside each sign of Chinese, Japanese and Korean.
String _unbroken(String words) {
  final out = StringBuffer();
  int? last;
  for (final sign in words.runes) {
    if (last != null && (_endsLines(last) || _endsLines(sign))) {
      out.writeCharCode(0x2060);
    }
    out.writeCharCode(sign == 0x20 ? 0xa0 : sign);
    last = sign;
  }
  return out.toString();
}

// Whether a line may end beside [sign] with no space there, as it may beside the
// signs of Chinese, Japanese and Korean, of half and full width too.
bool _endsLines(int sign) =>
    sign >= 0x2e80 && sign <= 0x9fff ||
    sign >= 0xac00 && sign <= 0xd7af ||
    sign >= 0xf900 && sign <= 0xfaff ||
    sign >= 0xff00 && sign <= 0xffef ||
    sign >= 0x20000 && sign <= 0x3ffff;
