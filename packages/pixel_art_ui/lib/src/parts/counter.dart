import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../grid/device_box.dart';
import '../grid/grid.dart';
import '../theme/style.dart';
import '../theme/theme.dart';
import 'stepped.dart';

/// A number that moves to its new value: a balance, a score, the items in a
/// basket. Each digit that changes moves on by whole pixels, up for more and
/// down for less, like a score. A screen reader hears the value it lands on
/// alone. Under Reduce Motion it changes in place.
///
/// ```dart
/// const PixelCounter(value: 1204)
/// ```
class PixelCounter extends StatelessWidget {
  /// A counter at [value].
  const PixelCounter({
    super.key,
    required this.value,
    this.format,
    this.textStyle,
    this.stagger = Duration.zero,
    this.style,
  });

  /// The number.
  final num value;

  /// Writes the number, with the reader's marks and a unit; null: as Dart
  /// writes it.
  final String Function(num value)? format;

  /// The digits' style, over the [DefaultTextStyle].
  final TextStyle? textStyle;

  /// How long each digit that changes waits after the one before it, from the
  /// start of the number; zero: all change together.
  final Duration stagger;

  /// This part's style, over [PixelThemeData.counterStyle].
  ///
  /// Reads only `motion`.
  final PixelStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = PixelTheme.of(context);
    return PixelDeviceBox(
      style: textStyle,
      child: RawCounter(
        value: value,
        format: format,
        style: textStyle,
        stagger: stagger,
        motion:
            style?.motion ??
            theme.counterStyle?.motion ??
            theme.motion.travel(5),
        transitionBuilder: (context, details, isUp, child) => Stepped(
          presence: details.presence,
          way: Stepping.roll,
          unit: PixelGrid.of(context).unit,
          goes: details.isLeaving,
          up: isUp,
          child: child,
        ),
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DiagnosticsProperty<num>('value', value))
      ..add(
        ObjectFlagProperty<String Function(num value)?>.has('format', format),
      )
      ..add(
        DiagnosticsProperty<TextStyle>(
          'textStyle',
          textStyle,
          defaultValue: null,
        ),
      )
      ..add(
        DiagnosticsProperty<Duration>(
          'stagger',
          stagger,
          defaultValue: Duration.zero,
        ),
      )
      ..add(
        DiagnosticsProperty<PixelStyle>('style', style, defaultValue: null),
      );
  }
}
