import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../primitives/typed.dart';
import '../style.dart';
import '../theme.dart';

/// A number that moves to its new value: a balance, a score, the items in a
/// basket. It counts there through the numbers between, a frame at a
/// time, as a terminal prints a count. A screen reader hears the
/// value it lands on alone. Under Reduce Motion it changes in place.
///
/// ```dart
/// const TermCounter(value: 1204)
/// ```
class TermCounter extends StatelessWidget {
  /// A counter at [value].
  const TermCounter({
    super.key,
    required this.value,
    this.format,
    this.textStyle,
    this.style,
  });

  /// The number.
  final num value;

  /// Writes the number, with the reader's marks and a unit; null: as Dart
  /// writes it.
  final String Function(num value)? format;

  /// The digits' style, over the [DefaultTextStyle].
  final TextStyle? textStyle;

  /// This part's style, over the theme's
  /// [TermComponentThemes.counter].
  ///
  /// Reads only `motion`.
  final TermStyle? style;

  // The frames of one count.
  static const int _frames = 8;

  @override
  Widget build(BuildContext context) {
    final motion =
        style?.motion ??
        TermTheme.of(context).components.counter?.motion ??
        termTypingOf(context);
    final whole = value is int;
    String write(num value) =>
        format?.call(value) ??
        RawWidgetsLocalizations.of(context).formatDecimal(value);
    return Semantics(
      label: write(value),
      excludeSemantics: true,
      child: TweenAnimationBuilder<double>(
        tween: Tween(end: value.toDouble()),
        duration: RawMotion.durationOf(
          motion,
          mode: RawMotionScope.of(context),
        ),
        curve: const _Steps(_frames),
        builder: (context, now, _) => Text(
          write(
            now == value
                ? value
                : whole
                ? now.round()
                : now,
          ),
          style: textStyle,
          softWrap: false,
        ),
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(
        ObjectFlagProperty<String Function(num value)?>.has('format', format),
      )
      ..add(
        DiagnosticsProperty<TextStyle>(
          'textStyle',
          textStyle,
          defaultValue: null,
        ),
      )
      ..add(DiagnosticsProperty<num>('value', value))
      ..add(DiagnosticsProperty<TermStyle>('style', style, defaultValue: null));
  }
}

// A curve in whole steps.
class _Steps extends Curve {
  const _Steps(this.count);

  final int count;

  @override
  double transformInternal(double t) => (t * count).floorToDouble() / count;
}
