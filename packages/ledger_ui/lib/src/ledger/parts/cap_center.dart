import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../faces.dart';
import '../theme.dart';

/// The height of a capital letter in Ledger's fonts, as a share of the font
/// size.
const Map<String, double> _capHeights = {
  'InterTight': 1490 / 2048,
  'InstrumentSerif': .72,
  'PlexMono': .698,
};

/// The height of a capital letter in [style], as a share of the font size.
///
/// It takes that of the app's fonts in [faces] if they give one.
double ledgerCapHeight(TextStyle? style, [LedgerTypeface? faces]) {
  final family = style?.fontFamily ?? '';
  final bare = family.substring(family.lastIndexOf('/') + 1);
  if (faces != null) {
    for (final face in [faces.sans, faces.serif, faces.mono]) {
      final cap = face.capHeight;
      if (cap != null && face.family != null && face.family == bare) {
        return cap;
      }
    }
  }
  return _capHeights[bare] ?? _capHeights['InterTight']!;
}

/// [label] with its capital letters centred in its height. Use it for one line
/// of text, not for an icon.
Widget ledgerCapCenter(TextStyle? style, Widget label) => Builder(
  builder: (context) => RawCapCenter(
    capHeightFactor: ledgerCapHeight(
      style,
      LedgerTheme.maybeOf(context)?.typeface,
    ),
    child: label,
  ),
);
