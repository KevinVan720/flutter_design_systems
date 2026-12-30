import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import 'component_themes.dart';
import 'helpers/coming.dart';
import 'theme.dart';

/// A number that moves to its new value, such as a balance or a score. Only the
/// digits that differ change. A screen reader reads only the new value. With
/// Reduce Motion it changes at once.
///
/// ```dart
/// const NeumorphicCounter(value: 1204)
/// ```
class NeumorphicCounter extends StatelessWidget {
  /// A counter at [value].
  const NeumorphicCounter({
    super.key,
    required this.value,
    this.format,
    this.textStyle,
    this.stagger = Duration.zero,
    this.style,
  });

  /// The number.
  final num value;

  /// Writes the number, such as with a unit and in the user's language; null
  /// writes it as Dart does.
  final String Function(num value)? format;

  /// The style of the digits, over the [DefaultTextStyle].
  final TextStyle? textStyle;

  /// How much later each digit changes than the one before it; zero changes all
  /// at once.
  final Duration stagger;

  /// The style; it overrides [NeumorphicThemeData.counterStyle]. Uses only
  /// `motion`.
  final NeumorphicStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = NeumorphicTheme.of(context);
    return RawCounter(
      value: value,
      format: format,
      style: textStyle,
      stagger: stagger,
      motion:
          style?.motion ??
          theme.counterStyle?.motion ??
          RawMotion.timed(
            duration: theme.motion.travel,
            curve: theme.motion.standard,
          ),
      transitionBuilder: (context, details, isUp, child) => NeumorphicComing(
        presence: details.presence,
        from: 0,
        shift: details.isAhead == isUp ? .7 : -.7,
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
        DiagnosticsProperty<Duration>(
          'stagger',
          stagger,
          defaultValue: Duration.zero,
        ),
      )
      ..add(
        DiagnosticsProperty<NeumorphicStyle>(
          'style',
          style,
          defaultValue: null,
        ),
      );
  }
}
