import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../surface/surface.dart';
import '../theme/style.dart';
import '../theme/theme.dart';
import 'chart_parts.dart';
import 'charts.dart';
import 'common.dart';

/// One reading on a round scale: a load, a level, a score.
///
/// A hand points at it. With [low], [high] and [optimum] given, a reading that
/// needs a look is gold and one that is wrong is red.
///
/// ```dart
/// AntGauge(
///   value: 0.72,
///   semanticLabel: 'Storage',
///   label: const Text('of 512 GB'),
/// )
/// ```
///
/// {@category Charts}
class AntGauge extends StatelessWidget {
  /// A gauge at [value] between [min] and [max].
  const AntGauge({
    super.key,
    required this.value,
    this.min = 0,
    this.max = 1,
    this.low,
    this.high,
    this.optimum,
    this.label,
    this.size = 200,
    this.valueFormat,
    this.semanticLabel,
    this.semanticValue,
    this.style,
  }) : assert(min < max, 'min is not under max');

  /// The reading.
  final double value;

  /// The least it can be.
  final double min;

  /// The most it can be.
  final double max;

  /// Under this the reading is low.
  final double? low;

  /// Over this the reading is high.
  final double? high;

  /// The best reading: it says which end of the scale is the good one.
  final double? optimum;

  /// Words under the figure.
  final Widget? label;

  /// Its width.
  final double size;

  /// How the value is written; its share of the scale when null.
  final AntChartValueFormat? valueFormat;

  /// The name for a screen reader.
  final String? semanticLabel;

  /// The reading for a screen reader; as it is written when null.
  final String? semanticValue;

  /// Its look over [AntThemeData.chartStyle]: the arc
  /// ([AntStyle.backgroundColor]) and the words.
  final AntStyle? style;

  // Room outside the arc for the figures of the scale.
  static const double _rim = 26;

