import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../theme/style.dart';
import '../theme/theme.dart';
import 'chart_parts.dart';
import 'charts.dart';
import 'common.dart';
import 'scroll_area.dart';

/// One slice of a donut chart: a name and an amount.
///
/// {@category Charts}
typedef BacklitPieSlice = RawPieSlice;

/// The parts of a whole, as a ring.
///
/// The slices are full of light, the first the brightest, and stand apart by a
/// gap. While one is picked, or one is [highlighted], the others step back,
/// and its name and share stand in the middle.
///
/// ```dart
/// BacklitDonutChart(
///   semanticLabel: 'Spending',
///   valueFormat: const BacklitChartValueFormat(prefix: r'\$'),
///   slices: const [
///     BacklitPieSlice(label: 'Rent', value: 1200),
///     BacklitPieSlice(label: 'Food', value: 430),
///     BacklitPieSlice(label: 'Travel', value: 210),
///   ],
/// )
/// ```
///
/// {@category Charts}
class BacklitDonutChart extends StatelessWidget {
  /// A ring of [slices].
  const BacklitDonutChart({
    super.key,
    required this.slices,
    required this.semanticLabel,
    this.size = 180,
    this.center,
    this.legend = true,
    this.valueFormat,
    this.highlighted,
    this.semanticSummary,
    this.interaction = BacklitChartInteraction.tapAndDrag,
    this.onActiveSliceChanged,
    this.onShowTable,
    this.focusNode,
    this.autofocus = false,
    this.style,
  });

  /// The parts, the greatest first where their order is free.
  final List<BacklitPieSlice> slices;

  /// The chart's name for a screen reader, which then says what the data
  /// shows.
  final String semanticLabel;

  /// How wide the ring is.
  final double size;

  /// What stands in the middle while no slice is picked: a total.
  final Widget? center;

  /// Whether the names of the slices stand beside the ring, or under it where
  /// there is no room.
  final bool legend;

  /// How the amounts are written.
  final BacklitChartValueFormat? valueFormat;

  /// The slice that has the light while none is picked.
  final int? highlighted;

  /// What a screen reader hears of the data; null, a sentence made from it.
  final String? semanticSummary;

  /// Which touches and clicks pick a slice. A pointer over it and the arrow
  /// keys always do.
  final BacklitChartInteraction interaction;

  /// Called with the picked slice's place, or null when it is let go.
  final ValueChanged<int?>? onActiveSliceChanged;

  /// Shows the data as a table: offered to a screen reader. Null, not
  /// offered.
  final VoidCallback? onShowTable;

  /// Its focus; null, its own.
  final FocusNode? focusNode;

  /// Whether it takes the focus when it first shows.
  final bool autofocus;

  /// Its look over [BacklitThemeData.chartStyle]: the light of the picked
  /// slice and the words.
  final BacklitStyle? style;

