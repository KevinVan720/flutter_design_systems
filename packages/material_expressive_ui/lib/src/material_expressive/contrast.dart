/// Measures the contrast of colours.
library;

import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import 'color.dart';

/// Measures the contrast of the colours in a scheme.
extension ExpressiveContrast on ExpressiveColorScheme {
  /// The pairs of colours with less contrast than you ask for, by name, each
  /// with its contrast.
  ///
  /// [content] is the least one for text and icons, and [boundary] for borders.
  /// Empty when all pairs have enough.
  ///
  /// ```dart
  /// theme.colors.contrastShortfalls(content: textLevel, boundary: edgeLevel)
  /// ```
  Map<String, double> contrastShortfalls({
    required double content,
    required double boundary,
  }) {
    final shortfalls = <String, double>{};
    void hold(String name, Color foreground, Color background, double floor) {
      final ratio = RawPalette.contrastRatio(foreground, background);
      if (ratio < floor) shortfalls[name] = ratio;
    }

    for (final background in ExpressiveColorRole.values) {
      final color = role(background);
      final onColor = contentColorFor(color);
      if (onColor == null) continue;
      hold('content on ${background.name}', onColor, color, content);
    }
    hold(
      'onSurfaceVariant on surfaceContainerHighest',
      onSurfaceVariant,
      surfaceContainerHighest,
      content,
    );
    hold('outline on surface', outline, surface, boundary);
    return shortfalls;
  }
}
