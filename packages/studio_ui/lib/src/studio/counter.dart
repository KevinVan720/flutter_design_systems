import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import 'component_themes.dart';
import 'parts/relight.dart';
import 'theme.dart';

/// A number that rolls to its new value, as a balance or a score. A screen
/// reader reads only the new value. With Reduce Motion it changes at once.
///
/// ```dart
/// const StudioCounter(value: 1204)
/// ```
class StudioCounter extends StatelessWidget {
  /// A counter at [value].
  const StudioCounter({
    super.key,
    required this.value,
    this.format,
    this.stagger = Duration.zero,
    this.textStyle,
    this.style,
  });

  /// The number.
  final num value;

  /// Writes the number, as with a unit and in the user's language; null writes
  /// it as Dart does.
  final String Function(num value)? format;

  /// How much later each digit begins than the one before it; zero moves all at
  /// once.
  final Duration stagger;

  /// The style of the digits, over the [DefaultTextStyle].
  final TextStyle? textStyle;

  /// Its style, over [StudioComponentThemes.counter].
  ///
  /// Uses only `motion`.
  final StudioStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = StudioTheme.of(context);
    return RawCounter(
      value: value,
      stagger: stagger,
      format: format,
      style: textStyle,
      motion:
          style?.motion ??
          theme.components.counter?.motion ??
          theme.motion.overlay,
      transitionBuilder: (context, details, isUp, child) => StudioDrum(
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
        DiagnosticsProperty<StudioStyle>('style', style, defaultValue: null),
      );
  }
}
