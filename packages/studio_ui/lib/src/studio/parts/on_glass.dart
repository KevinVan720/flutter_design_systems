import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../theme.dart';

/// Words and signs on the glass of a readout window. A display gives its glass a tone
/// of its own in light mode and in dark mode (an LCD's is pale, a fluorescent one's
/// dark), so a colour made for the metal round it may not read there. Not exported.
extension StudioOnGlass on StudioColors {
  /// Lit words: [litLegend] where it reads on the glass, else the ink of the display's
  /// own figures, which is dark on an LCD.
  Color get litOnGlass =>
      [
        readout,
        readoutLow,
      ].every((glass) => RawPalette.contrastRatio(litLegend, glass) >= 4.5)
      ? litLegend
      : readoutLit;

  /// [red], a failure's, deepened on pale glass and lifted on dark glass until it reads
  /// there: at 4.5 for words, at 3 for a sign or a bar.
  Color redOnGlass(Color red, {double ratio = 3}) =>
      RawPalette.readableTone(red, on: [readout, readoutLow], ratio: ratio);
}
