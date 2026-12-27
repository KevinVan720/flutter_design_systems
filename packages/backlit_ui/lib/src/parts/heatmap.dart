import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../light/face.dart';
import '../theme/colors.dart';
import '../theme/style.dart';
import '../theme/theme.dart';
import 'chart_parts.dart';
import 'charts.dart';
import 'button.dart' show backlitChosenLamp;
import 'common.dart';

/// A cell of a heatmap, by its row and its column.
///
/// {@category Charts}
typedef BacklitHeatmapCell = RawHeatmapCell;

/// Amounts in rows and columns, as openings from dark to full of light: which
/// hours are busy, which days were missed.
///
/// A cell without a value is an empty outline. The cell that is picked, or
/// the one in [highlighted], has a line round it.
///
/// ```dart
/// BacklitHeatmap(
///   semanticLabel: 'Visits by day and hour',
///   rowLabels: const ['Mon', 'Tue', 'Wed'],
///   columnLabels: const ['9', '12', '15', '18'],
///   values: const [
///     [2, 8, 6, 3],
///     [4, 9, 7, 5],
///     [1, 6, null, 2],
///   ],
/// )
/// ```
///
/// {@category Charts}
class BacklitHeatmap extends StatelessWidget {
  /// A heatmap of [values], a row for each of [rowLabels].
  const BacklitHeatmap({
    super.key,
    required this.values,
    required this.rowLabels,
    required this.columnLabels,
    required this.semanticLabel,
    this.min,
    this.max,
    this.cellHeight = 28,
    this.valueFormat,
    this.highlighted,
    this.semanticSummary,
    this.showLegend = true,
    this.interaction = BacklitChartInteraction.tapAndDrag,
    this.onActiveCellChanged,
    this.onShowTable,
    this.focusNode,
    this.autofocus = false,
    this.style,
  });

  /// The values by row, then by column; null where one is missing.
  final List<List<double?>> values;

  /// The names of the rows.
  final List<String> rowLabels;

  /// The names of the columns.
  final List<String> columnLabels;

  /// The chart's name for a screen reader, which then says what the data
  /// shows.
  final String semanticLabel;

  /// The value of the darkest cell; null, the least of the values.
  final double? min;

  /// The value of the brightest cell; null, the greatest of the values.
  final double? max;

  /// How high a row is. The columns share the width.
  final double cellHeight;

  /// How values are written.
  final BacklitChartValueFormat? valueFormat;

  /// The cell that has the light while none is picked: this hour, today.
  final BacklitHeatmapCell? highlighted;

  /// What a screen reader hears of the data; null, a sentence made from it.
  final String? semanticSummary;

  /// Whether the scale's key stands under the grid: its steps, with the least
  /// and the greatest value at their ends.
  final bool showLegend;

  /// Which touches and clicks pick a cell. A pointer over it and the arrow
  /// keys always do.
  final BacklitChartInteraction interaction;

  /// Called with the picked cell, or null when it is let go.
  final ValueChanged<BacklitHeatmapCell?>? onActiveCellChanged;

  /// Shows the data as a table: offered to a screen reader. Null, not
  /// offered.
  final VoidCallback? onShowTable;

  /// Its focus; null, its own.
  final FocusNode? focusNode;

  /// Whether it takes the focus when it first shows.
  final bool autofocus;

  /// Its look over [BacklitThemeData.chartStyle]: the light of the picked cell
  /// and the words round the cells.
  final BacklitStyle? style;

