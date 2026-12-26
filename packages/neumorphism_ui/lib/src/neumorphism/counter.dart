import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import 'component_themes.dart';
import 'helpers/coming.dart';
import 'theme.dart';

/// A number that moves to its new value: a balance, a score, the items in a
/// basket. Each digit that changes rolls on as on a wheel, up as the number
/// grows and down as it falls, and fades at the edge of its place. A screen
/// reader hears the value it lands on alone. Under Reduce Motion it changes in
/// place.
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

  /// Writes the number, with the reader's marks and a unit; null: as Dart
  /// writes it.
  final String Function(num value)? format;

  /// The digits' style, over the [DefaultTextStyle].
  final TextStyle? textStyle;

  /// How long each digit that changes waits after the one before it, from the
  /// start of the number; zero: all change together.
  final Duration stagger;

  /// This part's style, over [NeumorphicThemeData.counterStyle].
  ///
  /// Reads only `motion`.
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
