import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import 'parts/drawn.dart';
import 'theme.dart';

/// A number that moves to its new value, such as a balance or a score. Only the digits that differ change. A screen
/// reader reads only the new value. With Reduce Motion it changes at once.
///
/// ```dart
/// const SketchCounter(value: 1204)
/// ```
///
/// {@category Lists and data}
class SketchCounter extends StatelessWidget {
  /// A counter at [value].
  const SketchCounter({
    super.key,
    required this.value,
    this.format,
    this.textStyle,
    this.stagger = Duration.zero,
    this.style,
  });

  /// The number.
  final num value;

  /// Writes the number, such as with a unit and in the user's language; null writes it as Dart does.
  final String Function(num value)? format;

  /// The style of the digits, over the [DefaultTextStyle].
  final TextStyle? textStyle;

  /// How much later each digit changes than the one before it; zero changes all at once.
  final Duration stagger;

  /// The style; it overrides [SketchThemeData.counterStyle]. Uses only `motion`.
  final SketchStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = SketchTheme.of(context);
    return RawCounter(
      value: value,
      format: format,
      style: textStyle,
      stagger: stagger,
      motion: style?.motion ?? theme.counterStyle?.motion ?? theme.motion.panel,
      transitionBuilder: (context, details, isUp, child) =>
          SketchDrawn.swap(details, child: child),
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
        DiagnosticsProperty<SketchStyle>('style', style, defaultValue: null),
      );
  }
}
