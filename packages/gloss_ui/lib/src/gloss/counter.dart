import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import 'parts/settle.dart';
import 'theme.dart';

/// A number whose digits move when it changes: a balance, a score, the items in
/// a basket. A screen reader reads only the final value. With Reduce Motion on,
/// it changes at once.
///
/// ```dart
/// const GlossCounter(value: 1204)
/// ```
class GlossCounter extends StatelessWidget {
  /// A counter at [value].
  const GlossCounter({
    super.key,
    required this.value,
    this.format,
    this.stagger = Duration.zero,
    this.textStyle,
    this.style,
  });

  /// The number.
  final num value;

  /// Writes the number, with a unit for instance; as Dart writes it when null.
  final String Function(num value)? format;

  /// How much later each changed digit starts than the one before; zero moves
  /// them together.
  final Duration stagger;

  /// The style of the digits, over the [DefaultTextStyle].
  final TextStyle? textStyle;

  /// Its style, over [GlossThemeData.counterStyle].
  ///
  /// Uses only `motion`.
  final GlossStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = GlossTheme.of(context);
    return RawCounter(
      value: value,
      stagger: stagger,
      format: format,
      style: textStyle,
      motion: style?.motion ?? theme.counterStyle?.motion ?? theme.motion.panel,
      transitionBuilder: (context, details, isUp, child) => GlossSliding(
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
        DiagnosticsProperty<GlossStyle>('style', style, defaultValue: null),
      );
  }
}
