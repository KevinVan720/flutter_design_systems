import 'package:flutter/widgets.dart';

import '../theme/colors.dart';
import '../theme/palette.dart';

/// The meaning of a colour, such as that something went well or went wrong.
///
/// {@category Feedback}
enum SpectrumTone {
  /// No special meaning, in grey.
  neutral,

  /// Something to know, in blue.
  informative,

  /// Something good or active, in green.
  positive,

  /// Something that needs attention, in orange.
  notice,

  /// Something that went wrong or can't be undone, in red.
  negative;

  SpectrumRamp _ramp(SpectrumColors c) => switch (this) {
    neutral => c.gray,
    informative => c.informative,
    positive => c.positive,
    notice => c.notice,
    negative => c.negative,
  };

  /// The background of something filled with this colour.
  Color fill(SpectrumColors c) => switch (this) {
    neutral => c.neutral,
    // Orange is only strong enough a few steps up, with black words.
    notice => c.notice[c.isDark ? 900 : 600],
    _ => c.fill(_ramp(c)),
  };

  /// The colour of a text on [fill].
  Color get onFill =>
      this == notice ? const Color(0xFF000000) : const Color(0xFFFFFFFF);

  /// A pale background, for text in the usual colour.
  Color subtle(SpectrumColors c) =>
      this == neutral ? c.gray[c.isDark ? 300 : 100] : c.subtle(_ramp(c));

  /// The border of a box with this meaning.
  Color edge(SpectrumColors c) => switch (this) {
    positive || notice => _ramp(c)[700],
    neutral => c.gray[700],
    _ => _ramp(c)[800],
  };

  /// The colour of a dot or a bar with this meaning.
  Color mark(SpectrumColors c) =>
      this == neutral ? c.gray[c.isDark ? 600 : 500] : c.mark(_ramp(c));
}

/// Whether a text on a background in [hue] is black.
bool spectrumBlackOn(SpectrumHue hue) => switch (hue) {
  SpectrumHue.orange ||
  SpectrumHue.yellow ||
  SpectrumHue.chartreuse ||
  SpectrumHue.celery => true,
  _ => false,
};