  @override
  Widget build(BuildContext context) {
    final layers = [style, BacklitTheme.of(context).chartStyle];
    final rest = BacklitPart(context, layers, const {});
    final l = RawWidgetsLocalizations.of(context);
    final band = math.max(16.0, size * 0.13);
    final ring = SizedBox.square(
      dimension: size,
      child: RawPieChart(
        slices: slices,
        semanticLabel: semanticLabel,
        semanticSummary: semanticSummary,
        holeRadius: 1 - band / (size / 2 - 8),
        padding: const EdgeInsets.all(8),
        valueFormat: valueFormat,
        interaction: interaction,
        onActiveSliceChanged: onActiveSliceChanged,
        onShowTable: onShowTable,
        focusNode: focusNode,
        autofocus: autofocus,
        builder: (context, d) =>
            _ring(BacklitPart(context, layers, d.states), d, l),
      ),
    );
    if (!legend) return ring;
    return Wrap(
      spacing: 28,
      runSpacing: 18,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        ring,
        ExcludeSemantics(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 240),
            child: _names(rest, l),
          ),
        ),
      ],
    );
  }

  Widget _names(BacklitPart part, RawWidgetsLocalizations l) {
    final c = part.colors;
    final text = part.theme.textTheme.secondary;
    final total = slices.fold(0.0, (sum, s) => sum + math.max(0, s.value));
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 8,
      children: [
        for (final (i, s) in slices.indexed)
          Row(
            children: [
              BacklitSwatch(backlitSeriesShade(part, i, slices.length)),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  s.label,
                  style: part.text(text, part.ink(c.inkMuted)),
                ),
              ),
              const SizedBox(width: 16),
              Text(
                l.formatPercent(total == 0 ? 0 : math.max(0, s.value) / total),
                style: part.text(
                  text.copyWith(
                    fontFeatures: const [FontFeature.tabularFigures()],
                  ),
                  part.ink(c.ink),
                ),
              ),
            ],
          ),
      ],
    );
  }

  Widget _ring(
    BacklitPart part,
    RawPieChartDetails d,
    RawWidgetsLocalizations l,
  ) {
    final c = part.colors;
    final h = highlighted;
    final shown =
        d.active ?? (h != null && h >= 0 && h < d.slices.length ? h : null);
    return BacklitFocusFrame(
      part: part,
      radius: size / 2,
      child: Stack(
        children: [
          CustomPaint(
            size: d.size,
            painter: _RingPainter(
              details: d,
              shown: shown,
              halo: part.isPlain
                  ? null
                  : part.theme.lamps.upper.withValues(
                      alpha: 0.5 * part.effects.light!.clamp(0.0, 1.0),
                    ),
              shades: [
                for (var i = 0; i < d.slices.length; i++)
                  i == shown
                      ? (part.isPlain
                            ? c.ink
                            : backlitSeries(part, i, 1, steps: 3).last)
                      : backlitSeriesShade(
                          part,
                          i,
                          d.slices.length,
                          less: shown == null ? 0 : 0.3,
                        ),
              ],
            ),
          ),
          Positioned.fill(
            child: IgnorePointer(
              child: Center(
                child: SizedBox.square(
                  // The square that fits in the hole.
                  dimension: d.holeRadius * 1.36,
                  child: Center(child: _middle(part, d, l)),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _middle(
    BacklitPart part,
    RawPieChartDetails d,
    RawWidgetsLocalizations l,
  ) {
    final c = part.colors;
    final text = part.theme.textTheme;
    final at = d.active;
    if (at == null) {
      return FittedBox(
        fit: BoxFit.scaleDown,
        child: DefaultTextStyle(
          style: part.text(text.title, part.ink(c.ink)),
          textAlign: TextAlign.center,
          child: center ?? const SizedBox.shrink(),
        ),
      );
    }
    final slice = slices[at];
    return ExcludeSemantics(
      child: FittedBox(
        fit: BoxFit.scaleDown,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              valueFormat?.format(slice.value, l) ??
                  l.formatDecimal(slice.value),
              style: part.text(
                text.title.copyWith(
                  fontFeatures: const [FontFeature.tabularFigures()],
                ),
                part.ink(c.ink),
              ),
            ),
            Text(
              slice.label,
              style: part.text(text.secondary, part.ink(c.inkMuted)),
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
      ..add(IntProperty('slices', slices.length))
      ..add(StringProperty('semanticLabel', semanticLabel))
      ..add(DoubleProperty('size', size, defaultValue: 180.0))
      ..add(FlagProperty('legend', value: legend, ifFalse: 'no legend'))
      ..add(IntProperty('highlighted', highlighted, defaultValue: null))
      ..add(
        DiagnosticsProperty<BacklitStyle>('style', style, defaultValue: null),
      );
  }
}

// A slice of the ring with a gap at both ends and round corners.
Path _slice(RawPieChartDetails d, RawPieSliceDetails s) {
  final outer = d.radius, inner = d.holeRadius;
  final sweep = s.sweepAngle.abs();
  if (sweep <= 0 || outer <= inner) return Path();
  final whole = Rect.fromCircle(center: d.centre, radius: outer);
  final hole = Rect.fromCircle(center: d.centre, radius: inner);
  if (sweep > 2 * math.pi - 0.001) {
    return Path()
      ..fillType = PathFillType.evenOdd
      ..addOval(whole)
      ..addOval(hole);
  }
  final middle = (outer + inner) / 2;
  final trim = math.min(1.25 / middle, sweep * 0.2);
  final from = math.min(s.startAngle, s.startAngle + s.sweepAngle) + trim;
  final wide = sweep - 2 * trim;
  final corner = [
    4.5,
    (outer - inner) / 2,
    inner * math.sin(math.min(wide, 2) / 2) * 0.8,
  ].reduce(math.min);
  final turnOut = math.asin(corner / (outer - corner));
  final turnIn = math.asin(corner / (inner + corner));
  final sideOut = (outer - corner) * math.cos(turnOut);
  final sideIn = (inner + corner) * math.cos(turnIn);
  final to = from + wide;
  Offset at(double angle, double radius) =>
      d.centre + Offset(math.cos(angle), math.sin(angle)) * radius;
  final round = Radius.circular(corner);
  Offset start(double r) => at(from, r);
  Offset end(double r) => at(to, r);
  return Path()
    ..moveTo(start(sideIn).dx, start(sideIn).dy)
    ..lineTo(start(sideOut).dx, start(sideOut).dy)
    ..arcToPoint(at(from + turnOut, outer), radius: round)
    ..arcTo(whole, from + turnOut, wide - 2 * turnOut, false)
    ..arcToPoint(end(sideOut), radius: round)
    ..lineTo(end(sideIn).dx, end(sideIn).dy)
    ..arcToPoint(at(to - turnIn, inner), radius: round)
    ..arcTo(hole, to - turnIn, -(wide - 2 * turnIn), false)
    ..arcToPoint(start(sideIn), radius: round)
    ..close();
}

class _RingPainter extends CustomPainter {
  const _RingPainter({
    required this.details,
    required this.shades,
    required this.shown,
    required this.halo,
  });

  final RawPieChartDetails details;
  final List<Color> shades;
  final int? shown;
  final Color? halo;

  @override
  void paint(Canvas canvas, Size size) {
    if ((shown, halo) case (final at?, final color?)) {
      // Its light on the wall, under the other slices.
      canvas.drawPath(
        _slice(details, details.slices[at]),
        Paint()
          ..color = color
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 7),
      );
    }
    for (final (i, s) in details.slices.indexed) {
      canvas.drawPath(_slice(details, s), Paint()..color = shades[i]);
    }
  }

  @override
  bool? hitTest(Offset position) => false;

  @override
  bool shouldRepaint(_RingPainter old) =>
      old.details != details ||
      old.shown != shown ||
      old.halo != halo ||
      !listEquals(old.shades, shades);
}
