import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import 'shared/flap.dart';
import 'theme.dart';

/// A number that moves to its new value: a balance, a score, the items in a
/// basket. The digits that change turn over as the flaps of a clock radio do:
/// the upper half of the old one falls, and the lower half of the new one
/// follows it down. A screen reader hears the value it lands on alone. Under
/// Reduce Motion it changes in place.
///
/// ```dart
/// const ApplianceCounter(value: 1204)
/// ```
class ApplianceCounter extends StatelessWidget {
  /// A counter at [value].
  const ApplianceCounter({
    super.key,
    required this.value,
    this.format,
    this.stagger = Duration.zero,
    this.textStyle,
    this.style,
  });

  /// The number.
  final num value;

  /// Writes the number, with the reader's marks and a unit; null: as Dart
  /// writes it.
  final String Function(num value)? format;

  /// How long each digit that changes waits after the one before it, from the
  /// start of the number; zero: all change together. Nothing waits under Reduce
  /// Motion.
  final Duration stagger;

  /// The digits' style, over the [DefaultTextStyle].
  final TextStyle? textStyle;

  /// This part's style, over [ApplianceThemeData.counterStyle].
  ///
  /// Reads only `motion`.
  final ApplianceStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = ApplianceTheme.of(context);
    return RawCounter(
      value: value,
      stagger: stagger,
      format: format,
      style: textStyle,
      motion: style?.motion ?? theme.counterStyle?.motion ?? theme.motion.slide,
      transitionBuilder: (context, details, isUp, child) => ApplianceFlap(
        presence: details.presence,
        isAhead: details.isAhead,
        covered: () => details.covered,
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
        DiagnosticsProperty<ApplianceStyle>('style', style, defaultValue: null),
      );
  }
}
