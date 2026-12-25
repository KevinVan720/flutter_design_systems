import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../light/ink.dart';
import '../light/lamps.dart';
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
/// BacklitGauge(
///   value: 0.72,
///   semanticLabel: 'Storage',
///   label: const Text('of 512 GB'),
/// )
/// ```
///
/// {@category Charts}
class BacklitGauge extends StatelessWidget {
  /// A gauge at [value] between [min] and [max].
  const BacklitGauge({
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
  final BacklitChartValueFormat? valueFormat;

  /// Its name for a screen reader.
  final String? semanticLabel;

  /// The reading for a screen reader, where the words on it are not enough.
  final String? semanticValue;

  /// Its look over [BacklitThemeData.chartStyle]: the light at the end of the
  /// value and the words.
  final BacklitStyle? style;

  @override
  Widget build(BuildContext context) {
    final part = BacklitPart(context, [
      style,
      BacklitTheme.of(context).chartStyle,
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
                    filling: _filling(part, d.zone),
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
        DiagnosticsProperty<BacklitStyle>('style', style, defaultValue: null),
      );
  }
}

/// The colour of a value in [zone]: a quiet one while all is well. Not exported.
Color backlitZoneInk(BacklitPart part, RawMeterZone zone) => switch (zone) {
  RawMeterZone.optimum => part.look.backgroundColor ?? part.colors.value,
  RawMeterZone.suboptimal => part.colors.warning,
  RawMeterZone.critical => part.colors.danger,
};

// The light along the ring: the theme's, or that of a reading that is not well.
List<Color> _filling(BacklitPart part, RawMeterZone zone) {
  final ink = part.look.backgroundColor ?? backlitZoneInk(part, zone);
  if (part.isPlain || part.look.backgroundColor != null) return [ink, ink];
  return backlitFilling(
    part.colors,
    backlitZoneLamps(zone) ?? part.theme.lamps,
    part.effects,
  );
}

/// The lamps of a reading that is not well; null for the theme's own. Not
/// exported.
BacklitLamps? backlitZoneLamps(RawMeterZone zone) => switch (zone) {
  RawMeterZone.optimum => null,
  RawMeterZone.suboptimal => BacklitLamps.ember,
  RawMeterZone.critical => BacklitLamps.danger,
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
    required this.filling,
  });

  final double fraction, start, sweep;
  final double? low, high;
  final bool mirrored;
  final BacklitColors colors;
  final List<Color> filling;

  static const double _wide = 12;

  @override
  void paint(Canvas canvas, Size size) {
    if (mirrored) {
      canvas
        ..translate(size.width, 0)
        ..scale(-1, 1);
    }
    final centre = Offset(size.width / 2, size.width / 2);
    final radius = size.width / 2 - _wide / 2 - 5;
    final box = Rect.fromCircle(center: centre, radius: radius);
    final pen = Paint()
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeWidth = _wide;
    canvas.drawArc(box, start, sweep, false, pen..color = colors.open);
    // Small marks outside the ring where the reading begins to be low or
    // high.
    for (final at in [?low, ?high]) {
      if (at <= 0.001 || at >= 0.999) continue;
      final angle = start + sweep * at;
      final way = Offset(math.cos(angle), math.sin(angle));
      canvas.drawLine(
        centre + way * (radius + _wide / 2 + 2),
        centre + way * (radius + _wide / 2 + 5),
        Paint()
          ..strokeWidth = 1.5
          ..strokeCap = StrokeCap.round
          ..color = colors.inkFaint,
      );
    }
    if (fraction <= 0) return;
    final full = sweep * fraction.clamp(0.0, 1.0);
    canvas.drawArc(
      box,
      start,
      full,
      false,
      pen..shader = backlitSweep(centre, filling, start, full),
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
      !listEquals(old.filling, filling);
}
