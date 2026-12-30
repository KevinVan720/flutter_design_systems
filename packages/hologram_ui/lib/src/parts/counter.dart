import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../theme/theme.dart';
import 'projected.dart';

/// A number whose digits change one by one when [value] changes.
///
/// A screen reader only reads the new value. With Reduce Motion the digits
/// change without movement.
///
/// ```dart
/// const HologramCounter(value: 1204)
/// ```
class HologramCounter extends StatelessWidget {
  /// A counter with this [value].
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

  /// Writes the number, as with a currency; null writes it as Dart does.
  final String Function(num value)? format;

  /// The style of the digits, over the [DefaultTextStyle].
  final TextStyle? textStyle;

  /// How much later each digit changes than the one before it; zero changes
  /// them together.
  final Duration stagger;

  /// Its style, over [HologramThemeData.counterStyle].
  ///
  /// Uses only `motion`.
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
