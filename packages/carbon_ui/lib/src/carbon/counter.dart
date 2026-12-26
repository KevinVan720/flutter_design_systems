import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import 'parts/change.dart';
import 'theme.dart';

/// A number that moves to its new value: a balance, a score, the items in a
/// basket. The digits that change roll in their places, from
/// below as it grows and from above as it falls. A screen reader hears the
/// value it lands on alone. Under Reduce Motion it changes in place.
///
/// ```dart
/// const CarbonCounter(value: 1204)
/// ```
///
/// {@category Lists and data}
class CarbonCounter extends StatelessWidget {
  /// A counter at [value].
  const CarbonCounter({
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

  /// This part's style, over [CarbonThemeData.counterStyle].
  ///
  /// Reads only `motion`.
  final CarbonStyle? style;

  @override
  Widget build(BuildContext context) => RawCounter(
    value: value,
    format: format,
    style: textStyle,
    motion:
        style?.motion ??
        context.carbonTheme.counterStyle?.motion ??
        context.carbonTheme.motion.panel,
    transitionBuilder: (context, details, isUp, child) =>
        carbonRoll(details, isUp, child),
  );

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
        DiagnosticsProperty<CarbonStyle>('style', style, defaultValue: null),
      );
  }
}
