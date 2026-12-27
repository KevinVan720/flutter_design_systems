import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

/// How large everything is drawn: once for a pointer, a quarter larger for a
/// finger. Spectrum asks what a device is mainly used with, not how wide its
/// window is.
///
/// {@category Theme}
enum SpectrumScale {
  /// For a mouse or a trackpad: a button 32 high, words of 14.
  medium(1, 14),

  /// For a finger: a button 40 high, words of 17.
  large(1.25, 17);

  const SpectrumScale(this.factor, this.fontSize);

  /// How much larger a size of 1 is drawn.
  final double factor;

  /// The size of a control's words, from which all others follow.
  final double fontSize;

  /// The scale a window gets when a theme names none: [large] on Android, iOS
  /// and Fuchsia, [medium] on desktops, in a browser too.
  static SpectrumScale of(BuildContext context) =>
      RawTapTargets.of(context).inputOn(RawPlatformScope.of(context)) ==
          RawInput.touch
      ? large
      : medium;
}

/// The five sizes of a control.
///
/// {@category Theme}
enum SpectrumSize {
  /// Extra small, 20 high for a pointer: tools in a dense panel.
  xs(20, 14, -2),

  /// Small, 24 high.
  s(24, 14, -1),

  /// Medium, 32 high: the usual one.
  m(32, 16, 0),

  /// Large, 40 high.
  l(40, 18, 1),

  /// Extra large, 48 high.
  xl(48, 20, 2);

  const SpectrumSize(this.height, this.box, this.step);

  /// How high a button or a field of this size is, before the
  /// [SpectrumScale].
  final double height;

  /// How large the box of a check box of this size is, before the
  /// [SpectrumScale].
  final double box;

  /// How many steps its words are larger than the usual ones, each by an
  /// eighth.
  final int step;

  /// The next smaller size.
  SpectrumSize get smaller => values[index == 0 ? 0 : index - 1];
}
