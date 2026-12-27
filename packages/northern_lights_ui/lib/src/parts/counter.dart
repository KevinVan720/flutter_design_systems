import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../theme/style.dart';
import '../theme/theme.dart';
import 'rise.dart';

/// A number that moves to its new value: a balance, a score, the items in a
/// basket. Only the digits that change move, up when the number grew and down
/// when it fell. A screen reader hears the value it lands on alone. Under
/// Reduce Motion it changes in place.
///
/// ```dart
/// const AuroraCounter(value: 1204)
/// ```
///
/// {@category Display}
class AuroraCounter extends StatelessWidget {
  /// A counter at [value].
  const AuroraCounter({
    super.key,
    required this.value,
    this.format,
    this.textStyle,
    this.style,
  });

  /// The number.
  final num value;

  /// Writes the number, with the reader's marks and a unit; null: as Dart
  /// writes it.
  final String Function(num value)? format;

  /// The digits' style, over the [DefaultTextStyle].
  final TextStyle? textStyle;

  /// How the digits move, over [AuroraThemeData.counterStyle]: only
  /// [RawStyle.motion].
  final AuroraStyle? style;

  @override
  Widget build(BuildContext context) {
    final digits = DefaultTextStyle.of(context).style.merge(textStyle);
    // Less than half a line, so that a digit never reaches the next one.
    final way =
        MediaQuery.textScalerOf(context).scale(digits.fontSize ?? 14) * 0.45;
    return RawCounter(
      value: value,
      format: format,
      style: textStyle,
      motion:
          style?.motion ??
          AuroraTheme.of(context).counterStyle?.motion ??
          auroraChangeMotion,
      transitionBuilder: (context, details, isUp, child) => AuroraRise(
        presence: details.presence,
        rise: details.isLeaving == isUp ? -way : way,
        child: child,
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
        DiagnosticsProperty<AuroraStyle>('style', style, defaultValue: null),
      );
  }
}
