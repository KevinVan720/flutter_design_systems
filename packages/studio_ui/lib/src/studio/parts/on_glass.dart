import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../theme.dart';

/// Colours for text and icons on a number display, which can be light or dark in both modes. Not exported.
extension StudioOnGlass on StudioColors {
  List<Color> get _glass => [readout, readoutLow];

  /// The accent colour for text on a number display, light or dark enough to be read there.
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

  /// The red of an error on a number display. [ratio] is the contrast it needs: 4.5 for text, 3 for an icon or a bar.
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
