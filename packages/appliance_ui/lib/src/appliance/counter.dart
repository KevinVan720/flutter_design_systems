import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import 'shared/flap.dart';
import 'theme.dart';

/// A number that shows its change: the digits that change turn over, as on a
/// flip clock. A screen reader reads only the new value, and with Reduce Motion
/// the number changes at once.
///
/// ```dart
/// const ApplianceCounter(value: 1204)
/// ```
class ApplianceCounter extends StatelessWidget {
  /// The number [value].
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

  /// Writes the number, as with a currency; null writes it as Dart does.
  final String Function(num value)? format;

  /// How much later each digit moves than the one before it, from the start;
  /// zero moves all together.
  final Duration stagger;

  /// The text style, over the [DefaultTextStyle].
  final TextStyle? textStyle;

  /// Its style, over [ApplianceThemeData.counterStyle].
  ///
  /// Uses only `motion`.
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
