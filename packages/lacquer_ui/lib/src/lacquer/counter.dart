import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import 'parts/opening.dart';
import 'theme.dart';

/// A number that moves to its new value: a balance, a score, the items in a
/// basket. Each digit that changes closes to the line through its middle and
/// opens again as the new one. A screen reader hears the value it lands on
/// alone. Under Reduce Motion it changes in place.
///
/// ```dart
/// const LacquerCounter(value: 1204)
/// ```
class LacquerCounter extends StatelessWidget {
  /// A counter at [value].
  const LacquerCounter({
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

  /// This part's style, over [LacquerThemeData.counterStyle].
  ///
  /// Reads only `motion`.
  final LacquerStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = LacquerTheme.of(context);
    return RawCounter(
      value: value,
      format: format,
      style: textStyle,
      stagger: stagger,
      motion: style?.motion ?? theme.counterStyle?.motion ?? theme.motion.panel,
      transitionBuilder: (context, details, isUp, child) => LacquerOpening(
        presence: details.presence,
        from: .5,
        axis: Axis.vertical,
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
        DiagnosticsProperty<LacquerStyle>('style', style, defaultValue: null),
      );
  }
}
