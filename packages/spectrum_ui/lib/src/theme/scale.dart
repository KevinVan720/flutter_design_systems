import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

/// The size of all components: normal for a mouse, a quarter larger for touch.
/// It depends on the device, not on the width of the window.
///
/// {@category Theme}
enum SpectrumScale {
  /// For a mouse or a trackpad: a button is 32 tall and its text 14.
  medium(1, 14),

  /// For touch: a button is 40 tall and its text 17.
  large(1.25, 17);

  const SpectrumScale(this.factor, this.fontSize);

  /// What a size is multiplied by.
  final double factor;

  /// The text size of a medium control.
  final double fontSize;

  /// The scale for the device of [context]: [large] on Android, iOS and
  /// Fuchsia, also in a browser, and [medium] on a desktop.
  static SpectrumScale of(BuildContext context) =>
      RawTapTargets.of(context).inputOn(RawPlatformScope.of(context)) ==
          RawInput.touch
      ? large
      : medium;
}

/// The size of a control.
///
/// {@category Theme}
enum SpectrumSize {
  /// Extra small, 20 tall.
  xs(20, 14, -2),

  /// Small, 24 tall.
  s(24, 14, -1),

  /// Medium, 32 tall, the default.
  m(32, 16, 0),

  /// Large, 40 tall.
  l(40, 18, 1),

  /// Extra large, 48 tall.
  xl(48, 20, 2);

  const SpectrumSize(this.height, this.box, this.step);

  /// The height of a button or a field, before [SpectrumScale].
  final double height;

  /// The size of a checkbox, before [SpectrumScale].
  final double box;

  /// How many steps its text is larger than the medium one.
  final int step;

  /// The next smaller size; for the smallest, itself.
  SpectrumSize get smaller => values[index == 0 ? 0 : index - 1];
}
