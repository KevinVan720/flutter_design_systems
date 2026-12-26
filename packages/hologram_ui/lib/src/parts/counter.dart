import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../theme/theme.dart';
import 'projected.dart';

/// A number that moves to its new value: a balance, a score, the items in a
/// basket. Each digit that changes parts into its lines of light, and the new
/// one comes together between them. A screen reader hears the value it lands on
/// alone. Under Reduce Motion it changes in place.
///
/// ```dart
/// const HologramCounter(value: 1204)
/// ```
class HologramCounter extends StatelessWidget {
  /// A counter at [value].
  const HologramCounter({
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

  /// This part's style, over [HologramThemeData.counterStyle].
  ///
  /// Reads only `motion`.
  final RawStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = HologramTheme.of(context);
    return RawCounter(
      value: value,
      format: format,
      style: textStyle,
      stagger: stagger,
      motion:
          style?.motion ?? theme.counterStyle?.motion ?? theme.motion.travel,
      transitionBuilder: (context, details, isUp, child) => Projected(
        presence: details.presence,
        comes: !details.isLeaving,
        pitch: theme.effects.raster == 0 ? 0 : theme.effects.pitch,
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
      ..add(DiagnosticsProperty<RawStyle>('style', style, defaultValue: null));
  }
}
