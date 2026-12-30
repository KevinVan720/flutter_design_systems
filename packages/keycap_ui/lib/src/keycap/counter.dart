import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import 'parts/stroke.dart';
import 'theme.dart';

/// A number that moves to its new value, such as a balance or a score. Only the
/// digits that differ change. A screen reader reads only the new value. With
/// Reduce Motion it changes at once.
///
/// ```dart
/// const KeycapCounter(value: 1204)
/// ```
class KeycapCounter extends StatelessWidget {
  /// A counter at [value].
  const KeycapCounter({
    super.key,
    required this.value,
    this.format,
    this.stagger = Duration.zero,
    this.textStyle,
    this.style,
  });

  /// The number.
  final num value;

  /// Writes the number, such as with a unit and in the user's language; null
  /// writes it as Dart does.
  final String Function(num value)? format;

  /// How much later each digit changes than the one before it; zero changes all
  /// at once.
  final Duration stagger;

  /// The style of the digits, over the [DefaultTextStyle].
  final TextStyle? textStyle;

  /// The style; it overrides [KeycapThemeData.counterStyle]. Uses only
  /// `motion`.
  final KeycapStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = KeycapTheme.of(context);
    return RawCounter(
      value: value,
      stagger: stagger,
      format: format,
      style: textStyle,
      motion: style?.motion ?? theme.counterStyle?.motion ?? theme.motion.sheet,
      transitionBuilder: (context, details, isUp, child) => KeycapThumbWheel(
        presence: details.presence,
        isAhead: details.isAhead,
        covered: () => details.covered,
        isUp: isUp,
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
        DiagnosticsProperty<Duration>(
          'stagger',
          stagger,
          defaultValue: Duration.zero,
        ),
      )
      ..add(
        DiagnosticsProperty<TextStyle>(
          'textStyle',
          textStyle,
          defaultValue: null,
        ),
      )
      ..add(
        DiagnosticsProperty<KeycapStyle>('style', style, defaultValue: null),
      );
  }
}
