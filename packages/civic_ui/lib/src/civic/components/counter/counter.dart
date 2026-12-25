import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../../parts/change.dart';
import '../../theme.dart';

/// A number that moves to its new value: a balance, a score, the items in a
/// basket. The digits that change are replaced in their places,
/// from below as it grows and from above as it falls. A screen reader hears the
/// value it lands on alone. Under Reduce Motion it changes in place.
///
/// ```dart
/// const CivicCounter(value: 1204)
/// ```
class CivicCounter extends StatelessWidget {
  /// A counter at [value].
  const CivicCounter({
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

  /// This part's style, over [CivicThemeData.counterStyle].
  ///
  /// Reads only `motion`.
  final CivicStyle? style;

  @override
  Widget build(BuildContext context) => RawCounter(
    value: value,
    format: format,
    style: textStyle,
    motion:
        style?.motion ??
        context.civicTheme.counterStyle?.motion ??
        context.civicTheme.motion.panel,
    transitionBuilder: (context, details, isUp, child) =>
        civicRoll(details, isUp, child),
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
        DiagnosticsProperty<CivicStyle>('style', style, defaultValue: null),
      );
  }
}
