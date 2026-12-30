import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import 'shared/settle.dart';
import 'theme.dart';

/// A number that moves to its new value, such as a balance or a score. Only the
/// digits that differ change. A screen reader reads only the new value. With
/// Reduce Motion it changes at once.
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

  /// Writes the number, such as with a unit and in the user's language; null
  /// writes it as Dart does.
  final String Function(num value)? format;

  /// The style of the digits, over the [DefaultTextStyle].
  final TextStyle? textStyle;

  /// The style; it overrides [ClayThemeData.counterStyle]. Uses only `motion`.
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
