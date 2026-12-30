// The lit words of every preset read in light mode, wherever they are written: on a panel, a display, a key and the metal
// between them.
// ignore_for_file: avoid_relative_lib_imports

import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ui_core/ui_core.dart';

import '../example/lib/presets/presets.dart';

void main() {
  for (final preset in studioPresets) {
    test('the lit words of ${preset.name}, light', () {
      final c = presetTheme(preset, Brightness.light).colors;
      expect({
        for (final MapEntry(key: name, value: ground) in {
          'chassis': c.chassis,
          'panel': c.panel,
          'panelLow': c.panelLow,
          'display': c.display,
          'displayLow': c.displayLow,
          'key': c.key,
          'keyLow': c.keyLow,
        }.entries)
          if (RawPalette.contrastRatio(c.litLegend, ground) case final ratio
              when ratio < 4.5)
            name: ratio.toStringAsFixed(2),
      }, isEmpty);
    });
  }
}
