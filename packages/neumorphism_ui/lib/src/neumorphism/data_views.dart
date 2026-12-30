/// Neumorphism's heatmap and scatter chart.
library;

import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/gestures.dart' show PointerDeviceKind;
import 'package:flutter/rendering.dart' show OverflowBoxFit;
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import 'controls.dart';
import 'frames.dart';
import 'helpers/geometry.dart';
import 'helpers/inner_shade.dart';
import 'helpers/kept_shades.dart';
import 'helpers/part_layout.dart' show neumorphicOwnSize;
import 'helpers/moulded.dart';
import 'helpers/relief.dart';
import 'theme.dart';

export 'package:ui_core/ui_core.dart'
    show
        RawChartFormat,
        RawChartInteraction,
        RawChartPoint,
        RawChartPointRef,
        RawChartSeries,
        RawChartValueFormat,
        RawHeatmapCell;

part 'value_pickers.dart';

/// A heatmap: values by row and column, each a square with a larger mark for a
/// larger value, in four steps. Values below zero are red. The pointer, a tap
/// or the arrow keys pick a cell and show its value.
///
/// Its cells are square and fill the width.
///
/// ```dart
/// NeumorphicHeatmap(
///   semanticLabel: 'Commits',
///   values: const [
///     [1, 0, 4],
///     [2, 6, null],
///   ],
///   rowLabels: const ['Mon', 'Tue'],
///   columnLabels: const ['9 AM', '10 AM', '11 AM'],
/// )
/// ```
class NeumorphicHeatmap extends StatelessWidget {
  /// A heatmap of [values], a list for each row.
  const NeumorphicHeatmap({
    super.key,
    required this.values,
    required this.rowLabels,
    required this.columnLabels,
    required this.semanticLabel,
    this.min,
    this.max,
    this.valueFormat,
    this.formatValue,
    this.highlight,
    this.legend = true,
    this.semanticSummary,
    this.emptyLabel,
    this.onActiveCellChanged,
    this.onShowTable,
    this.focusNode,
    this.autofocus = false,
    this.interaction = RawChartInteraction.tapAndDrag,
  });

  /// The values, a list for each row; null where one is missing.
  final List<List<double?>> values;

  /// The names of the rows.
  final List<String> rowLabels;

  /// The names of the columns, below the cells. Only as many as fit are shown.
  final List<String> columnLabels;

  /// The name for a screen reader.
  final String semanticLabel;

  /// The smallest value of the scale; null uses the smallest of [values].
  final double? min;

  /// The largest value of the scale; null uses the largest of [values].
  final double? max;

  /// Writes a value with its unit; null writes the number in the user's
  /// language.
  final RawChartValueFormat? valueFormat;

  /// Writes a value, in place of [valueFormat].
  final RawChartFormat? formatValue;

  /// A cell to mark, such as today. It looks like the picked one.
  final RawHeatmapCell? highlight;

  /// Whether the scale, from the smallest to the largest value, shows below.
  final bool legend;

  /// A sentence about the data, for a screen reader; null makes one from the
  /// data.
  final String? semanticSummary;

  /// The text of a heatmap without values; null says "No results" in the user's
  /// language.
  final String? emptyLabel;

  /// Called with the picked cell, or with null when none is picked any more.
  final ValueChanged<RawHeatmapCell?>? onActiveCellChanged;

  /// Called by a screen reader's "Show data table"; null has no such action.
  /// Show the values in a table, as with `RawChartTable` and
  /// [RawHeatmap.seriesOf].
  final VoidCallback? onShowTable;

  /// The focus node; null creates one.
  final FocusNode? focusNode;

  /// Whether it takes the focus when it first appears.
  final bool autofocus;

