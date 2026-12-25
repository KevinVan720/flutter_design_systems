import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../light/lights.dart';
import '../theme/colors.dart';
import '../theme/style.dart';
import '../theme/theme.dart';
import 'charts.dart';
import 'common.dart';

/// One reading on a round scale: a load, a level, a score.
///
/// The light is at the end of the value, as on a progress bar. With [low],
/// [high] and [optimum] given, a reading that needs a look has the colour of
/// a warning and one that is wrong is red.
///
/// ```dart
/// AuroraGauge(
///   value: 0.72,
///   semanticLabel: 'Storage',
///   label: const Text('of 512 GB'),
/// )
/// ```
///
/// {@category Charts}
class AuroraGauge extends StatelessWidget {
  /// A gauge at [value] between [min] and [max].
  const AuroraGauge({
    super.key,
    required this.value,
    this.min = 0,
    this.max = 1,
    this.low,
    this.high,
    this.optimum,
    this.label,
    this.size = 168,
    this.valueFormat,
    this.semanticLabel,
    this.semanticValue,
    this.style,
  }) : assert(min < max, 'min is not under max');

  /// The reading.
  final double value;

  /// The least of the scale.
  final double min;

  /// The most of the scale.
  final double max;

  /// Under this the reading is low.
  final double? low;

  /// Over this the reading is high.
  final double? high;

  /// The best reading: it says which end of the scale is the good one.
  final double? optimum;

  /// What stands under the reading.
  final Widget? label;

  /// How wide it is.
  final double size;

  /// How the reading is written; null, as a share of the scale.
  final AuroraChartValueFormat? valueFormat;

  /// Its name for a screen reader.
  final String? semanticLabel;

  /// The reading for a screen reader, where the words on it are not enough.
  final String? semanticValue;

  /// Its look over [AuroraThemeData.chartStyle]: the light at the end of the
  /// value and the words.
  final AuroraStyle? style;

