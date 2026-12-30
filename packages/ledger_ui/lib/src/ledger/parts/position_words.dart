/// Texts such as "Page 2 of 9".
library;

import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

/// A text such as "Page 2 of 9". Only English has the [noun]; another language
/// says "2 of 9".
String ledgerPosition(
  BuildContext context,
  String noun,
  int position,
  int count,
) {
  final digits = RawWidgetsLocalizations.of(context);
  final words = digits.positionLabel(position, count);
  // ui_core's English ("2 of 9") takes Ledger's noun before it.
  return words ==
          '${digits.formatDecimal(position)} of ${digits.formatDecimal(count)}'
      ? '$noun $words'
      : words;
}