  @override
  Widget build(BuildContext context) {
    final part = AntPart(context, [
      style,
      AntTheme.of(context).chartStyle,
    ], const {});
    final c = part.colors;
    final l = RawWidgetsLocalizations.of(context);
    final words = label;
    final radius = size / 2 - _rim;
    final type = part.type.base.copyWith(
      fontSize: 20,
      height: 1.2,
      fontWeight: FontWeight.w800,
    );
    final foot = words == null
        ? 0.0
        : MediaQuery.textScalerOf(context).scale(16);
    return SizedBox(
      width: size,
      // The arc is open at the foot, and no room is kept there.
      height: _rim + radius * (1 + math.sin(math.pi / 10)) + 8 + foot,
      child: RawGauge(
        value: value,
        min: min,
        max: max,
        low: low,
        high: high,
        optimum: optimum,
        startAngle: -1.1 * math.pi,
        sweepAngle: 1.2 * math.pi,
        valueFormat: valueFormat,
        semanticLabel: semanticLabel,
        semanticValue: semanticValue,
        builder: (context, d) {
          final ink =
              part.look.backgroundColor ??
              switch (d.zone) {
                RawMeterZone.optimum => const Color(0xFF30BF78),
                RawMeterZone.suboptimal => const Color(0xFFFAAD14),
                RawMeterZone.critical => const Color(0xFFF4664A),
              };
          return Stack(
            clipBehavior: Clip.none,
            children: [
              Positioned.fill(
                child: TweenAnimationBuilder<double>(
                  tween: Tween(begin: 0, end: d.fraction),
                  duration: rawReduceMotionOf(context)
                      ? Duration.zero
                      : antSlow,
                  curve: antDrawIn,
                  builder: (context, fraction, _) => CustomPaint(
                    painter: _GaugePainter(
                      fraction: fraction,
                      radius: radius,
                      start: d.startAngle,
                      sweep: d.sweepAngle,
                      rest: c.isDark ? c.fill : const Color(0xFFD0D0D0),
                      ink: ink,
                      ground: c.container,
                      tick: c.textTertiary,
                      labels: antChartLabels(part),
                      direction: part.direction,
                      scaler: MediaQuery.textScalerOf(context)
                          .clamp(maxScaleFactor: 1.4),
                      figures: [
                        for (var i = 0; i <= _steps; i++)
                          valueFormat?.format(
                                min + (max - min) * i / _steps,
                                l,
                              ) ??
                              l.formatDecimal(i * 100 / _steps),
                      ],
                    ),
                  ),
                ),
              ),
              Positioned(
                left: 0,
                right: 0,
                top: _rim + radius + 14,
                child: ExcludeSemantics(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      SizedBox(
                        height: math.max(20, radius * 0.31 - 6),
                        child: FittedBox(
                          fit: BoxFit.scaleDown,
                          child: Text(
                            valueFormat == null
                                ? l.formatPercent(d.fraction)
                                : d.valueLabel,
                            style: part.text(type, part.ink(c.textSecondary)),
                          ),
                        ),
                      ),
                      if (words != null)
                        DefaultTextStyle(
                          style: antChartLabels(part),
                          textAlign: TextAlign.center,
                          child: words,
                        ),
                    ],
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  static const int _steps = 5;

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DoubleProperty('value', value))
      ..add(StringProperty('semanticLabel', semanticLabel, defaultValue: null))
      ..add(DiagnosticsProperty<AntStyle>('style', style, defaultValue: null));
  }
}

class _GaugePainter extends CustomPainter {
  const _GaugePainter({
    required this.fraction,
    required this.radius,
    required this.start,
    required this.sweep,
    required this.rest,
    required this.ink,
    required this.ground,
    required this.tick,
    required this.labels,
    required this.direction,
    required this.scaler,
    required this.figures,
  });

  final double fraction, radius, start, sweep;
  final Color rest, ink, ground, tick;
  final TextStyle labels;
  final TextDirection direction;
  final TextScaler scaler;
  // The figures of the scale, from its start to its end.
  final List<String> figures;

  @override
  void paint(Canvas canvas, Size size) {
    final middle = Offset(size.width / 2, AntGauge._rim + radius);
    final wide = radius * 0.1;
    final arc = Rect.fromCircle(center: middle, radius: radius - wide / 2);
    final pen = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = wide;
    final reach = sweep * fraction;
    canvas
      ..drawArc(arc, start + reach, sweep - reach, false, pen..color = rest)
      ..drawArc(
        arc,
        start,
        reach,
        false,
        pen..color = ink.withValues(alpha: 0.95),
      );
    final hand = Paint()
      ..color = ink
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeWidth = 4;
    canvas
      ..drawLine(
        middle,
        middle + Offset.fromDirection(start + reach, radius * 0.75),
        hand,
      )
      ..drawCircle(middle, 10, Paint()..color = ground)
      ..drawCircle(middle, 10, hand);
    for (final (i, figure) in figures.indexed) {
      final angle = start + sweep * i / (figures.length - 1);
      canvas.drawLine(
        middle + Offset.fromDirection(angle, radius + 3),
        middle + Offset.fromDirection(angle, radius + 7),
        Paint()
          ..color = tick
          ..strokeWidth = 1,
      );
      final words = TextPainter(
        text: TextSpan(text: figure, style: labels),
        textDirection: direction,
        textScaler: scaler,
      )..layout();
      final at = middle + Offset.fromDirection(angle, radius + 17);
      canvas
        ..save()
        ..translate(at.dx, at.dy)
        ..rotate(angle + math.pi / 2);
      words.paint(canvas, Offset(-words.width / 2, -words.height / 2));
      canvas.restore();
      words.dispose();
    }
  }

  @override
  bool shouldRepaint(_GaugePainter old) =>
      old.fraction != fraction ||
      old.radius != radius ||
      old.rest != rest ||
      old.ink != ink ||
      old.ground != ground ||
      old.tick != tick ||
      old.labels != labels ||
      old.scaler != scaler ||
      !listEquals(old.figures, figures);
}
