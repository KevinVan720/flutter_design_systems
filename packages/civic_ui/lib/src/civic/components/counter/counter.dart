import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../../parts/change.dart';
import '../../theme.dart';

/// A number whose digits roll when it changes.
///
/// ```dart
/// const CivicCounter(value: 1204)
/// ```
class CivicCounter extends StatelessWidget {
  /// The number [value].
  const CivicCounter({
    super.key,
    required this.value,
    this.format,
    this.textStyle,
    this.style,
  });

  /// The number.
  final num value;

  /// Writes the number, such as with a unit; its `toString` when null.
  final String Function(num value)? format;

  /// The text style, over the [DefaultTextStyle].
  final TextStyle? textStyle;

  /// Its style, over [CivicThemeData.counterStyle].
  ///
  /// Uses only `motion`.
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