  @override
  Widget build(BuildContext context) {
    final layers = [style, BacklitTheme.of(context).chartStyle];
    final rest = BacklitPart(context, layers, const {});
    final labels = backlitChartLabels(rest);
    final scaler = MediaQuery.textScalerOf(context);
    final l = RawWidgetsLocalizations.of(context);
    final line = scaler.scale(labels.fontSize!) * (labels.height ?? 1.3);
    final row = math.max(cellHeight, line + 2);
    final names = RawScaleTick.widestLabel(
      [
        for (final name in rowLabels)
          RawScaleTick(value: 0, position: 0, label: name),
      ],
      style: labels,
      textScaler: scaler,
      textDirection: rest.direction,
    );
    // The scale's two ends, for the key; none without a value.
    final known = [for (final row in values) ...row.nonNulls];
    final least = min ?? (known.isEmpty ? null : known.reduce(math.min));
    final most = max ?? (known.isEmpty ? null : known.reduce(math.max));
    String written(double v) => valueFormat?.format(v, l) ?? l.formatDecimal(v);
    final chart = SizedBox(
      height: values.length * row + line + 8,
      child: LayoutBuilder(
        builder: (context, box) {
          final room = math.min(names, box.maxWidth * 0.42);
          return RawHeatmap(
            values: values,
            rowLabels: rowLabels,
            columnLabels: columnLabels,
            semanticLabel: semanticLabel,
            semanticSummary: semanticSummary,
            min: min,
            max: max,
            valueFormat: valueFormat,
            interaction: interaction,
            onActiveCellChanged: onActiveCellChanged,
            onShowTable: onShowTable,
            focusNode: focusNode,
            autofocus: autofocus,
            padding: EdgeInsetsDirectional.only(
              start: room + 10,
              bottom: line + 8,
            ),
            builder: (context, d) => _cells(
              BacklitPart(context, layers, d.states),
              d,
              labels,
              scaler,
              room,
              l,
            ),
          );
        },
      ),
    );
    if (!showLegend || least == null || most == null) return chart;
    final shades = _shades(rest);
    return RawChartBounds(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          chart,
          const SizedBox(height: 8),
          ExcludeSemantics(
            child: FittedBox(
              fit: BoxFit.scaleDown,
              alignment: AlignmentDirectional.centerEnd,
              child: Row(
                mainAxisSize: MainAxisSize.min,
                spacing: _gap,
                children: [
                  Text(written(least), style: labels),
                  const SizedBox(width: 4),
                  for (var i = 0; i < 5; i++)
                    DecoratedBox(
                      decoration: BoxDecoration(
                        color: shades[2 * i],
                        // As round for its size as a cell is.
                        borderRadius: BorderRadius.circular(_corner / 2),
                      ),
                      child: const SizedBox.square(dimension: 14),
                    ),
                  const SizedBox(width: 4),
                  Text(written(most), style: labels),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _cells(
    BacklitPart part,
    RawHeatmapDetails d,
    TextStyle labels,
    TextScaler scaler,
    double room,
    RawWidgetsLocalizations l,
  ) {
    final c = part.colors;
    final picked = d.active;
    final h = highlighted;
    final shown =
        picked ??
        (h != null && h.row < d.rows && h.column < d.columns ? h : null);
    final value = picked == null ? null : d.valueAt(picked);
    return Stack(
      clipBehavior: Clip.none,
      children: [
        CustomPaint(
          size: d.size,
          painter: _CellPainter(
            details: d,
            colors: c,
            shades: _shades(part),
            labels: labels,
            scaler: scaler,
            room: room,
            rowLabels: rowLabels,
            columnLabels: columnLabels,
          ),
        ),
        if (shown != null)
          BacklitLitPiece(
            key: ValueKey(shown),
            rect: d.cellRect(shown).deflate(_gap / 2).inflate(2),
            part: part,
            face: BacklitFace(
              fill:
                  part.look.backgroundColor ??
                  _shades(part)[(8 * d.fractionOf(d.valueAt(shown) ?? d.min))
                      .round()
                      .clamp(0, 8)],
              radius: _corner + 2,
              gap: 6,
              touch: 0,
              lamp: part.isPlain ? null : backlitChosenLamp,
              edge: c.ink,
            ),
          ),
        BacklitPlotFocus(part: part, plot: d.grid.deflate(_gap / 2)),
        if (picked != null)
          BacklitReadout(
            part: part,
            anchor: d.cellRect(picked),
            gap: d.activeBy == PointerDeviceKind.touch ? 40 : 8,
            title: [
              if (picked.row < rowLabels.length) rowLabels[picked.row],
              if (picked.column < columnLabels.length)
                columnLabels[picked.column],
            ].join(l.listSeparator),
            rows: [
              BacklitReadoutRow(
                value: value == null
                    ? '–'
                    : valueFormat?.format(value, l) ?? l.formatDecimal(value),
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
      ..add(IntProperty('rows', rowLabels.length))
      ..add(IntProperty('columns', columnLabels.length))
      ..add(StringProperty('semanticLabel', semanticLabel))
      ..add(DoubleProperty('min', min, defaultValue: null))
      ..add(DoubleProperty('max', max, defaultValue: null))
      ..add(DoubleProperty('cellHeight', cellHeight, defaultValue: 28.0))
      ..add(FlagProperty('showLegend', value: showLegend, ifFalse: 'no legend'))
      ..add(
        DiagnosticsProperty<BacklitHeatmapCell>(
          'highlighted',
          highlighted,
          defaultValue: null,
        ),
      )
      ..add(
        DiagnosticsProperty<BacklitStyle>('style', style, defaultValue: null),
      );
  }
}

const double _gap = 4, _corner = 7;

// Nine steps from an opening that is nearly dark to one full of light.
List<Color> _shades(BacklitPart part) {
  final full = backlitSeries(part, 0, 1, steps: 9);
  return [
    for (final (i, color) in full.indexed)
      Color.lerp(part.colors.open, color, 0.12 + 0.11 * i)!,
  ];
}

class _CellPainter extends CustomPainter {
  const _CellPainter({
    required this.details,
    required this.colors,
    required this.shades,
    required this.labels,
    required this.scaler,
    required this.room,
    required this.rowLabels,
    required this.columnLabels,
  });

  final RawHeatmapDetails details;
  final BacklitColors colors;
  final List<Color> shades;
  final TextStyle labels;
  final TextScaler scaler;
  final double room;
  final List<String> rowLabels, columnLabels;

  @override
  void paint(Canvas canvas, Size size) {
    final d = details;
    for (var row = 0; row < d.rows; row++) {
      for (var column = 0; column < d.columns; column++) {
        final cell = BacklitHeatmapCell(row, column);
        final value = d.valueAt(cell);
        final box = RRect.fromRectAndRadius(
          d.cellRect(cell).deflate(_gap / 2),
          const Radius.circular(_corner),
        );
        if (value == null) {
          canvas.drawRRect(
            box.deflate(0.5),
            Paint()
              ..style = PaintingStyle.stroke
              ..color = colors.rule,
          );
          continue;
        }
        canvas.drawRRect(
          box,
          Paint()
            ..color = shades[(8 * d.fractionOf(value)).round().clamp(0, 8)],
        );
      }
    }
    _names(canvas);
  }

  TextPainter _words(String label, {double maxWidth = double.infinity}) =>
      TextPainter(
        text: TextSpan(text: label, style: labels),
        textDirection: details.textDirection,
        textScaler: scaler,
        textAlign: TextAlign.end,
      )..layout(maxWidth: maxWidth);

  void _names(Canvas canvas) {
    final d = details;
    final mirrored = d.textDirection == TextDirection.rtl;
    for (var row = 0; row < math.min(d.rows, rowLabels.length); row++) {
      final words = _words(rowLabels[row], maxWidth: math.max(1, room));
      backlitDrawWords(
        canvas,
        words,
        Offset(
          mirrored ? d.grid.right + 10 : d.grid.left - 10,
          d.cellRect(BacklitHeatmapCell(row, 0)).center.dy,
        ),
        along: mirrored ? 0 : 1,
      );
      words.dispose();
    }
    if (d.rows == 0) return;
    final columns = math.min(d.columns, columnLabels.length);
    final words = [for (var i = 0; i < columns; i++) _words(columnLabels[i])];
    final starts = [
      for (var i = 0; i < columns; i++)
        math.max(
          0.0,
          math.min(
            d.cellRect(BacklitHeatmapCell(0, i)).center.dx - words[i].width / 2,
            d.size.width - words[i].width,
          ),
        ),
    ];
    final step = RawScaleTick.labelStep([
      for (final (i, from) in starts.indexed) (from, from + words[i].width),
    ], gap: 6);
    for (var i = 0; i < columns; i += step) {
      words[i].paint(canvas, Offset(starts[i], d.grid.bottom + 6));
    }
    for (final w in words) {
      w.dispose();
    }
  }

  @override
  bool? hitTest(Offset position) => false;

  @override
  bool shouldRepaint(_CellPainter old) =>
      old.details != details ||
      old.colors != colors ||
      !listEquals(old.shades, shades) ||
      old.labels != labels ||
      old.scaler != scaler ||
      old.room != room ||
      !listEquals(old.rowLabels, rowLabels) ||
      !listEquals(old.columnLabels, columnLabels);
}