  /// What a finger or a click does: it picks a cell, or, with
  /// [RawChartInteraction.dragOnly] or [RawChartInteraction.hoverOnly], a tap
  /// goes to a card round the heatmap. A hovering mouse, the keyboard and a
  /// screen reader always pick.
  final RawChartInteraction interaction;

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    // The row names' gutter is measured again when a font arrives.
    listenable: PaintingBinding.instance.systemFonts,
    builder: (context, _) => _KeptShades(builder: _heatmap),
  );

  Widget _heatmap(BuildContext context, NeumorphicKeptShades? kept) {
    final ink = _NeumorphicDataInk.of(context);
    final direction = Directionality.of(context);
    final scaler = MediaQuery.textScalerOf(context);
    final words = RawWidgetsLocalizations.of(context);
    String say(double v) =>
        formatValue?.call(v) ??
        (valueFormat ?? const RawChartValueFormat()).format(v, words);
    final given = [
      for (final row in values)
        for (final v in row) ?v,
    ];
    if (given.isEmpty) {
      return Semantics(
        container: true,
        label: semanticLabel,
        child: ink.empty(context, emptyLabel, 120),
      );
    }
    final least = min ?? given.reduce(math.min);
    final most = max ?? given.reduce(math.max);
    final rowGutter =
        _widest(rowLabels, ink.label, scaler, direction) + ink.labelGap;
    final line = _lineOf(ink.label, scaler);
    final grid = RawHeatmap(
      values: values,
      rowLabels: rowLabels,
      columnLabels: columnLabels,
      semanticLabel: semanticLabel,
      min: min,
      max: max,
      valueFormat: valueFormat,
      formatValue: formatValue,
      semanticSummary: semanticSummary,
      onActiveCellChanged: onActiveCellChanged,
      onShowTable: onShowTable,
      focusNode: focusNode,
      autofocus: autofocus,
      interaction: interaction,
      padding: EdgeInsetsDirectional.only(
        start: rowGutter,
        top: ink.wellOutset,
        end: ink.wellOutset,
        bottom: line + ink.labelGap,
      ),
      builder: (context, map) {
        final active = map.active;
        final rect = map.activeRect;
        return ink.focusFrame(
          context,
          focused: map.states.contains(WidgetState.focused),
          frame: map.grid,
          mark: rect,
          child: MouseRegion(
            cursor: SystemMouseCursors.precise,
            child: Stack(
              clipBehavior: Clip.none,
              children: [
                neumorphicOwnSize(
                  width: map.size.width,
                  height: map.size.height,
                  child: CustomPaint(
                    painter: _NeumorphicHeatmapPainter(
                      map,
                      ink,
                      scaler,
                      rowLabels: rowLabels,
                      columnLabels: columnLabels,
                      highlight: highlight,
                      kept: kept,
                    ),
                  ),
                ),
                if (active != null && rect != null)
                  if (map.valueAt(active) case final v?)
                    Positioned.fill(
                      child: _Readout(
                        anchor: rect.topCenter,
                        extent: rect.height,
                        lift: map.activeBy == PointerDeviceKind.touch
                            ? 40
                            : ink.gap,
                        child: ink.readout(context, _cellTitle(active), [
                          (null, '', say(v)),
                        ]),
                      ),
                    ),
              ],
            ),
          ),
        );
      },
    );
    if (!legend) return grid;
    return RawChartBounds(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          grid,
          SizedBox(height: ink.gap * 2),
          ExcludeSemantics(
            child: Padding(
              padding: EdgeInsetsDirectional.only(start: rowGutter),
              child: Wrap(
                crossAxisAlignment: WrapCrossAlignment.center,
                spacing: ink.gap,
                runSpacing: ink.gap / 2,
                children: [
                  Text(say(least), style: ink.label),
                  neumorphicOwnSize(
                    width: 5 * ink.swatch + 4 * ink.cellGap,
                    height: ink.swatch,
                    child: CustomPaint(
                      painter: _NeumorphicRampPainter(
                        ink,
                        signed: least < 0 && most > 0,
                        rtl: direction == TextDirection.rtl,
                        kept: kept,
                      ),
                    ),
                  ),
                  Text(say(most), style: ink.label),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  String _cellTitle(RawHeatmapCell cell) => [
    if (cell.row < rowLabels.length) rowLabels[cell.row],
    if (cell.column < columnLabels.length) columnLabels[cell.column],
  ].join(', ');

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(IterableProperty<List<double?>>('values', values))
      ..add(IterableProperty<String>('rowLabels', rowLabels))
      ..add(IterableProperty<String>('columnLabels', columnLabels))
      ..add(StringProperty('semanticLabel', semanticLabel))
      ..add(DoubleProperty('min', min, defaultValue: null))
      ..add(DoubleProperty('max', max, defaultValue: null))
      ..add(
        DiagnosticsProperty<RawChartValueFormat>(
          'valueFormat',
          valueFormat,
          defaultValue: null,
        ),
      )
      ..add(ObjectFlagProperty<RawChartFormat>.has('formatValue', formatValue))
      ..add(
        DiagnosticsProperty<RawHeatmapCell>(
          'highlight',
          highlight,
          defaultValue: null,
        ),
      )
      ..add(FlagProperty('legend', value: legend, ifFalse: 'no legend'))
      ..add(
        StringProperty('semanticSummary', semanticSummary, defaultValue: null),
      )
      ..add(StringProperty('emptyLabel', emptyLabel, defaultValue: null))
      ..add(
        ObjectFlagProperty<ValueChanged<RawHeatmapCell?>>.has(
          'onActiveCellChanged',
          onActiveCellChanged,
        ),
      )
      ..add(ObjectFlagProperty<VoidCallback>.has('onShowTable', onShowTable))
      ..add(
        DiagnosticsProperty<FocusNode>(
          'focusNode',
          focusNode,
          defaultValue: null,
        ),
      )
      ..add(FlagProperty('autofocus', value: autofocus, ifTrue: 'autofocus'))
      ..add(
        EnumProperty<RawChartInteraction>(
          'interaction',
          interaction,
          defaultValue: RawChartInteraction.tapAndDrag,
        ),
      );
  }
}

// Keeps the cells' lights and shades for as long as the heatmap is there. On the web they are drawn anew: they are cheap
// there, and a picture is read back from the chip.
class _KeptShades extends StatefulWidget {
  const _KeptShades({required this.builder});

  final Widget Function(BuildContext context, NeumorphicKeptShades? kept)
  builder;

  @override
  State<_KeptShades> createState() => _KeptShadesState();
}

class _KeptShadesState extends State<_KeptShades> {
  final NeumorphicKeptShades _kept = NeumorphicKeptShades();

  @override
  void dispose() {
    _kept.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) =>
      widget.builder(context, kIsWeb ? null : _kept);
}

class _NeumorphicHeatmapPainter extends CustomPainter {
  _NeumorphicHeatmapPainter(
    this.map,
    this.ink,
    this.scaler, {
    required this.rowLabels,
    required this.columnLabels,
    required this.highlight,
    required this.kept,
  });

  final RawHeatmapDetails map;
  final _NeumorphicDataInk ink;
  final TextScaler scaler;
  final List<String> rowLabels;
  final List<String> columnLabels;
  final RawHeatmapCell? highlight;
  final NeumorphicKeptShades? kept;

  @override
  void paint(Canvas canvas, Size size) {
    if (map.rows == 0 || map.columns == 0) return;
    ink.paintPlot(canvas, map.grid);
    final signed = map.min < 0 && map.max > 0;
    final reach = math.max(map.min.abs(), map.max.abs());
    for (var r = 0; r < map.rows; r++) {
      for (var c = 0; c < map.columns; c++) {
        final cell = RawHeatmapCell(r, c);
        final v = map.valueAt(cell);
        if (v == null) continue;
        ink.paintCell(
          canvas,
          _inset(map.cellRect(cell)),
          map.fractionOf(v),
          signed ? (reach == 0 ? 0.0 : clampDouble(v / reach, -1, 1)) : null,
          kept,
        );
      }
    }
    for (final mark in {?highlight, ?map.active}) {
      if (mark.row >= map.rows || mark.column >= map.columns) continue;
      if (map.valueAt(mark) == null) continue;
      ink.paintCellMark(canvas, _inset(map.cellRect(mark)));
    }
    final rtl = map.textDirection == TextDirection.rtl;
    final cellHeight = map.grid.height / map.rows;
    // Row names at each row's start, as many as their lines leave room for.
    final rowStride = cellHeight <= 0
        ? map.rows
        : math.max(1, (_lineOf(ink.label, scaler) / cellHeight).ceil());
    for (var r = 0; r < map.rows && r < rowLabels.length; r += rowStride) {
      final text = _text(rowLabels[r], ink.label, scaler, map.textDirection);
      final y = map.grid.top + cellHeight * (r + 0.5) - text.height / 2;
      final x = rtl
          ? map.grid.right + ink.labelGap
          : map.grid.left - ink.labelGap - text.width;
      text.paint(canvas, Offset(x, y));
      text.dispose();
    }
    // Column names under the grid, as many as fit side by side.
    _paintFoot(
      canvas,
      [
        for (var c = 0; c < map.columns && c < columnLabels.length; c++)
          (columnLabels[c], map.cellRect(RawHeatmapCell(0, c)).center.dx),
      ],
      top: map.grid.bottom + ink.labelGap,
      from: map.grid.left,
      to: size.width,
      gap: ink.gap,
      style: ink.label,
      scaler: scaler,
      direction: map.textDirection,
    );
  }

  Rect _inset(Rect cell) => cell.deflate(ink.cellGap / 2);

  @override
  bool shouldRepaint(_NeumorphicHeatmapPainter old) =>
      old.map != map ||
      old.ink != ink ||
      old.scaler != scaler ||
      old.highlight != highlight ||
      old.kept != kept ||
      !listEquals(old.rowLabels, rowLabels) ||
      !listEquals(old.columnLabels, columnLabels);
}

/// The scale of a heatmap: five cells from the smallest value to the largest.
class _NeumorphicRampPainter extends CustomPainter {
  _NeumorphicRampPainter(
    this.ink, {
    required this.signed,
    required this.rtl,
    required this.kept,
  });

  final _NeumorphicDataInk ink;
  final NeumorphicKeptShades? kept;
  final bool signed;

  /// Whether the smallest value is at the right.
  final bool rtl;

  @override
  void paint(Canvas canvas, Size size) {
    for (var i = 0; i < 5; i++) {
      final f = i / 4;
      final rect = Rect.fromLTWH(
        (rtl ? 4 - i : i) * (ink.swatch + ink.cellGap),
        0,
        ink.swatch,
        ink.swatch,
      );
      ink.paintCell(canvas, rect, f, signed ? f * 2 - 1 : null, kept);
    }
  }

  @override
  bool shouldRepaint(_NeumorphicRampPainter old) =>
      old.ink != ink ||
      old.signed != signed ||
      old.rtl != rtl ||
      old.kept != kept;
}

/// A scatter chart: a point for each pair of values. Each series has its own
/// colour and its own mark.
///
/// The pointer, a tap or the arrow keys pick the nearest point and show its
/// values. The points are sorted by x, and [RawChartPointRef.index] counts them
/// in that order.
///
/// ```dart
/// NeumorphicScatterChart(
///   semanticLabel: 'Height and weight',
///   series: const [
///     RawChartSeries(label: 'Cats', points: [
///       RawChartPoint(2.1, 3.9),
///       RawChartPoint(2.6, 4.4),
///     ]),
///   ],
/// )
/// ```
class NeumorphicScatterChart extends StatelessWidget {
  /// A scatter chart of [series].
  const NeumorphicScatterChart({
    super.key,
    required this.series,
    required this.semanticLabel,
    this.height = 220,
    this.formatX,
    this.formatY,
    this.valueFormat,
    this.semanticSummary,
    this.emptyLabel,
    this.onActivePointChanged,
    this.onShowTable,
    this.focusNode,
    this.autofocus = false,
    this.interaction = RawChartInteraction.tapAndDrag,
  });

  /// The series of points.
  final List<RawChartSeries> series;

  /// The name for a screen reader.
  final String semanticLabel;

  /// The height of the chart with its labels. The names of several series are
  /// below that.
  final double height;

  /// Writes an x value; null writes the number in the user's language.
  final RawChartFormat? formatX;

  /// Writes a y value, in place of [valueFormat].
  final RawChartFormat? formatY;

  /// Writes a y value with its unit; null writes the number in the user's
  /// language.
  final RawChartValueFormat? valueFormat;

  /// A sentence about the data, for a screen reader; null makes one from the
  /// data.
  final String? semanticSummary;

  /// The text of a chart without points; null says "No results" in the user's
  /// language.
  final String? emptyLabel;

  /// Called with the picked point, or with null when none is picked any more.
  final ValueChanged<RawChartPointRef?>? onActivePointChanged;

  /// Called by a screen reader's "Show data table"; null has no such action.
  final VoidCallback? onShowTable;

  /// The focus node; null creates one.
  final FocusNode? focusNode;

  /// Whether it takes the focus when it first appears.
  final bool autofocus;

  /// What a finger or a click does: it picks a point, or, with
  /// [RawChartInteraction.dragOnly] or [RawChartInteraction.hoverOnly], a tap
  /// goes to a card round the chart. A hovering mouse, the keyboard and a
  /// screen reader always pick.
  final RawChartInteraction interaction;

  @override
  Widget build(BuildContext context) {
    final ink = _NeumorphicDataInk.of(context);
    final direction = Directionality.of(context);
    final scaler = MediaQuery.textScalerOf(context);
    final words = RawWidgetsLocalizations.of(context);
    final ordered = [
      for (final s in series)
        RawChartSeries(
          label: s.label,
          points: [...s.points]..sort((a, b) => a.x.compareTo(b.x)),
        ),
    ];
    if (!ordered.any((s) => s.points.any((p) => p.y != null))) {
      return Semantics(
        container: true,
        label: semanticLabel,
        child: ink.empty(context, emptyLabel, height),
      );
    }
    String sayX(double x) =>
        formatX?.call(x) ?? const RawChartValueFormat().format(x, words);
    String sayY(double y) =>
        formatY?.call(y) ??
        (valueFormat ?? const RawChartValueFormat()).format(y, words);
    final line = _lineOf(ink.figure, scaler);
    final many = ordered.length > 1;
    final chart = SizedBox(
      height: height,
      child: RawChart(
        series: ordered,
        semanticLabel: semanticLabel,
        picking: RawChartPicking.nearest,
        yIncludesZero: false,
        formatX: formatX,
        formatY: formatY,
        valueFormat: valueFormat,
        semanticSummary: semanticSummary,
        onActivePointChanged: onActivePointChanged,
        onShowTable: onShowTable,
        focusNode: focusNode,
        autofocus: autofocus,
        interaction: interaction,
        padding: EdgeInsetsDirectional.fromSTEB(
          0,
          math.max(line / 2 + ink.markRadius * 2, ink.wellOutset),
          math.max(line / 2, ink.wellOutset),
          line + ink.labelGap,
        ),
        yLabelGutter: (ticks) =>
            RawScaleTick.widestLabel(
              ticks,
              style: ink.figure,
              textScaler: scaler,
              textDirection: direction,
            ) +
            ink.labelGap,
        builder: (context, chart) {
          final active = chart.active;
          final at = chart.activePosition;
          return ink.focusFrame(
            context,
            focused: chart.states.contains(WidgetState.focused),
            frame: chart.plotArea,
            mark: at == null ? null : Rect.fromCircle(center: at, radius: 0),
            child: MouseRegion(
              cursor: SystemMouseCursors.precise,
              child: Stack(
                clipBehavior: Clip.none,
                children: [
                  neumorphicOwnSize(
                    width: chart.size.width,
                    height: chart.size.height,
                    child: CustomPaint(
                      painter: _NeumorphicScatterPainter(
                        chart,
                        ink,
                        scaler,
                        many: many,
                      ),
                    ),
                  ),
                  if (active != null && at != null)
                    if (chart.series[active.series].points[active.index]
                        case RawChartPoint(:final x, :final y?))
                      Positioned.fill(
                        child: _Readout(
                          anchor: at,
                          lift: chart.activeBy == PointerDeviceKind.touch
                              ? 40
                              : ink.markRadius * 2 + ink.gap,
                          child: ink.readout(context, sayX(x), [
                            (
                              many ? active.series : null,
                              ordered[active.series].label,
                              sayY(y),
                            ),
                          ]),
                        ),
                      ),
                ],
              ),
            ),
          );
        },
      ),
    );
    return RawChartBounds(
      plotHeight: height,
      child: !many
          ? chart
          : Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Flexible(child: chart),
                SizedBox(height: ink.gap * 2),
                ExcludeSemantics(
                  child: Wrap(
                    spacing: ink.gap * 3,
                    runSpacing: ink.gap,
                    children: [
                      for (var s = 0; s < ordered.length; s++)
                        Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            neumorphicOwnSize(
                              width: ink.markRadius * 2 + 4,
                              height: ink.markRadius * 2 + 4,
                              child: CustomPaint(
                                painter: _NeumorphicKeyPainter(ink, s),
                              ),
                            ),
                            SizedBox(width: ink.gap),
                            Flexible(
                              child: Text(ordered[s].label, style: ink.label),
                            ),
                          ],
                        ),
                    ],
                  ),
                ),
              ],
            ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(IterableProperty<RawChartSeries>('series', series))
      ..add(StringProperty('semanticLabel', semanticLabel))
      ..add(DoubleProperty('height', height, defaultValue: 220.0))
      ..add(ObjectFlagProperty<RawChartFormat>.has('formatX', formatX))
      ..add(ObjectFlagProperty<RawChartFormat>.has('formatY', formatY))
      ..add(
        DiagnosticsProperty<RawChartValueFormat>(
          'valueFormat',
          valueFormat,
          defaultValue: null,
        ),
      )
      ..add(
        StringProperty('semanticSummary', semanticSummary, defaultValue: null),
      )
      ..add(StringProperty('emptyLabel', emptyLabel, defaultValue: null))
      ..add(
        ObjectFlagProperty<ValueChanged<RawChartPointRef?>>.has(
          'onActivePointChanged',
          onActivePointChanged,
        ),
      )
      ..add(ObjectFlagProperty<VoidCallback>.has('onShowTable', onShowTable))
      ..add(
        DiagnosticsProperty<FocusNode>(
          'focusNode',
          focusNode,
          defaultValue: null,
        ),
      )
      ..add(FlagProperty('autofocus', value: autofocus, ifTrue: 'autofocus'))
      ..add(
        EnumProperty<RawChartInteraction>(
          'interaction',
          interaction,
          defaultValue: RawChartInteraction.tapAndDrag,
        ),
      );
  }
}

class _NeumorphicScatterPainter extends CustomPainter {
  _NeumorphicScatterPainter(
    this.chart,
    this.ink,
    this.scaler, {
    required this.many,
  });

  final RawChartDetails chart;
  final _NeumorphicDataInk ink;
  final TextScaler scaler;
  final bool many;

  @override
  void paint(Canvas canvas, Size size) {
    final plot = chart.plotArea;
    final rtl = chart.textDirection == TextDirection.rtl;
    ink.paintPlot(canvas, plot);
    final yStride = _tickStride(chart.yTicks, _lineOf(ink.figure, scaler));
    for (final (i, tick) in chart.yTicks.indexed) {
      ink.paintRule(canvas, plot, tick.position);
      if (i % yStride != 0) continue;
      final text = _text(tick.label, ink.figure, scaler, chart.textDirection);
      final x = rtl
          ? plot.right + ink.labelGap
          : plot.left - ink.labelGap - text.width;
      text.paint(canvas, Offset(x, tick.position - text.height / 2));
      text.dispose();
    }
    _paintFoot(
      canvas,
      [for (final tick in chart.xTicks) (tick.label, tick.position)],
      top: plot.bottom + ink.labelGap,
      from: 0,
      to: size.width,
      gap: ink.gap,
      style: ink.figure,
      scaler: scaler,
      direction: chart.textDirection,
    );
    ink.paintBaseline(canvas, plot);
    final active = chart.active;
    for (var s = 0; s < chart.series.length; s++) {
      final points = chart.series[s].points;
      for (var i = 0; i < points.length; i++) {
        final ref = RawChartPointRef(s, i);
        if (points[i].y == null || ref == active) continue;
        ink.paintMark(
          canvas,
          chart.positionOf(ref),
          many ? s : 0,
          picked: false,
        );
      }
    }
    if (active != null &&
        chart.series[active.series].points[active.index].y != null) {
      final at = chart.positionOf(active);
      ink.paintGuides(canvas, plot, at);
      ink.paintMark(canvas, at, many ? active.series : 0, picked: true);
    }
  }

  @override
  bool shouldRepaint(_NeumorphicScatterPainter old) =>
      old.chart != chart ||
      old.ink != ink ||
      old.scaler != scaler ||
      old.many != many;
}

/// Draws the mark of a series beside its name.
class _NeumorphicKeyPainter extends CustomPainter {
  _NeumorphicKeyPainter(this.ink, this.series);

  final _NeumorphicDataInk ink;
  final int series;

  @override
  void paint(Canvas canvas, Size size) =>
      ink.paintMark(canvas, size.center(Offset.zero), series, picked: false);

  @override
  bool shouldRepaint(_NeumorphicKeyPainter old) =>
      old.ink != ink || old.series != series;
}

/// Puts a value above [anchor], or below it when there is no space, and inside
/// the box.
class _Readout extends StatelessWidget {
  const _Readout({
    required this.anchor,
    required this.lift,
    this.extent = 0,
    required this.child,
  });

  final Offset anchor;
  final double lift;

  /// How far the mark reaches below [anchor], so that a value below doesn't
  /// cover it.
  final double extent;
  final Widget child;

  @override
  Widget build(BuildContext context) => IgnorePointer(
    child: ExcludeSemantics(
      child: CustomSingleChildLayout(
        delegate: _ReadoutLayout(anchor, lift, extent),
        child: child,
      ),
    ),
  );
}

class _ReadoutLayout extends SingleChildLayoutDelegate {
  _ReadoutLayout(this.anchor, this.lift, this.extent);

  final Offset anchor;
  final double lift;
  final double extent;

  // A readout may be wider than a small grid: it then stands centred over
  // it, past its edges.
  @override
  BoxConstraints getConstraintsForChild(BoxConstraints constraints) =>
      BoxConstraints(maxWidth: math.max(constraints.maxWidth, 240));

  @override
  Offset getPositionForChild(Size size, Size child) {
    final x = child.width > size.width
        ? (size.width - child.width) / 2
        : clampDouble(anchor.dx - child.width / 2, 0, size.width - child.width);
    var y = anchor.dy - lift - child.height;
    if (y < 0) {
      y = math.min(
        anchor.dy + extent + lift,
        math.max(0.0, size.height - child.height),
      );
    }
    return Offset(x, y);
  }

  @override
  bool shouldRelayout(_ReadoutLayout old) =>
      old.anchor != anchor || old.lift != lift || old.extent != extent;
}

TextPainter _text(
  String text,
  TextStyle style,
  TextScaler scaler,
  TextDirection direction,
) => TextPainter(
  text: TextSpan(text: text, style: style),
  textDirection: direction,
  textScaler: scaler,
  maxLines: 1,
)..layout();

/// How many of [ticks] share one number, so that numbers with a height of
/// [line] don't touch.
int _tickStride(List<RawScaleTick> ticks, double line) {
  if (ticks.length < 2) return 1;
  final pitch = (ticks[1].position - ticks[0].position).abs();
  return pitch <= 0 ? ticks.length : math.max(1, (line / pitch).ceil());
}

/// Draws [names] below a plot at [top], each centred on its position. If they
/// would be closer than [gap], only every second or third one shows.
void _paintFoot(
  Canvas canvas,
  List<(String, double)> names, {
  required double top,
  required double from,
  required double to,
  required double gap,
  required TextStyle style,
  required TextScaler scaler,
  required TextDirection direction,
}) {
  final texts = [
    for (final (name, _) in names) _text(name, style, scaler, direction),
  ];
  final lefts = [
    for (final (i, (_, centre)) in names.indexed)
      clampDouble(
        centre - texts[i].width / 2,
        math.min(from, to - texts[i].width),
        math.max(0.0, to - texts[i].width),
      ),
  ];
  final stride = RawScaleTick.labelStep([
    for (final (i, left) in lefts.indexed) (left, left + texts[i].width),
  ], gap: gap);
  for (var i = 0; i < names.length; i += stride) {
    texts[i].paint(canvas, Offset(lefts[i], top));
  }
  for (final text in texts) {
    text.dispose();
  }
}

double _widest(
  List<String> texts,
  TextStyle style,
  TextScaler scaler,
  TextDirection direction,
) {
  var widest = 0.0;
  for (final t in texts) {
    final text = _text(t, style, scaler, direction);
    widest = math.max(widest, text.width);
    text.dispose();
  }
  return widest.ceilToDouble();
}

double _lineOf(TextStyle style, TextScaler scaler) =>
    (scaler.scale(style.fontSize ?? 14) * (style.height ?? 1.3)).ceilToDouble();

class _NeumorphicDataInk {
  _NeumorphicDataInk._(this.theme, this.flat)
    : elevation = neumorphicElevation(
        theme,
        neumorphicStyleOf(const [], const {}),
      );

  factory _NeumorphicDataInk.of(BuildContext context) => _NeumorphicDataInk._(
    NeumorphicTheme.of(context),
    NeumorphicFlatScope.of(context),
  );

  final NeumorphicThemeData theme;

  /// Whether everything is drawn without light and shadow, with an outline
  /// instead.
  final bool flat;

  final NeumorphicReliefDepth elevation;

  NeumorphicColors get c => theme.colors;

  TextStyle get figure => theme.textTheme.micro.tabular;
  TextStyle get label => theme.textTheme.micro;
  TextStyle get caption => theme.textTheme.caption;

  // The well's padding round the plot.
  static const double _margin = 14;

  // How far the well stands out round the plot: the chart keeps that room, so
  // the well ends at the chart's own edge.
  double get wellOutset => _margin;

  double get gap => 8;

  // The scales' labels stand clear of the well round the plot.
  double get labelGap => _margin + gap;
  double get markRadius => 7;
  double get cellGap => 4;
  double get swatch => 14;

  // A series' ink, from the pigment towards the words, each at least 3:1 on
  // the wall and in the well, light and dark mode.
  Color _ink(int series) {
    final base = switch (series % 3) {
      0 => c.mark,
      1 => Color.lerp(c.mark, c.text, .5)!,
      _ => c.textSecondary,
    };
    var ink = base;
    for (var step = 1; step <= 10 && !_clear(ink); step++) {
      ink = Color.lerp(base, c.text, step / 10)!;
    }
    return ink;
  }

  bool _clear(Color ink) =>
      [c.background, c.wellStart, c.wellEnd].every((ground) {
        final a = ink.computeLuminance(), b = ground.computeLuminance();
        return (math.max(a, b) + .05) / (math.min(a, b) + .05) >= 3;
      });

  // A knob raised out of the surface in [ink]; picked, it stands higher.
  void _knob(
    Canvas canvas,
    Path shape,
    Color ink, {
    required bool picked,
    NeumorphicKeptShades? kept,
  }) {
    final box = shape.getBounds();
    neumorphicPaintRaised(
      canvas,
      shape,
      c,
      light: picked
          ? (const Offset(-2.5, -2.5), 5)
          : (const Offset(-1.5, -1.5), 3),
      dark: picked ? (const Offset(3, 3), 6) : (const Offset(2, 2), 4),
      surface: neumorphicLinearGradient(box, 145, [
        Color.lerp(ink, c.highlight, .18)!,
        ink,
      ]),
      base: ink,
      flat: flat,
      elevation: elevation,
      kept: kept,
    );
    if (flat) canvas.drawPath(shape, neumorphicStrokePaint(c.edge, 1));
  }

  // The plot is the chart's well (drawn by [focusFrame]).
  void paintPlot(Canvas canvas, Rect plot) {}

  // The crease hairline across the well.
  void paintRule(Canvas canvas, Rect plot, double y) => canvas.drawLine(
    Offset(plot.left, y),
    Offset(plot.right, y),
    neumorphicStrokePaint(c.crease, 1),
  );

  // No hard baseline: the marks stand in the well.
  void paintBaseline(Canvas canvas, Rect plot) {}

  // A raised knob per point in the series' ink: round, then a rounded
  // square, then round with a dimple, so a series reads apart without its
  // colour. The picked one stands higher.
  void paintMark(
    Canvas canvas,
    Offset centre,
    int series, {
    required bool picked,
  }) {
    final r = picked ? 7.0 : 5.5;
    final box = Rect.fromCircle(center: centre, radius: r);
    final shape = switch (series % 3) {
      1 =>
        Path()..addRRect(
          RRect.fromRectAndRadius(box.deflate(.5), Radius.circular(r * .4)),
        ),
      _ => Path()..addOval(box),
    };
    _knob(canvas, shape, _ink(series), picked: picked);
    if (series % 3 == 2) {
      canvas.drawCircle(centre, r * .35, neumorphicFillPaint(c.background));
    }
  }

  void paintGuides(Canvas canvas, Rect plot, Offset at) => canvas.drawLine(
    Offset(at.dx, plot.top),
    Offset(at.dx, plot.bottom),
    neumorphicStrokePaint(c.textTertiary, 1),
  );

  double _corner(Rect cell) =>
      math.min(theme.shapes.chip, cell.shortestSide / 4);

  // A dimple pressed into the surface per cell, a raised chip in it scaled to
  // the value in four steps (below zero, on a scale that crosses it, in the
  // danger ink); zero the dimple alone.
  // [kept] blurs the lights and shades of all cells once.
  void paintCell(
    Canvas canvas,
    Rect cell,
    double f,
    double? signed,
    NeumorphicKeptShades? kept,
  ) {
    final dimple = neumorphicRound(
      RRect.fromRectAndRadius(cell, Radius.circular(_corner(cell))),
    );
    neumorphicPaintPressed(
      canvas,
      dimple,
      c,
      light: (const Offset(-1, -1), 2),
      dark: (const Offset(1, 1), 2),
      flat: flat,
      elevation: elevation,
      kept: kept,
    );
    if (flat) canvas.drawPath(dimple, neumorphicStrokePaint(c.quiet, 1));
    final step = ((signed?.abs() ?? f) * 4).ceil() / 4;
    if (step == 0) return;
    final chip = Rect.fromCenter(
      center: cell.center,
      width: cell.width * (.3 + .55 * step),
      height: cell.height * (.3 + .55 * step),
    );
    _knob(
      canvas,
      neumorphicRound(
        RRect.fromRectAndRadius(chip, Radius.circular(_corner(chip))),
      ),
      signed != null && signed < 0 ? c.danger : _ink(0),
      picked: false,
      kept: kept,
    );
  }

  // The picked cell lifts out of the grid as a focused surface lifts, with
  // no line round it.
  void paintCellMark(Canvas canvas, Rect cell) => neumorphicPaintFocusLift(
    canvas,
    Path()
      ..addRRect(RRect.fromRectAndRadius(cell, Radius.circular(_corner(cell)))),
    c,
    elevation: elevation,
  );

  Widget readout(
    BuildContext context,
    String title,
    List<(int?, String, String)> rows,
  ) => NeumorphicSurface(
    cast: NeumorphicSurfaceLevel.part,
    themeStyle: theme.tooltipStyle,
    radius: theme.shapes.chip,
    outlined: true,
    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        if (title.isNotEmpty) Text(title, style: figure),
        for (final (series, name, value) in rows)
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (series != null) ...[
                neumorphicOwnSize(
                  width: swatch,
                  height: swatch,
                  child: CustomPaint(
                    painter: _NeumorphicKeyPainter(this, series),
                  ),
                ),
                const SizedBox(width: 6),
              ],
              Flexible(
                child: Text(
                  name.isEmpty ? value : '$name  $value',
                  style: theme.textTheme.caption.tabular.copyWith(
                    color: c.text,
                  ),
                ),
              ),
            ],
          ),
      ],
    ),
  );

  // The chart lies in the look's well; keyboard focus lifts the plot, as it
  // lifts every surface of the look.
  Widget focusFrame(
    BuildContext context, {
    required bool focused,
    required Rect frame,
    Rect? mark,
    required Widget child,
  }) => Stack(
    clipBehavior: Clip.none,
    children: [
      Positioned.fromRect(
        rect: frame.inflate(_margin),
        child: NeumorphicWell(
          padding: const EdgeInsets.all(_margin),
          child: NeumorphicTapSurface(
            states: {if (focused) WidgetState.focused},
            padToTarget: false,
            pressRelief: false,
            child: const SizedBox.expand(),
          ),
        ),
      ),
      child,
    ],
  );

  Widget empty(BuildContext context, String? words, double height) => SizedBox(
    height: height,
    child: NeumorphicWell(
      child: Center(
        child: Text(
          words ?? RawWidgetsLocalizations.of(context).noResultsLabel,
          textAlign: TextAlign.center,
          style: caption,
        ),
      ),
    ),
  );

  // The ruler and the dial.

  double get tickSpacing => 10;

  // How far the look's frame stands round the ruler's scale.
  double get frameOutset => _margin;
  double get offOpacity => 0.45;
  bool get rulerFade => true;

  double tickLength({required bool major}) => major ? 16 : 8;

  // How far down the scale its numbers start: past the indicator's foot, so it
  // never stands on the number it picks.
  double get numberTop => 24;

  // A tick: a crease in the well, the numbered ones in the quiet text ink.
  void paintTick(
    Canvas canvas,
    Size size, {
    required bool major,
    required double distance,
  }) => canvas.drawLine(
    Offset(size.width / 2, 0),
    Offset(size.width / 2, size.height),
    neumorphicStrokePaint(major ? c.textTertiary : c.crease, major ? 1.5 : 1),
  );

  // The indicator: a raised pill in the pigment standing in the well; the
  // danger ink in error.
  void paintIndicator(
    Canvas canvas,
    Rect scale, {
    required bool error,
    bool focused = false,
  }) => _knob(
    canvas,
    Path()..addRRect(
      RRect.fromRectAndRadius(
        Rect.fromCenter(
          center: Offset(scale.center.dx, scale.top + 11),
          width: 8,
          height: 22,
        ),
        const Radius.circular(4),
      ),
    ),
    error ? c.danger : c.mark,
    picked: true,
  );

  TextStyle rulerReading({required bool error}) =>
      theme.textTheme.title.tabular.copyWith(color: error ? c.danger : c.text);
}
