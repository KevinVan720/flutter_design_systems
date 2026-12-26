import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import 'shared/settle.dart';
import 'theme.dart';

/// A number that moves to its new value: a balance, a score, the items in a
/// basket. The digits that change sink into the page and the new ones
/// swell up in their places. A screen reader hears the
/// value it lands on alone. Under Reduce Motion it changes in place.
///
/// ```dart
/// const ClayCounter(value: 1204)
/// ```
class ClayCounter extends StatelessWidget {
  /// A counter at [value].
  const ClayCounter({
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

  /// This part's style, over [ClayThemeData.counterStyle].
  ///
  /// Reads only `motion`.
  final ClayStyle? style;

  @override
  Widget build(BuildContext context) => RawCounter(
    value: value,
    format: format,
    style: textStyle,
    motion:
        style?.motion ??
        ClayTheme.of(context).counterStyle?.motion ??
        ClayTheme.of(context).motion.panel,
    transitionBuilder: (context, details, isUp, child) =>
        ClaySettle(presence: details.presence, child: child),
  );

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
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
      ..add(DiagnosticsProperty<num>('value', value))
      ..add(DiagnosticsProperty<ClayStyle>('style', style, defaultValue: null));
  }
}
