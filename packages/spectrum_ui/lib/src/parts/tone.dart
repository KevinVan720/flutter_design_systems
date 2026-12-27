import 'package:flutter/widgets.dart';

import '../theme/colors.dart';
import '../theme/palette.dart';

/// What a colour says: how something went, or what it asks for.
///
/// {@category Feedback}
enum SpectrumTone {
  /// Nothing in particular; grey.
  neutral,

  /// Something to know; blue.
  informative,

  /// It went well, or is on; green.
  positive,

  /// It needs a look; orange.
  notice,

  /// It went wrong, or cannot be undone; red.
  negative;

  SpectrumRamp _ramp(SpectrumColors c) => switch (this) {
    neutral => c.gray,
    informative => c.informative,
    positive => c.positive,
    notice => c.notice,
    negative => c.negative,
  };

  /// What fills a piece that says this.
  Color fill(SpectrumColors c) => switch (this) {
    neutral => c.neutral,
    // Orange is only strong enough a few steps up, with black words.
    notice => c.notice[c.isDark ? 900 : 600],
    _ => c.fill(_ramp(c)),
  };

  /// The words on [fill].
  Color get onFill =>
      this == notice ? const Color(0xFF000000) : const Color(0xFFFFFFFF);

  /// A pale ground that says this, for words in the page's own colour.
  Color subtle(SpectrumColors c) =>
      this == neutral ? c.gray[c.isDark ? 300 : 100] : c.subtle(_ramp(c));

  /// The colour of the edge round a box that says this.
  Color edge(SpectrumColors c) => switch (this) {
    positive || notice => _ramp(c)[700],
    neutral => c.gray[700],
    _ => _ramp(c)[800],
  };

  /// The colour of a dot, a bar or an edge that says this.
  Color mark(SpectrumColors c) =>
      this == neutral ? c.gray[c.isDark ? 600 : 500] : c.mark(_ramp(c));
}

/// Whether the words on a piece filled with [hue] are black. Not exported.
bool spectrumBlackOn(SpectrumHue hue) => switch (hue) {
  SpectrumHue.orange ||
  SpectrumHue.yellow ||
  SpectrumHue.chartreuse ||
  SpectrumHue.celery => true,
  _ => false,
};
