import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../theme.dart';

/// Words and signs on the glass of a readout window. A display gives its glass a tone
/// of its own in light mode and in dark mode (an LCD's is pale, a fluorescent one's
/// dark), so a colour made for the metal round it may not read there. A dark display is
/// as dark in both modes, and what is lit on it has the same colours. Not exported.
extension StudioOnGlass on StudioColors {
  List<Color> get _glass => [readout, readoutLow];

  /// Lit words: [litLegend] where it reads on the glass. Else the light itself on a dark
  /// glass, and on a pale one the ink of the display's own figures.
  Color get litOnGlass =>
      _glass.every((glass) => RawPalette.contrastRatio(litLegend, glass) >= 4.5)
      ? litLegend
      : litReadout
      ? readoutLit
      : RawPalette.readableTone(
          indicator == const StudioColors.light().indicator
              ? const StudioColors.dark().litLegend
              : indicator,
          on: _glass,
          ratio: 4.5,
        );

  /// A failure's red: at 4.5 for words, at 3 for a sign or a bar.
  Color redOnGlass({double ratio = 3}) => RawPalette.readableTone(
    litReadout
        ? dangerLegend
        : danger == const StudioColors.light().danger
        ? const StudioColors.dark().danger
        : danger,
    on: _glass,
    ratio: ratio,
  );
}
