import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import 'component_themes.dart';
import 'parts/steps.dart';
import 'theme.dart';

/// A number whose digits move when it changes, such as a balance or a score.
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

  /// Writes the number, such as with a unit; null writes it as Dart does.
  final String Function(num value)? format;

  /// How much later each digit starts than the one before it.
  final Duration stagger;

  /// The style of the digits, over the text around it.
  final TextStyle? textStyle;

  /// Its style, over [RetroDesktopThemeData.counterTheme]. Uses only `motion`.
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
