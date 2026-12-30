/// Numbers with the digits of the app's language.
library;

import 'package:ui_core/ui_core.dart';

/// [value] with the digits of [l], with zeros before it up to [width] digits.
String termDigits(RawWidgetsLocalizations l, int value, {int width = 1}) {
  final zero = l.formatDecimal(0).runes.first;
  final ascii = value.abs().toString().padLeft(width, '0');
  final digits = zero == 0x30
      ? ascii
      : String.fromCharCodes(ascii.codeUnits.map((c) => c - 0x30 + zero));
  return value < 0 ? '-$digits' : digits;
}

/// [text] with the digits 0 to 9 in place of those of [l].
String termAsciiDigits(RawWidgetsLocalizations l, String text) {
  final zero = l.formatDecimal(0).runes.first;
  if (zero == 0x30) return text;
  return String.fromCharCodes(
    text.runes.map((r) => r >= zero && r <= zero + 9 ? r - zero + 0x30 : r),
  );
}

/// The digits that can be typed in [l], for a filter.
String termDigitClass(RawWidgetsLocalizations l) {
  final zero = l.formatDecimal(0).runes.first;
  return zero == 0x30
      ? '0-9'
      : '0-9${String.fromCharCode(zero)}-${String.fromCharCode(zero + 9)}';
}
