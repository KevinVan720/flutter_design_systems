import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import 'theme.dart';

/// A number that changes to its new value in an animation, such as a balance or
/// a score.
///
/// Each digit that changes pushes the old one out, up when the number grows and
/// down when it falls. A screen reader reads the new number only. With Reduce
/// Motion it changes at once.
///
/// ```dart
/// const BrutalCounter(value: 1204)
/// ```
class BrutalCounter extends StatelessWidget {
  /// A counter that shows [value].
  const BrutalCounter({
    super.key,
    required this.value,
    this.format,
    this.stagger = Duration.zero,
    this.textStyle,
    this.style,
  });

  /// The number.
  final num value;

  /// Writes the number, for example with a unit; null writes it as Dart does.
  final String Function(num value)? format;

  /// How long each digit waits after the one before it; zero changes all
  /// together.
  final Duration stagger;

  /// The text style of the digits, over the [DefaultTextStyle].
  final TextStyle? textStyle;

  /// Its style, over [BrutalThemeData.counterStyle].
  ///
  /// Uses only `motion`.
  final BrutalStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = BrutalTheme.of(context);
    return RawCounter(
      value: value,
      stagger: stagger,
      format: format,
      style: textStyle,
      motion:
          style?.motion ?? theme.counterStyle?.motion ?? theme.motion.overlay,
      transitionBuilder: (context, details, isUp, child) {
        // The new digit comes from the side the old one doesn't leave by.
        final way = details.isAhead == isUp ? 1.0 : -1.0;
        return ClipRect(
          child: AnimatedBuilder(
            animation: details.presence,
            child: child,
            builder: (context, child) => FractionalTranslation(
              translation: Offset(0, way * (1 - details.presence.value)),
              child: child,
            ),
          ),
        );
      },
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
        DiagnosticsProperty<BrutalStyle>('style', style, defaultValue: null),
      );
  }
}
