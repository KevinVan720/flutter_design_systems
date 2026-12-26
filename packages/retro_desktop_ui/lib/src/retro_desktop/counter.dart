import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import 'component_themes.dart';
import 'parts/steps.dart';
import 'theme.dart';

/// A number that moves to its new value: a balance, a score, the items in a
/// basket. Each digit that changes turns over in its cell in whole steps, up as
/// the number grows and down as it falls. A screen reader hears the value it
/// lands on alone. Under Reduce Motion it changes in place.
///
/// ```dart
/// const RetroDesktopCounter(value: 1204)
/// ```
class RetroDesktopCounter extends StatelessWidget {
  /// A counter at [value].
  const RetroDesktopCounter({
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

  /// This part's style, over [RetroDesktopThemeData.counterTheme].
  ///
  /// Reads only `motion`.
  final RetroDesktopStyle? style;

  @override
  Widget build(BuildContext context) {
    final t = RetroDesktopTheme.of(context);
    return RawCounter(
      value: value,
      stagger: stagger,
      format: format,
      style: textStyle,
      motion:
          style?.motion ??
          t.counterTheme.motion ??
          retroDesktopPace(t.motion.move),
      transitionBuilder: (context, details, isUp, child) => RetroDesktopTurn(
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
        DiagnosticsProperty<RetroDesktopStyle>(
          'style',
          style,
          defaultValue: null,
        ),
      );
  }
}
