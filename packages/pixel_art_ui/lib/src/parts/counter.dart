import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../grid/device_box.dart';
import '../grid/grid.dart';
import '../theme/style.dart';
import '../theme/theme.dart';
import 'stepped.dart';

/// A number whose digits move when it changes, such as a balance or a score.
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

  /// Writes the number, with a unit for instance; as Dart writes it when null.
  final String Function(num value)? format;

  /// The text style, over the [DefaultTextStyle].
  final TextStyle? textStyle;

  /// How much later each digit that changes starts than the one before it. With
  /// zero they change together.
  final Duration stagger;

  /// Its style, over [PixelThemeData.counterStyle].
  ///
  /// Uses only `motion`.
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
