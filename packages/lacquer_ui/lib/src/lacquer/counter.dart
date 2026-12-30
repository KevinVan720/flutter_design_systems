import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import 'parts/opening.dart';
import 'theme.dart';

/// A number that animates when it changes, such as a balance or a score.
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

  /// Writes the number, with a unit for instance; as Dart writes it when null.
  final String Function(num value)? format;

  /// The text style, over the [DefaultTextStyle].
  final TextStyle? textStyle;

  /// How much later each digit that changes starts than the one before it. With
  /// zero they change together.
  final Duration stagger;

  /// Its style, over [LacquerThemeData.counterStyle].
  ///
  /// Uses only `motion`.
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
