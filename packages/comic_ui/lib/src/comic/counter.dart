import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import 'component_themes.dart';
import 'parts/landing.dart';
import 'theme.dart';

/// A number that moves to a new value digit by digit, such as a balance or a
/// score.
///
/// ```dart
/// const ComicCounter(value: 1204)
/// ```
class ComicCounter extends StatelessWidget {
  /// A counter at [value].
  const ComicCounter({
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

  /// The text style, over the [DefaultTextStyle].
  final TextStyle? textStyle;

  /// Its style, over [ComicComponentThemes.counterStyle].
  ///
  /// Uses only `motion`.
  final ComicStyle? style;

  @override
  Widget build(BuildContext context) {
    final t = ComicTheme.of(context);
    return RawCounter(
      value: value,
      stagger: stagger,
      format: format,
      style: textStyle,
      motion:
          style?.motion ??
          t.components.counterStyle.motion ??
          RawMotion.timed(duration: t.motion.move, curve: Curves.linear),
      transitionBuilder: (context, details, isUp, child) => ComicLanding(
        presence: details.presence,
        cutAway: details.isLeaving,
        curve: t.motion.enter,
        from: isUp ? .5 : -.5,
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
        DiagnosticsProperty<ComicStyle>('style', style, defaultValue: null),
      );
  }
}
