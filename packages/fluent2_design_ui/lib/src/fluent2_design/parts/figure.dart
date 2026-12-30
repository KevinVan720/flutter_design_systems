/// The numbers in charts.
library;

import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

/// [value] in the digits and with the decimal mark of the app's language, with
/// at most one decimal.
String fluent2Figure(BuildContext context, double value) {
  final words = RawWidgetsLocalizations.of(context);
  return value == value.roundToDouble()
      ? words.formatDecimal(value.round())
      : words.formatDecimal(value, fractionDigits: 1);
}
