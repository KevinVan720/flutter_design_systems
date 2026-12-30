import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import 'parts/change.dart';
import 'theme.dart';

/// A number that rolls to its new value, such as a total or a score.
///
/// ```dart
/// const CarbonCounter(value: 1204)
/// ```
///
/// {@category Lists and data}
class CarbonCounter extends StatelessWidget {
  /// A counter that shows [value].
  const CarbonCounter({
    super.key,
    required this.value,
    this.format,
    this.textStyle,
    this.style,
  });

  /// The number.
  final num value;

  /// Makes the text for the number, such as with a unit; null shows only the
  /// number.
  final String Function(num value)? format;

  /// The text style, over the [DefaultTextStyle].
  final TextStyle? textStyle;

  /// Its style, over [CarbonThemeData.counterStyle].
  ///
  /// Uses only `motion`.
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
