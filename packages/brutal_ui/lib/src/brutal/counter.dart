import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import 'theme.dart';

/// A number that moves to its new value: a balance, a score, the items in a
/// basket. Each digit that changes pushes the old one out of its cell, up as
/// the number grows and down as it falls, cut hard at the edge. A screen reader
/// hears the value it lands on alone. Under Reduce Motion it changes in place.
///
/// ```dart
/// const BrutalCounter(value: 1204)
/// ```
class BrutalCounter extends StatelessWidget {
  /// A counter at [value].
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

  /// Writes the number, with the reader's marks and a unit; null: as Dart
  /// writes it.
  final String Function(num value)? format;

  /// How long each digit that changes waits after the one before it, from the
  /// start of the number; zero: all change together. Nothing waits under Reduce
  /// Motion.
  final Duration stagger;

  /// The digits' style, over the [DefaultTextStyle].
  final TextStyle? textStyle;

  /// This part's style, over [BrutalThemeData.counterStyle].
  ///
  /// Reads only `motion`.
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
