import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/rendering.dart' show OverflowBoxFit;
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../surface/face.dart';
import '../surface/surface.dart';
import '../theme/style.dart';
import '../theme/theme.dart';
import 'common.dart';

// Fades [child] out towards both sides, by [length] at each, of which the share
// [empty] shows nothing.
class _Faded extends StatelessWidget {
  const _Faded({
    required this.length,
    required this.empty,
    required this.child,
  });

  final double Function(double whole) length;
  final double empty;
  final Widget child;

  @override
  Widget build(BuildContext context) => ShaderMask(
    blendMode: BlendMode.dstIn,
    shaderCallback: (rect) {
      final whole = rect.width;
      final share = whole <= 0 ? 0.0 : (length(whole) / whole).clamp(0.0, 0.5);
      const full = Color(0xFF000000);
      const clear = Color(0x00000000);
      return RawLinearGradient(
        colors: const [clear, clear, full, full, clear, clear],
        stops: [0, share * empty, share, 1 - share, 1 - share * empty, 1],
      ).createShader(rect);
    },
    child: child,
  );
}

/// Sets a value by moving a ruler under a mark, such as a weight.
///
/// When people need an exact number, use an [AntInputNumber].
///
/// ```dart
/// AntRulerPicker(
///   value: weight,
///   min: 40,
///   max: 140,
///   step: 0.5,
///   semanticLabel: 'Weight',
///   onChanged: (next) => setState(() => weight = next),
/// )
/// ```
///
/// {@category Inputs}
class AntRulerPicker extends StatelessWidget {
  /// A ruler at [value].
  const AntRulerPicker({
    super.key,
    required this.value,
    required this.onChanged,
    this.min = 0,
    this.max = 100,
    this.step = 1,
    this.majorEvery = 10,
    this.format,
    this.semanticLabel,
    this.onChangeStart,
    this.onChangeEnd,
    this.focusNode,
    this.autofocus = false,
    this.style,
  });

  /// The value, between [min] and [max].
  final double value;

  /// Called with the new value while it changes; null disables it.
  final ValueChanged<double>? onChanged;

  /// The lowest value.
  final double min;

  /// The highest value.
  final double max;

  /// How much one step changes the value.
  final double step;

  /// How many steps are between two numbers on the ruler.
  final int majorEvery;

  /// Writes a value, such as "62.5 kg", also for a screen reader; the number
  /// when null.
  final String Function(double value, RawWidgetsLocalizations localizations)?
  format;

  /// The name for a screen reader.
  final String? semanticLabel;

  /// Called with the value when the user starts to change it.
  final ValueChanged<double>? onChangeStart;

  /// Called with the value when the user is done.
  final ValueChanged<double>? onChangeEnd;

  /// The focus node; null creates one.
  final FocusNode? focusNode;

  /// Whether it takes the focus when it first appears.
  final bool autofocus;

  /// Its style, over [AntThemeData.valuePickerStyle]. `iconColor` is for the
  /// line in the middle.
  ///
  /// Doesn't use `iconSize`, `padding`, `minimumSize` and `mouseCursor`.
  final AntStyle? style;

