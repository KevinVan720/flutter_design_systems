import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../component_themes.dart';
import '../helpers/timed.dart';
import '../theme.dart';

/// A number that MOVES: the screen's one live quantity — a streak, a total,
/// a count kept today — rolls to its new value instead of swapping glyphs.
///
/// Minimal's roll is an odometer's: only the characters that changed
/// move, each sliding out and its successor in (upward when the value grew,
/// downward when it fell) inside its own clipped slot, in
/// [MinimalMotion.base] (120 ms, a control's budget, not a page push's) with
/// no overshoot. Characters are aligned from the end, so units stay put
/// while a new leading digit rolls in. The characters keep their printed
/// order, left to right, in either reading direction: a figure reads the
/// same in every language. It reads best in a mono style (every figure the
/// same width), which is why [style] defaults to [MinimalThemeData.figure].
///
/// It is a ONE-SHOT per value change, never a loop, and it lands on exactly
/// the value it was given; a value that changes on the way turns the roll
/// round where it is. Under Reduce Motion (Android's, iOS's or the web's) it
/// swaps.
/// [format] renders the value (`12d`, `€1,284`); it announces as printed.
///
/// ```dart
/// MinimalCounter(streak, textStyle: t.giant, format: (v) => '${v}d')
/// ```
class MinimalCounter extends StatelessWidget {
  /// [value] in mono figures.
  const MinimalCounter(
    this.value, {
    super.key,
    this.textStyle,
    this.format,
    this.style,
  });

  /// The count.
  final int value;

  /// The type the number prints in; null takes the style's `textStyle` over
  /// [MinimalThemeData.figure].
  final TextStyle? textStyle;

  /// The counter's style, over `components.counter`: `foreground` the
  /// figure's colour and `textStyle` its type (under [textStyle]). It draws
  /// only the figure: `fill`, `edge`, `side`, `shape`, `borderRadius`,
  /// `corners`, `padding`, `minimumSize`, `maximumSize`, `fixedSize`,
  /// `shadows`, `depth`, `iconColor` and `iconSize` do not apply.
  final MinimalStyle? style;

  /// How the value is rendered; plain digits when omitted.
  final String Function(int)? format;

  @override
  Widget build(BuildContext context) {
    final t = context.minimalTheme;
    final so = RawStyleOf([style, t.components.counter], const {});
    final layered = so.textStyle;
    final own =
        textStyle ?? (layered == null ? t.figure : t.figure.merge(layered));
    final ink = so.foregroundColor;
    final format = this.format;
    return FittedBox(
      fit: BoxFit.scaleDown,
      alignment: AlignmentDirectional.centerStart,
      child: RawCounter(
        value: value,
        format: format == null ? null : (value) => format(value as int),
        style: ink == null ? own : own.c(ink),
        motion: RawMotionPolicy.of(context).reduceMotion
            ? RawMotion.none
            : so.motion ?? minimalTimed(t, t.motion.base),
        // The old character out of its slot, the new one in behind it: from
        // below as the value grows, from above as it falls.
        transitionBuilder: (context, details, isUp, child) {
          final from = isUp == details.isLeaving ? -1.0 : 1.0;
          return ClipRect(
            child: AnimatedBuilder(
              animation: details.presence,
              child: child,
              builder: (context, child) => FractionalTranslation(
                translation: Offset(0, from * (1 - details.presence.value)),
                child: child,
              ),
            ),
          );
        },
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(IntProperty('value', value))
      ..add(
        DiagnosticsProperty<TextStyle>(
          'textStyle',
          textStyle,
          defaultValue: null,
        ),
      )
      ..add(
        DiagnosticsProperty<MinimalStyle>('style', style, defaultValue: null),
      )
      ..add(ObjectFlagProperty<String Function(int)>.has('format', format));
  }
}