  @override
  Widget build(BuildContext context) {
    final part = AuroraPart(context, [
      style,
      AuroraTheme.of(context).chartStyle,
    ], const {});
    final c = part.colors;
    final text = part.theme.textTheme;
    final l = RawWidgetsLocalizations.of(context);
    final words = label;
    final still = rawReduceMotionOf(context);
    // The ring is open at the bottom, and no room is kept there.
    return SizedBox(
      width: size,
      height: size * _tall,
      child: RawGauge(
        value: value,
        min: min,
        max: max,
        low: low,
        high: high,
        optimum: optimum,
        valueFormat: valueFormat,
        semanticLabel: semanticLabel,
        semanticValue: semanticValue,
        builder: (context, d) => Stack(
          children: [
            Positioned.fill(
              child: TweenAnimationBuilder<double>(
                tween: Tween(end: d.fraction),
                duration: still
                    ? Duration.zero
                    : const Duration(milliseconds: 420),
                curve: Curves.easeOutCubic,
                builder: (context, fraction, _) => CustomPaint(
                  painter: _ArcPainter(
                    fraction: fraction,
                    low: d.lowFraction,
                    high: d.highFraction,
                    start: d.sweepAngle < 0
                        ? math.pi - d.startAngle
                        : d.startAngle,
                    sweep: d.sweepAngle.abs(),
                    mirrored: d.sweepAngle < 0,
                    colors: c,
                    value: auroraZoneInk(part, d.zone),
                    lights: part.theme.lights,
                    light: d.zone == RawMeterZone.optimum
                        ? part.effects.light!.clamp(0.0, 1.0)
                        : 0,
                  ),
                ),
              ),
            ),
            Positioned.fill(
              bottom: null,
              child: SizedBox(
                height: size,
                child: ExcludeSemantics(
                  child: Center(
                    child: SizedBox.square(
                      dimension: size * 0.6,
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              valueFormat == null
                                  ? l.formatPercent(d.fraction)
                                  : d.valueLabel,
                              style: part.text(
                                (size < 144 ? text.title : text.headline)
                                    .copyWith(
                                      fontFeatures: const [
                                        FontFeature.tabularFigures(),
                                      ],
                                    ),
                                part.ink(
                                  d.zone == RawMeterZone.critical
                                      ? c.danger
                                      : c.ink,
                                ),
                              ),
                            ),
                            if (words != null)
                              DefaultTextStyle(
                                style: part.text(
                                  text.secondary,
                                  part.ink(c.inkMuted),
                                ),
                                textAlign: TextAlign.center,
                                child: words,
                              ),
                          ],
                        ),
                      ),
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
      ..add(DoubleProperty('min', min, defaultValue: 0.0))
      ..add(DoubleProperty('max', max, defaultValue: 1.0))
      ..add(DoubleProperty('low', low, defaultValue: null))
      ..add(DoubleProperty('high', high, defaultValue: null))
      ..add(DoubleProperty('optimum', optimum, defaultValue: null))
      ..add(DoubleProperty('size', size, defaultValue: 168.0))
      ..add(
        DiagnosticsProperty<AuroraStyle>('style', style, defaultValue: null),
      );
  }
}

/// The colour of a value in [zone]: grey while all is well. Not exported.
Color auroraZoneInk(AuroraPart part, RawMeterZone zone) => switch (zone) {
  RawMeterZone.optimum =>
    part.look.backgroundColor ??
        (part.isPlain ? part.colors.ink : part.colors.value),
  RawMeterZone.suboptimal => part.colors.warning,
  RawMeterZone.critical => part.colors.danger,
};

// How high a gauge is for its width.
const double _tall = 0.88;

class _ArcPainter extends CustomPainter {
  const _ArcPainter({
    required this.fraction,
    required this.low,
    required this.high,
    required this.start,
    required this.sweep,
    required this.mirrored,
    required this.colors,
    required this.value,
    required this.lights,
    required this.light,
  });

  final double fraction, start, sweep, light;
  final double? low, high;
  final bool mirrored;
  final AuroraColors colors;
  final Color value;
  final AuroraLights lights;

  static const double _wide = 7;

  @override
  void paint(Canvas canvas, Size size) {
    if (mirrored) {
      canvas
        ..translate(size.width, 0)
        ..scale(-1, 1);
    }
    final centre = Offset(size.width / 2, size.width / 2);
    final radius = size.width / 2 - _wide / 2 - 5;
    // The ring is cut where the reading begins to be low or high.
    final cuts = [
      for (final at in [?low, ?high])
        if (at > 0.001 && at < 0.999) start + sweep * at,
    ];
    if (cuts.isEmpty) {
      _ring(canvas, centre, radius);
      return;
    }
    canvas.saveLayer(Offset.zero & size, Paint());
    _ring(canvas, centre, radius);
    final cut = Paint()
      ..blendMode = BlendMode.clear
      ..strokeWidth = 2.5;
    for (final angle in cuts) {
      final way = Offset(math.cos(angle), math.sin(angle));
      canvas.drawLine(
        centre + way * (radius - _wide),
        centre + way * (radius + _wide),
        cut,
      );
    }
    canvas.restore();
  }

  void _ring(Canvas canvas, Offset centre, double radius) {
    final box = Rect.fromCircle(center: centre, radius: radius);
    final pen = Paint()
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeWidth = _wide;
    canvas.drawArc(box, start, sweep, false, pen..color = colors.track);
    if (fraction <= 0) return;
    final full = sweep * fraction.clamp(0.0, 1.0);
    canvas.drawArc(box, start, full, false, pen..color = value);
    if (light <= 0) return;
    // The colours lie behind the end, amber foremost, and fade into the grey.
    final cap = _wide / radius;
    final tail = math.min(full + cap, 110 / radius);
    final end = start + full + cap;
    final set = [
      lights.green,
      lights.teal,
      lights.sky,
      lights.violet,
      lights.magenta,
      lights.rose,
      lights.amber,
    ];
    canvas.drawArc(
      box,
      start,
      full,
      false,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeCap = StrokeCap.round
        ..strokeWidth = _wide
        ..shader = SweepGradient(
          colors: [
            set.first.withValues(alpha: 0),
            set.first.withValues(alpha: 0),
            for (final (i, color) in set.indexed)
              color.withValues(alpha: light * math.min(1, 0.25 + 0.2 * i)),
          ],
          stops: [
            0,
            1 - tail / (2 * math.pi),
            for (var i = 0; i < set.length; i++)
              1 - tail / (2 * math.pi) * (1 - (i + 1) / set.length * 0.98),
          ],
          transform: GradientRotation(end),
        ).createShader(box),
    );
  }

  @override
  bool shouldRepaint(_ArcPainter old) =>
      old.fraction != fraction ||
      old.low != low ||
      old.high != high ||
      old.start != start ||
      old.sweep != sweep ||
      old.mirrored != mirrored ||
      old.colors != colors ||
      old.value != value ||
      old.lights != lights ||
      old.light != light;
}