  @override
  Widget build(BuildContext context) {
    final layers = [style, AntTheme.of(context).valuePickerStyle];
    final rest = AntPart(context, layers, {
      if (onChanged == null) WidgetState.disabled,
    });
    final c = rest.colors;
    final figures = rest.type.small.copyWith(
      color: rest.ink(c.textTertiary),
      fontFeatures: const [FontFeature.tabularFigures()],
    );
    final height =
        36 +
        MediaQuery.textScalerOf(context).scale(figures.fontSize!) *
            figures.height!;
    return RawRulerPicker(
      value: value,
      onChanged: onChanged,
      min: min,
      max: max,
      step: step,
      majorEvery: majorEvery,
      spacing: 10,
      format: format,
      semanticLabel: semanticLabel,
      onChangeStart: onChangeStart,
      onChangeEnd: onChangeEnd,
      focusNode: focusNode,
      autofocus: autofocus,
      tickBuilder: (context, tick) => SizedBox(
        height: height,
        child: Column(
          children: [
            const SizedBox(height: 9),
            SizedBox(
              width: 1,
              height: tick.isMajor ? 20 : 10,
              child: ColoredBox(
                color: rest.isDisabled || !tick.isMajor
                    ? c.border
                    : c.textTertiary,
              ),
            ),
            if (tick.isMajor) ...[
              const SizedBox(height: 5),
              OverflowBox(
                maxWidth: double.infinity,
                fit: OverflowBoxFit.deferToChild,
                child: Text(tick.label, style: figures, maxLines: 1),
              ),
            ],
          ],
        ),
      ),
      builder: (context, details, scale) => Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            details.label,
            style: rest.text(
              rest.type.heading3.copyWith(
                fontFeatures: const [FontFeature.tabularFigures()],
              ),
              rest.ink(rest.inkOwn),
            ),
          ),
          const SizedBox(height: 10),
          _strip(
            AntPart(context, layers, {
              ...details.states,
              if (onChanged == null) WidgetState.disabled,
            }),
            scale,
            height,
          ),
        ],
      ),
    );
  }

  Widget _strip(AntPart part, Widget scale, double height) {
    final c = part.colors;
    return AntSurface(
      face: part.face(
        AntFace(
          fill: c.container.withValues(alpha: 0),
          radius: part.corners.base,
          focus: part.isFocused,
        ),
      ),
      child: SizedBox(
        height: height,
        child: Stack(
          children: [
            Positioned.fill(
              child: _Faded(
                length: (whole) => math.min(80, whole / 4),
                // No figure is seen cut in two at the ends.
                empty: 0.3,
                child: scale,
              ),
            ),
            Align(
              alignment: Alignment.topCenter,
              child: IgnorePointer(
                child: Padding(
                  padding: const EdgeInsets.only(top: 5),
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      color: part.isDisabled
                          ? c.textQuaternary
                          : part.look.iconColor ?? c.primary.base,
                      borderRadius: BorderRadius.circular(1),
                    ),
                    child: const SizedBox(width: 2, height: 32),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DoubleProperty('value', value))
      ..add(StringProperty('semanticLabel', semanticLabel, defaultValue: null))
      ..add(DiagnosticsProperty<AntStyle>('style', style, defaultValue: null));
  }
}

/// A round slider with its value in the middle, such as for a temperature.
///
/// When people need an exact number, use an [AntInputNumber].
///
/// ```dart
/// AntDialPicker(
///   value: warmth,
///   min: 16,
///   max: 28,
///   step: 0.5,
///   semanticLabel: 'Warmth',
///   format: (value, words) => '${value.toStringAsFixed(1)}°',
///   onChanged: (next) => setState(() => warmth = next),
/// )
/// ```
///
/// {@category Inputs}
class AntDialPicker extends StatelessWidget {
  /// A dial at [value].
  const AntDialPicker({
    super.key,
    required this.value,
    required this.onChanged,
    this.min = 0,
    this.max = 100,
    this.step = 1,
    this.tickCount = 11,
    this.size = 160,
    this.format,
    this.semanticLabel,
    this.onChangeStart,
    this.onChangeEnd,
    this.focusNode,
    this.autofocus = false,
    this.style,
  });

  /// The value, between [min] and [max].
  final double value;

  /// Called with the new value while it changes; null disables it.
  final ValueChanged<double>? onChanged;

  /// The lowest value.
  final double min;

  /// The highest value.
  final double max;

  /// How much one step changes the value.
  final double step;

  /// The number of marks inside the ring; 0 for none.
  final int tickCount;

  /// The width and height.
  final double size;

  /// Writes a value, such as "21.5°", also for a screen reader; the number when
  /// null.
  final String Function(double value, RawWidgetsLocalizations localizations)?
  format;

  /// The name for a screen reader.
  final String? semanticLabel;

  /// Called with the value when the user starts to change it.
  final ValueChanged<double>? onChangeStart;

  /// Called with the value when the user is done.
  final ValueChanged<double>? onChangeEnd;

  /// The focus node; null creates one.
  final FocusNode? focusNode;

  /// Whether it takes the focus when it first appears.
  final bool autofocus;

  /// Its style, over [AntThemeData.valuePickerStyle]. `iconColor` is for the
  /// filled part of the ring.
  ///
  /// Doesn't use `iconSize`, `padding`, `minimumSize` and `mouseCursor`.
  final AntStyle? style;

  @override
  Widget build(BuildContext context) {
    final layers = [style, AntTheme.of(context).valuePickerStyle];
    return RawDialPicker(
      value: value,
      onChanged: onChanged,
      min: min,
      max: max,
      step: step,
      tickCount: tickCount,
      format: format,
      semanticLabel: semanticLabel,
      onChangeStart: onChangeStart,
      onChangeEnd: onChangeEnd,
      focusNode: focusNode,
      autofocus: autofocus,
      builder: (context, details) => _dial(
        AntPart(context, layers, {
          ...details.states,
          if (onChanged == null) WidgetState.disabled,
        }),
        MediaQuery.textScalerOf(context).clamp(maxScaleFactor: 1.3),
        details,
      ),
    );
  }

  Widget _dial(AntPart part, TextScaler scaler, RawDialDetails details) {
    final c = part.colors;
    final off = part.isDisabled;
    return SizedBox.square(
      dimension: size,
      child: AntSurface(
        face: part.face(
          AntFace(
            fill: c.container.withValues(alpha: 0),
            radius: double.infinity,
            focus: part.isFocused,
          ),
        ),
        child: Stack(
          children: [
            Positioned.fill(
              child: CustomPaint(
                painter: _DialPainter(
                  start: details.startAngle,
                  sweep: details.sweepAngle,
                  at: details.valueAngle,
                  marks: details.ticks.length,
                  rest: c.fillSecondary,
                  tick: c.fill,
                  value: off ? c.fill : part.look.iconColor ?? c.primary.base,
                  knob: c.elevated,
                  edge: part.isHovered || part.isPressed || part.isFocused,
                ),
              ),
            ),
            Center(
              child: SizedBox(
                width: size * 0.46,
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    details.label,
                    maxLines: 1,
                    softWrap: false,
                    overflow: TextOverflow.visible,
                    textScaler: scaler,
                    style: part.text(
                      part.type.heading3.copyWith(
                        fontSize: size * 0.16,
                        height: 1.2,
                        fontFeatures: const [FontFeature.tabularFigures()],
                      ),
                      part.ink(part.inkOwn),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DoubleProperty('value', value))
      ..add(StringProperty('semanticLabel', semanticLabel, defaultValue: null))
      ..add(DiagnosticsProperty<AntStyle>('style', style, defaultValue: null));
  }
}

// A ring, blue as far as the value, with the handle on it and small marks
// inside.
class _DialPainter extends CustomPainter {
  const _DialPainter({
    required this.start,
    required this.sweep,
    required this.at,
    required this.marks,
    required this.rest,
    required this.tick,
    required this.value,
    required this.knob,
    required this.edge,
  });

  final double start, sweep, at;
  final int marks;
  final Color rest, tick, value, knob;
  // Whether the handle is in the hand.
  final bool edge;

  @override
  void paint(Canvas canvas, Size size) {
    final middle = size.center(Offset.zero);
    final wide = size.shortestSide * 0.06;
    final reach = size.shortestSide / 2 - 8;
    final ring = Rect.fromCircle(center: middle, radius: reach);
    final pen = Paint()
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeWidth = wide;
    canvas
      ..drawArc(ring, start, sweep, false, pen..color = rest)
      ..drawArc(ring, start, at - start, false, pen..color = value);
    final mark = Paint()
      ..color = tick
      ..strokeWidth = 1;
    for (var i = 0; i < marks && marks > 1; i++) {
      final way = Offset.fromDirection(start + sweep * i / (marks - 1));
      canvas.drawLine(
        middle + way * (reach - wide - 6),
        middle + way * (reach - wide - 2),
        mark,
      );
    }
    final hand = middle + Offset.fromDirection(at, reach);
    canvas
      ..drawCircle(hand, edge ? 10 : 8, Paint()..color = value)
      ..drawCircle(hand, 6, Paint()..color = knob);
  }

  @override
  bool shouldRepaint(_DialPainter old) =>
      old.start != start ||
      old.sweep != sweep ||
      old.at != at ||
      old.marks != marks ||
      old.rest != rest ||
      old.tick != tick ||
      old.value != value ||
      old.knob != knob ||
      old.edge != edge;
}
