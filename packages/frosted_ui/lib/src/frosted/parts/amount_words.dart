// An amount in the shapes FrostedFormat writes, in the reader's digits: the look keeps its dollar sign in front and
// its cents behind in every language, with the reader's figures, grouping and decimal sign.
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart' show RawWidgetsLocalizations;

import '../format.dart';

/// The sign, the dollars, the decimal separator and the cents of an amount, in
/// the digits of the reader's language. Without [cents] it is rounded to
/// dollars. For Frosted's own components.
({String sign, String whole, String decimal, String cents}) frostedAmountParts(
  BuildContext context,
  num amount, {
  bool cents = true,
  bool sign = false,
}) {
  final words = RawWidgetsLocalizations.of(context);
  final minor = (amount.abs() * 100).round();
  final zero = words.formatDecimal(0);
  final tenth = words.formatDecimal(.5, fractionDigits: 1);
  return (
    sign: FrostedFormat.moneyParts(amount, sign: sign).sign,
    whole: words.formatDecimal(
      cents ? minor ~/ 100 : FrostedFormat.wholeDollars(amount),
    ),
    decimal: tenth.substring(zero.length, tenth.length - zero.length),
    cents: words.formatDecimal(minor % 100).padLeft(2, zero),
  );
}

/// An amount as one text, in the digits of the reader's language. For Frosted's
/// own components.
String frostedAmountText(
  BuildContext context,
  num amount, {
  bool cents = true,
  bool sign = false,
}) {
  final parts = frostedAmountParts(context, amount, cents: cents, sign: sign);
  final lead = '${parts.sign}\$${parts.whole}';
  return cents ? '$lead${parts.decimal}${parts.cents}' : lead;
}
