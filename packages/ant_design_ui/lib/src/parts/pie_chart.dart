import 'dart:math' as math;
import 'dart:ui' show PointerDeviceKind;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../surface/face.dart';
import '../theme/style.dart';
import '../theme/theme.dart';
import 'chart_parts.dart';
import 'charts.dart';
import 'common.dart';

/// One slice of an [AntPieChart]: a name and an amount.
///
/// {@category Charts}
typedef AntPieSlice = RawPieSlice;

/// The parts of a whole, as a round piece cut into slices, or a ring with an
/// [innerRadius].
///
/// Each slice has a colour of its own. Beside [highlighted] the others are
/// faint.
///
/// ```dart
/// AntPieChart(
///   semanticLabel: 'Spending',
///   valueFormat: const AntChartValueFormat(prefix: r'\$'),
///   slices: const [
///     AntPieSlice(label: 'Rent', value: 1200),
///     AntPieSlice(label: 'Food', value: 430),
///     AntPieSlice(label: 'Travel', value: 210),
///   ],
/// )
/// ```
///
/// {@category Charts}
class AntPieChart extends StatelessWidget {
  /// The parts [slices].
  const AntPieChart({
    super.key,
    required this.slices,
    required this.semanticLabel,
    this.size = 180,
    this.innerRadius = 0,
    this.center,
    this.legend = true,
    this.valueFormat,
    this.highlighted,
    this.semanticSummary,
    this.interaction = AntChartInteraction.tapAndDrag,
    this.onActiveSliceChanged,
    this.onShowTable,
    this.focusNode,
    this.autofocus = false,
    this.style,
  });

  /// The parts, the greatest first where their order is free.
  final List<AntPieSlice> slices;

  /// The chart's name for a screen reader, which then says what the data
  /// shows.
  final String semanticLabel;

  /// How wide it is.
  final double size;

  /// How much of the radius stays open in the middle, from 0 to 1.
  final double innerRadius;

  /// What stands in the open middle: a total.
  final Widget? center;

  /// Whether the names of the slices stand over it.
  final bool legend;

  /// How the amounts are written.
  final AntChartValueFormat? valueFormat;

  /// The slice that stands out while none is picked.
  final int? highlighted;

  /// What a screen reader hears of the data; null, a sentence made from it.
  final String? semanticSummary;

  /// Which touches and clicks pick a slice. A pointer over it and the arrow
  /// keys always do.
  final AntChartInteraction interaction;

  /// Called with the picked slice's place, or null when it is let go.
  final ValueChanged<int?>? onActiveSliceChanged;

  /// Shows the data as a table: offered to a screen reader. Null, not
  /// offered.
  final VoidCallback? onShowTable;

  /// The focus node; null creates one.
  final FocusNode? focusNode;

  /// Whether it takes the focus when it first appears.
  final bool autofocus;

  /// Its look over [AntThemeData.chartStyle]: the words.
  final AntStyle? style;

  @override
  Widget build(BuildContext context) {
    final layers = [style, AntTheme.of(context).chartStyle];
    final rest = AntPart(context, layers, const {});
    final l = RawWidgetsLocalizations.of(context);
    final pie = SizedBox.square(
      dimension: size,
      child: RawPieChart(
        slices: slices,
        semanticLabel: semanticLabel,
        semanticSummary: semanticSummary,
        holeRadius: innerRadius,
        valueFormat: valueFormat,
        interaction: interaction,
        onActiveSliceChanged: onActiveSliceChanged,
        onShowTable: onShowTable,
        focusNode: focusNode,
        autofocus: autofocus,
        builder: (context, d) => _pie(AntPart(context, layers, d.states), d, l),
      ),
    );
    if (!legend) return pie;
    return Column(
      mainAxisSize: MainAxisSize.min,
      spacing: 12,
      children: [
        AntChartLegend(
          part: rest,
          entries: [
            for (final (i, s) in slices.indexed)
              (AntChartMark(antSeriesColor(rest, i)), s.label),
          ],
        ),
        pie,
      ],
    );
  }

