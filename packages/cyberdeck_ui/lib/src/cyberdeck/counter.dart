import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import 'cut.dart';
import 'scan.dart';
import 'theme.dart';

/// A number whose digits move when it changes, such as a balance or a score.
///
/// ```dart
/// const CyberdeckCounter(value: 1204)
/// ```
class CyberdeckCounter extends StatelessWidget {
  /// A counter with the number [value].
  const CyberdeckCounter({
    super.key,
    required this.value,
    this.format,
    this.stagger = Duration.zero,
    this.textStyle,
    this.style,
  });

  /// The number.
  final num value;

  /// Writes the number, for example with a currency; null writes it as Dart
  /// does.
  final String Function(num value)? format;

  /// How long each digit waits after the one before it; zero changes all at
  /// once.
  final Duration stagger;

  /// The style of the digits, over the [DefaultTextStyle].
  final TextStyle? textStyle;

  /// Its style, over [CyberdeckThemeData.counterStyle]. Uses only `motion`.
  final CyberdeckStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = CyberdeckTheme.of(context);
    return RawCounter(
      value: value,
      stagger: stagger,
      format: format,
      style: textStyle,
      motion:
          style?.motion ?? theme.counterStyle?.motion ?? theme.motion.travel,
      transitionBuilder: (context, details, isUp, child) => CyberdeckSweep(
        presence: details.presence,
        isAhead: details.isAhead,
        covered: () => details.covered,
        isUp: isUp,
        color: cyberdeckRailColor(theme.colors),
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
        DiagnosticsProperty<CyberdeckStyle>('style', style, defaultValue: null),
      );
  }
}