  Widget _pie(AntPart part, RawPieChartDetails d, RawWidgetsLocalizations l) {
    final h = highlighted, picked = d.active;
    final held = picked == null && h != null && h >= 0 && h < d.slices.length
        ? h
        : null;
    final middle = center;
    return Stack(
      clipBehavior: Clip.none,
      children: [
        part.surface(
          AntFace(
            fill: part.colors.container.withValues(alpha: 0),
            radius: double.infinity,
          ),
          child: AntDrawIn(
            builder: (context, drawn) => CustomPaint(
              size: d.size,
              painter: _SlicesPainter(
                details: d,
                drawn: drawn,
                shades: [
                  for (var i = 0; i < d.slices.length; i++)
                    antSeriesColor(part, i).withValues(
                      alpha: 0.95 * (held == null || i == held ? 1 : antFaded),
                    ),
                ],
              ),
            ),
          ),
        ),
        if (middle != null)
          Positioned.fill(
            child: IgnorePointer(
              child: Center(
                child: SizedBox.square(
                  // The square that fits in the hole.
                  dimension: d.holeRadius * 1.36,
                  child: Center(
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      child: DefaultTextStyle(
                        style: part.text(
                          part.type.heading4,
                          part.ink(part.colors.text),
                        ),
                        textAlign: TextAlign.center,
                        child: middle,
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        if (picked != null)
          AntReadout(
            part: part,
            anchor: Rect.fromCircle(
              center:
                  d.centre +
                  Offset.fromDirection(
                    d.slices[picked].midAngle,
                    (d.radius + d.holeRadius) / 2,
                  ),
              radius: 4,
            ),
            gap: d.activeBy == PointerDeviceKind.touch ? 40 : 8,
            title: '',
            rows: [
              AntReadoutRow(
                mark: AntChartMark(antSeriesColor(part, picked), isDot: true),
                label: slices[picked].label,
                value:
                    valueFormat?.format(slices[picked].value, l) ??
                    l.formatDecimal(slices[picked].value),
              ),
            ],
          ),
      ],
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(StringProperty('semanticLabel', semanticLabel))
      ..add(IntProperty('slices', slices.length))
      ..add(DoubleProperty('innerRadius', innerRadius))
      ..add(DiagnosticsProperty<AntStyle>('style', style, defaultValue: null));
  }
}

class _SlicesPainter extends CustomPainter {
  const _SlicesPainter({
    required this.details,
    required this.shades,
    required this.drawn,
  });

  final RawPieChartDetails details;
  final List<Color> shades;
  // How much of it is drawn yet.
  final double drawn;

  @override
  void paint(Canvas canvas, Size size) {
    final d = details;
    final whole = Rect.fromCircle(center: d.centre, radius: d.radius);
    final hole = Rect.fromCircle(center: d.centre, radius: d.holeRadius);
    for (final (i, s) in d.slices.indexed) {
      final sweep = s.sweepAngle * drawn;
      if (sweep == 0) continue;
      final from = -math.pi / 2 + (s.startAngle + math.pi / 2) * drawn;
      final path = Path();
      if (sweep.abs() > 2 * math.pi - 0.001) {
        path
          ..fillType = PathFillType.evenOdd
          ..addOval(whole)
          ..addOval(hole);
      } else {
        path
          ..arcTo(whole, from, sweep, true)
          ..arcTo(hole, from + sweep, -sweep, false)
          ..close();
      }
      canvas.drawPath(path, Paint()..color = shades[i]);
    }
  }

  @override
  bool? hitTest(Offset position) => false;

  @override
  bool shouldRepaint(_SlicesPainter old) =>
      old.details != details ||
      !listEquals(old.shades, shades) ||
      old.drawn != drawn;
}
