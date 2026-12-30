/// A gauge, a heatmap and a scatter chart on a display, with the pickers
/// in value_pickers.dart.
library;

import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/gestures.dart' show PointerDeviceKind;
import 'package:flutter/rendering.dart' show OverflowBoxFit;
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import 'surface.dart';
import 'theme.dart';
import 'parts/on_glass.dart';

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

/// A gauge with a needle, lights along the scale up to the value, and the value
/// as a number below. With [low], [high] and [optimum], a value in the worst
/// part of the scale is red.
///
/// A screen reader reads [semanticLabel], or [label], and the value as
/// [valueFormat] writes it, or as a percentage of the scale. Where text runs
/// from right to left the scale does too.
///
/// ```dart
/// StudioGauge(
///   value: 72,
///   max: 120,
///   high: 100,
///   label: 'Speed',
///   valueFormat: const RawChartValueFormat(suffix: ' km/h'),
/// )
/// ```
class StudioGauge extends StatelessWidget {
  /// A gauge from [min] to [max], at [value].
  const StudioGauge({
    super.key,
    required this.value,
    this.min = 0,
    this.max = 1,
    this.low,
    this.high,
    this.optimum,
    this.label,
    this.valueFormat,
    this.tickCount = 5,
    this.size = 160,
    this.semanticLabel,
    this.semanticValue,
  }) : assert(min <= max, 'min passes max');

  /// The value. One outside of the scale is shown at its end.
  final double value;

  /// The least value of the scale.
  final double min;

  /// The largest value of the scale.
  final double max;

  /// Values below this are low; null has no low part.
  final double? low;

  /// Values above this are high; null has no high part.
  final double? high;

  /// The best value, which decides which part of the scale is good; null takes
  /// the middle.
  final double? optimum;

  /// What it measures, below the value.
  final String? label;

  /// Writes the value and the ends of the scale, with their unit; null writes a
  /// percentage of the scale.
  final RawChartValueFormat? valueFormat;

  /// About how many marks the scale has.
  final int tickCount;

  /// The width and height.
  final double size;

  /// The name for a screen reader; null uses [label].
  final String? semanticLabel;

  /// The value as a screen reader says it; null uses [valueFormat].
  final String? semanticValue;

  @override
  Widget build(BuildContext context) {
    final ink = _StudioDataInk.of(context);
    final scaler = MediaQuery.textScalerOf(context);
    final label = this.label;
    final words = RawWidgetsLocalizations.of(context);
    final format = valueFormat;
    // The scale's ends as the reading is written: in its unit, else as a
    // share of the scale.
    final ends = format == null
        ? (words.formatPercent(0), words.formatPercent(1))
        : (format.format(min, words), format.format(max, words));
    return RawGauge(
      value: value,
      min: min,
      max: max,
      low: low,
      high: high,
      optimum: optimum,
      tickCount: tickCount,
      valueFormat: valueFormat,
      semanticLabel: semanticLabel ?? label,
      semanticValue: semanticValue,
      builder: (context, gauge) => FittedBox(
        fit: BoxFit.scaleDown,
        alignment: Alignment.topCenter,
        child: SizedBox.square(
          dimension: size,
          child: CustomPaint(
            painter: _StudioGaugePainter(gauge, ink, scaler, ends),
            child: Padding(
              padding: ink.gaugeInner(size),
              child: _StudioArcWords(
                reading: format == null
                    ? words.formatPercent(gauge.fraction)
                    : gauge.valueLabel,
                readingStyle: ink.readingOf(gauge),
                label: label,
                labelStyle: ink.caption,
              ),
            ),
          ),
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
      ..add(StringProperty('label', label, defaultValue: null))
      ..add(
        DiagnosticsProperty<RawChartValueFormat>(
          'valueFormat',
          valueFormat,
          defaultValue: null,
        ),
      )
      ..add(IntProperty('tickCount', tickCount, defaultValue: 5))
      ..add(DoubleProperty('size', size, defaultValue: 160.0))
      ..add(StringProperty('semanticLabel', semanticLabel, defaultValue: null))
      ..add(StringProperty('semanticValue', semanticValue, defaultValue: null));
  }
}

// The reading in the middle of an arc over what it measures. The reading
// shrinks to stay inside the arc, the label never under its own size: a long
// one wraps onto a second line where there is room for it and ends in an
// ellipsis.
class _StudioArcWords extends StatelessWidget {
  const _StudioArcWords({
    required this.reading,
    required this.readingStyle,
    required this.label,
    required this.labelStyle,
  });

  // The value, written.
  final String reading;

  // The reading's style.
  final TextStyle readingStyle;

  // What it measures; null, the reading alone.
  final String? label;

  // The label's style.
  final TextStyle labelStyle;

  @override
  Widget build(BuildContext context) {
    final number = FittedBox(
      fit: BoxFit.scaleDown,
      child: Text(reading, maxLines: 1, style: readingStyle),
    );
    final label = this.label;
    if (label == null) return Center(child: number);
    final ambient = DefaultTextStyle.of(context);
    final scaler = MediaQuery.textScalerOf(context);
    Size sizeOf(
      String text,
      TextStyle style,
      TextScaler scaler, {
      int lines = 1,
      double width = double.infinity,
    }) {
      final painter = TextPainter(
        text: TextSpan(text: text, style: ambient.style.merge(style)),
        textDirection: Directionality.of(context),
        textScaler: scaler,
        maxLines: lines,
        textHeightBehavior:
            DefaultTextHeightBehavior.maybeOf(context) ??
            ambient.textHeightBehavior,
      )..layout(maxWidth: width);
      final size = painter.size;
      painter.dispose();
      return size;
    }

    return LayoutBuilder(
      builder: (context, box) {
        final room = box.biggest;
        // The label grows with the reader's text while its longest word fits
        // and a line of it leaves the reading half the room.
        final line = sizeOf(label, labelStyle, TextScaler.noScaling).height;
        final word = label
            .split(' ')
            .map((w) => sizeOf(w, labelStyle, TextScaler.noScaling).width)
            .reduce(math.max);
        final grown = scaler.clamp(
          maxScaleFactor: math.max(
            1,
            math.min(room.height / 2 / line, room.width / word),
          ),
        );
        final one = sizeOf(label, labelStyle, grown);
        final two = sizeOf(
          label,
          labelStyle,
          grown,
          lines: 2,
          width: room.width,
        ).height;
        final figure = sizeOf(reading, readingStyle, scaler);
        final tall = figure.height * math.min(1, room.width / figure.width);
        final wraps =
            one.width > room.width &&
            word <= room.width &&
            room.height - two >= math.min(tall, room.height * 0.4);
        return Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ConstrainedBox(
                constraints: BoxConstraints(
                  maxHeight: math.max(
                    0,
                    room.height - (wraps ? two : one.height),
                  ),
                ),
                child: number,
              ),
              Text(
                label,
                maxLines: wraps ? 2 : 1,
                overflow: TextOverflow.ellipsis,
                textAlign: TextAlign.center,
                textScaler: grown,
                style: labelStyle,
              ),
            ],
          ),
        );
      },
    );
  }
}

class _StudioGaugePainter extends CustomPainter {
  _StudioGaugePainter(this.gauge, this.ink, this.scaler, this.ends);

  final RawGaugeDetails gauge;
  final _StudioDataInk ink;
  final TextScaler scaler;

  /// The ends of the scale as text.
  final (String, String) ends;

  @override
  void paint(Canvas canvas, Size size) {
    ink.paintGauge(canvas, size, gauge);
    // The scale's ends, written under the arc's ends.
    final centre = size.center(Offset.zero);
    final radius = ink.gaugeRadius(size);
    // The ends keep off the glass's edge.
    const rim = 4.0;
    // Both at one size: large text that would run the two into each other is
    // drawn as large as fits, each in its half of the box.
    final texts = [
      for (final written in [ends.$1, ends.$2])
        TextPainter(
          text: TextSpan(text: written, style: ink.figure),
          textDirection: TextDirection.ltr,
          textScaler: scaler,
          maxLines: 1,
        )..layout(),
    ];
    final half = (size.width - ink.gap) / 2 - rim;
    final widest = math.max(texts[0].width, texts[1].width);
    if (widest > half) {
      final own = ink.figure.fontSize ?? 14;
      final fit = TextScaler.linear(scaler.scale(own) / own * half / widest);
      for (final text in texts) {
        text
          ..textScaler = fit
          ..layout();
      }
    }
    for (final (value, text) in [
      (gauge.min, texts[0]),
      (gauge.max, texts[1]),
    ]) {
      final end =
          centre + RawGaugeDetails.offsetOf(gauge.angleOf(value), radius);
      final at = Offset(
        clampDouble(
          end.dx - text.width / 2,
          rim,
          math.max(rim, size.width - text.width - rim),
        ),
        math.min(end.dy + ink.gap, size.height - text.height - rim),
      );
      text
        ..paint(canvas, at)
        ..dispose();
    }
  }

  @override
  bool shouldRepaint(_StudioGaugePainter old) =>
      old.gauge != gauge ||
      old.ink != ink ||
      old.scaler != scaler ||
      old.ends != ends;
}

/// A heatmap: values by row and column, each a small light that is brighter for
/// a larger value, in four steps. Zero is off, and values below zero are red.
/// The picked cell and [highlight] have a light round them.
///
/// A mouse, a tap, a finger that slides along a row or the arrow keys pick a
/// cell, whose value then shows above it. Escape lets it go. A screen reader
/// reads [semanticLabel] with a sentence about the data, or the picked cell.
///
/// ```dart
/// StudioHeatmap(
///   semanticLabel: 'Commits',
///   values: const [
///     [1, 0, 4],
///     [2, 6, null],
///   ],
///   rowLabels: const ['Mon', 'Tue'],
///   columnLabels: const ['9 AM', '10 AM', '11 AM'],
/// )
/// ```
class StudioHeatmap extends StatelessWidget {
  /// A heatmap of [values], a list for each row.
  const StudioHeatmap({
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

  /// The names of the columns, below the cells. Only as many show as fit.
  final List<String> columnLabels;

  /// The name for a screen reader.
  final String semanticLabel;

  /// The least value of the scale; null uses the least of [values].
  final double? min;

  /// The largest value of the scale; null uses the largest of [values].
  final double? max;

  /// Writes a value with its unit; null writes the number in the user's
  /// language.
  final RawChartValueFormat? valueFormat;

  /// Writes a value, in place of [valueFormat].
  final RawChartFormat? formatValue;

  /// A cell to mark, as today or the current hour. It looks as a picked one
  /// does.
  final RawHeatmapCell? highlight;

  /// Whether the scale from the least to the largest value shows below.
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
  /// goes to a card round it. The pointer, the keyboard and a screen reader can
  /// always pick.
  final RawChartInteraction interaction;

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    // The row names' gutter is measured again when a font arrives.
    listenable: PaintingBinding.instance.systemFonts,
    builder: (context, _) => _heatmap(context),
  );

  Widget _heatmap(BuildContext context) {
    final ink = _StudioDataInk.of(context);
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
        _widest(rowLabels, ink.label, scaler, direction) + ink.gap;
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
        start: rowGutter + ink.wellInset,
        top: ink.wellInset,
        end: ink.wellInset,
        bottom: line + ink.gap + ink.wellInset,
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
                CustomPaint(
                  size: map.size,
                  painter: _StudioHeatmapPainter(
                    map,
                    ink,
                    scaler,
                    rowLabels: rowLabels,
                    columnLabels: columnLabels,
                    highlight: highlight,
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
              padding: EdgeInsetsDirectional.only(
                start: rowGutter + ink.wellInset,
              ),
              child: Wrap(
                crossAxisAlignment: WrapCrossAlignment.center,
                spacing: ink.gap,
                runSpacing: ink.gap / 2,
                children: [
                  Text(say(least), style: ink.legend),
                  CustomPaint(
                    size: Size(5 * ink.swatch + 4 * ink.cellGap, ink.swatch),
                    painter: _StudioRampPainter(
                      ink,
                      signed: least < 0 && most > 0,
                      rtl: direction == TextDirection.rtl,
                    ),
                  ),
                  Text(say(most), style: ink.legend),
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
      ..add(IntProperty('rows', values.length))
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

class _StudioHeatmapPainter extends CustomPainter {
  _StudioHeatmapPainter(
    this.map,
    this.ink,
    this.scaler, {
    required this.rowLabels,
    required this.columnLabels,
    required this.highlight,
  });

  final RawHeatmapDetails map;
  final _StudioDataInk ink;
  final TextScaler scaler;
  final List<String> rowLabels;
  final List<String> columnLabels;
  final RawHeatmapCell? highlight;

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
          ? map.grid.right + ink.gap
          : map.grid.left - ink.gap - text.width;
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
      top: map.grid.bottom + ink.gap,
      from: map.grid.left,
      to: size.width - ink.wellInset,
      gap: ink.gap,
      style: ink.label,
      scaler: scaler,
      direction: map.textDirection,
    );
  }

  Rect _inset(Rect cell) => cell.deflate(ink.cellGap / 2);

  @override
  bool shouldRepaint(_StudioHeatmapPainter old) =>
      old.map != map ||
      old.ink != ink ||
      old.scaler != scaler ||
      old.highlight != highlight ||
      !listEquals(old.rowLabels, rowLabels) ||
      !listEquals(old.columnLabels, columnLabels);
}

/// The scale of a heatmap: five cells from the least value to the largest.
class _StudioRampPainter extends CustomPainter {
  _StudioRampPainter(this.ink, {required this.signed, required this.rtl});

  final _StudioDataInk ink;
  final bool signed;

  /// Whether the least value stands at the right.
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
      ink.paintCell(canvas, rect, f, signed ? f * 2 - 1 : null);
    }
  }

  @override
  bool shouldRepaint(_StudioRampPainter old) =>
      old.ink != ink || old.signed != signed || old.rtl != rtl;
}

/// A scatter chart: a point for each pair of values. Each series has its own
/// colour and its own mark: a dot, a ring or a square. The values of the picked
/// point show above it.
///
/// A mouse picks the nearest point, and so do a tap and a finger that slides.
/// Left and right go through the points of a series, up and down change it. A
/// screen reader reads [semanticLabel] with a sentence about the data, or the
/// picked point. [RawChartPointRef.index] counts the points in the order of x.
///
/// ```dart
/// StudioScatterChart(
///   semanticLabel: 'Height and weight',
///   series: const [
///     RawChartSeries(label: 'Cats', points: [
///       RawChartPoint(2.1, 3.9),
///       RawChartPoint(2.6, 4.4),
///     ]),
///   ],
/// )
/// ```
class StudioScatterChart extends StatelessWidget {
  /// A scatter chart of [series].
  const StudioScatterChart({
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

  /// The height of the plot with its labels. The names of several series stand
  /// below it.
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
  /// goes to a card round it. The pointer, the keyboard and a screen reader can
  /// always pick.
  final RawChartInteraction interaction;

  @override
  Widget build(BuildContext context) {
    final ink = _StudioDataInk.of(context);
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
          ink.wellInset,
          line / 2 + ink.markRadius * 2,
          math.max(line / 2, ink.wellInset),
          line + ink.gap + ink.wellInset,
        ),
        yLabelGutter: (ticks) =>
            RawScaleTick.widestLabel(
              ticks,
              style: ink.figure,
              textScaler: scaler,
              textDirection: direction,
            ) +
            ink.gap,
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
                  CustomPaint(
                    size: chart.size,
                    painter: _StudioScatterPainter(
                      chart,
                      ink,
                      scaler,
                      many: many,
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
                            CustomPaint(
                              size: Size.square(ink.markRadius * 2 + 4),
                              painter: _StudioKeyPainter(ink, s),
                            ),
                            SizedBox(width: ink.gap),
                            Flexible(
                              child: Text(ordered[s].label, style: ink.legend),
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

class _StudioScatterPainter extends CustomPainter {
  _StudioScatterPainter(
    this.chart,
    this.ink,
    this.scaler, {
    required this.many,
  });

  final RawChartDetails chart;
  final _StudioDataInk ink;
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
      final x = rtl ? plot.right + ink.gap : plot.left - ink.gap - text.width;
      text.paint(canvas, Offset(x, tick.position - text.height / 2));
      text.dispose();
    }
    _paintFoot(
      canvas,
      [for (final tick in chart.xTicks) (tick.label, tick.position)],
      top: plot.bottom + ink.gap,
      from: ink.wellInset,
      to: size.width - ink.wellInset,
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
  bool shouldRepaint(_StudioScatterPainter old) =>
      old.chart != chart ||
      old.ink != ink ||
      old.scaler != scaler ||
      old.many != many;
}

/// Draws the mark of a series beside its name.
class _StudioKeyPainter extends CustomPainter {
  _StudioKeyPainter(this.ink, this.series);

  final _StudioDataInk ink;
  final int series;

  @override
  void paint(Canvas canvas, Size size) =>
      ink.paintMark(canvas, size.center(Offset.zero), series, picked: false);

  @override
  bool shouldRepaint(_StudioKeyPainter old) =>
      old.ink != ink || old.series != series;
}

/// Puts a value above [anchor], or below it when there is too little space, and
/// inside the box.
class _Readout extends StatelessWidget {
  const _Readout({
    required this.anchor,
    required this.lift,
    this.extent = 0,
    required this.child,
  });

  final Offset anchor;
  final double lift;

  /// How far the mark reaches below [anchor], so that a value below it stands
  /// clear.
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

/// Draws [names], each centred at its position, below a plot at [top]. When
/// they would stand closer than [gap], only every second, third and so on
/// shows.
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

class _StudioDataInk {
  _StudioDataInk._(this.theme);

  factory _StudioDataInk.of(BuildContext context) =>
      _StudioDataInk._(StudioTheme.of(context));

  final StudioThemeData theme;

  StudioColors get c => theme.colors;

  // The charts are read off the readout glass, their words in its muted ink.
  TextStyle get figure => theme.textTheme.caption.copyWith(
    color: c.onReadoutMuted,
    fontFeatures: const [FontFeature.tabularFigures()],
  );
  TextStyle get label =>
      theme.textTheme.caption.copyWith(color: c.onReadoutMuted);
  TextStyle get caption =>
      theme.textTheme.caption.copyWith(color: c.onReadoutMuted);

  // A key under the glass, on the panel: in the panel's legend ink.
  TextStyle get legend => theme.textTheme.caption.copyWith(color: c.legend);

  // The glass round the ruler's scale.
  static const double _margin = StudioSpacing.small;

  // The glass's margin round a chart's plot and its names, inside the
  // chart's own box.
  double get wellInset => _margin;

  double get gap => StudioSpacing.small;
  double get markRadius => 4;
  double get cellGap => 3;
  double get swatch => 10;

  // The series' lights, as the look's charts give them.
  Color _light(int series) =>
      [c.readoutLit, c.onReadout, c.readoutDim, c.onReadoutMuted][series % 4];

  // An unlit lamp, as the look's level meter shows one.
  Color get _off => Color.lerp(c.readout, c.readoutLit, 0.1)!;

  Color get _danger => c.redOnGlass();

  // A lit lamp's glow: on the dark glass only.
  void _glow(Canvas canvas, RRect lamp, Color light, {ShapeBorder? shape}) {
    if (c.litReadout) return;
    paintSoftShadow(
      canvas,
      lamp,
      shape: shape,
      color: light.withValues(alpha: 0.55),
      sigma: 3,
    );
  }

  // The plot is read off the glass (drawn by [focusFrame]).
  void paintPlot(Canvas canvas, Rect plot) {}

  // The graticule.
  void paintRule(Canvas canvas, Rect plot, double y) => canvas.drawLine(
    Offset(plot.left, y),
    Offset(plot.right, y),
    Paint()
      ..color = c.onReadout.withValues(alpha: 0.10)
      ..strokeWidth = 1,
  );

  // No baseline on the glass.
  void paintBaseline(Canvas canvas, Rect plot) {}

  // A lit lamp dot per point in the series' light: round, then a ring, then
  // square, so a series reads apart without its light. The picked one larger,
  // ringed in the readout's ink.
  void paintMark(
    Canvas canvas,
    Offset centre,
    int series, {
    required bool picked,
  }) {
    final light = _light(series);
    final r = picked ? 5.0 : 3.5;
    final corner = Radius.circular(series % 3 == 2 ? 1 : r);
    final face = RRect.fromRectAndRadius(
      Rect.fromCircle(center: centre, radius: r),
      corner,
    );
    final lamp = Path()..addRRect(face);
    _glow(canvas, face, light);
    if (series % 3 == 1) {
      canvas.drawCircle(
        centre,
        r - .75,
        Paint()
          ..color = light
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.5,
      );
    } else {
      canvas.drawPath(lamp, Paint()..color = light);
    }
    if (picked) {
      canvas.drawCircle(
        centre,
        r + 3,
        Paint()
          ..color = c.onReadout
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.5,
      );
    }
  }

  // A dashed vertical of the graticule, brighter.
  void paintGuides(Canvas canvas, Rect plot, Offset at) {
    final dash = Paint()
      ..color = c.onReadout.withValues(alpha: 0.4)
      ..strokeWidth = 1;
    for (var y = plot.top; y < plot.bottom; y += 6) {
      canvas.drawLine(
        Offset(at.dx, y),
        Offset(at.dx, math.min(plot.bottom, y + 3)),
        dash,
      );
    }
  }

  // A square lamp per cell, lit by its value in four steps; below zero (on a
  // scale that crosses it) in the danger light; zero the unlit lamp.
  void paintCell(Canvas canvas, Rect cell, double f, double? signed) {
    final lamp = RRect.fromRectAndRadius(
      cell,
      Radius.circular(math.min(theme.radiusCap, cell.shortestSide / 4)),
    );
    final step = ((signed?.abs() ?? f) * 4).ceil() / 4;
    if (step == 0) {
      canvas.drawRRect(lamp, Paint()..color = _off);
      return;
    }
    final light = Color.lerp(
      _off,
      signed != null && signed < 0 ? _danger : c.readoutLit,
      0.25 + 0.75 * step,
    )!;
    if (step == 1) _glow(canvas, lamp, light);
    canvas.drawRRect(lamp, Paint()..color = light);
  }

  // The picked cell is lit: the lamp's light glows from the cell itself and
  // falls off softly round it, with no line.
  void paintCellMark(Canvas canvas, Rect cell) {
    final light = studioFocusLight(c);
    final lit = RRect.fromRectAndRadius(
      cell,
      Radius.circular(math.min(theme.radiusCap, cell.shortestSide / 4)),
    );
    paintSoftShadow(
      canvas,
      lit.inflate(1.5),
      color: light.withValues(alpha: 0.6),
      sigma: 3.5,
    );
    canvas.drawRRect(lit, Paint()..color = light.withValues(alpha: 0.42));
  }

  Widget readout(
    BuildContext context,
    String title,
    List<(int?, String, String)> rows,
  ) => StudioSurface(
    decoration: c.readoutDecoration.copyWith(radius: theme.radiusSmall),
    child: Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: StudioSpacing.small,
        vertical: StudioSpacing.tight,
      ),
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
                  CustomPaint(
                    size: Size.square(swatch),
                    painter: _StudioKeyPainter(this, series),
                  ),
                  const SizedBox(width: StudioSpacing.tight),
                ],
                Flexible(
                  child: Text(
                    name.isEmpty ? value : '$name  $value',
                    style: theme.textTheme.readout.copyWith(
                      color: c.onReadout,
                      fontFeatures: const [FontFeature.tabularFigures()],
                    ),
                  ),
                ),
              ],
            ),
        ],
      ),
    ),
  );

  // The chart on the look's readout glass; keyboard focus lights the glass's
  // edge amber, as it lights every control's.
  Widget focusFrame(
    BuildContext context, {
    required bool focused,
    required Rect frame,
    Rect? mark,
    required Widget child,
  }) => Stack(
    clipBehavior: Clip.none,
    children: [
      Positioned.fill(
        child: StudioSurface(
          decoration: c.readoutDecoration.copyWith(
            radius: theme.radiusDisplay,
            focus: focused ? c.focusRing : c.focusRing.withValues(alpha: 0),
          ),
        ),
      ),
      child,
    ],
  );

  Widget empty(BuildContext context, String? words, double height) => SizedBox(
    height: height,
    child: StudioSurface(
      decoration: c.readoutDecoration.copyWith(radius: theme.radiusDisplay),
      child: Center(
        child: Text(
          words ?? RawWidgetsLocalizations.of(context).noResultsLabel,
          textAlign: TextAlign.center,
          style: caption,
        ),
      ),
    ),
  );

  TextStyle readingOf(RawGaugeDetails gauge) =>
      theme.textTheme.readout.copyWith(
        color: gauge.zone == RawMeterZone.critical ? _danger : c.onReadout,
        fontFeatures: const [FontFeature.tabularFigures()],
        shadows: c.readoutGlow(
          gauge.zone == RawMeterZone.critical ? _danger : c.onReadout,
        ),
      );

  double gaugeRadius(Size size) => size.shortestSide / 2 - 18;

  // The reading under the needle's pivot, inside the arc and above the
  // scale's written ends.
  EdgeInsets gaugeInner(double size) =>
      EdgeInsets.fromLTRB(size * .27, size * .56, size * .27, size * .2);

  // A VU meter's window: lamp segments round the scale, lit up to the reading
  // (the zone the scale calls worst in the danger light), and a needle.
  void paintGauge(Canvas canvas, Size size, RawGaugeDetails gauge) {
    final window = RRect.fromRectAndRadius(
      Offset.zero & size,
      Radius.circular(theme.radiusDisplay),
    );
    canvas
      ..drawRRect(window, Paint()..color = c.readout)
      ..drawRRect(
        window.deflate(.5),
        Paint()
          ..color = c.shadow.withValues(alpha: .35)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1,
      );
    final centre = size.center(Offset.zero);
    final radius = gaugeRadius(size);
    const lamps = 18;
    final light = gauge.zone == RawMeterZone.critical ? _danger : c.readoutLit;
    final lit = (gauge.fraction * lamps).round();
    final step = gauge.sweepAngle / lamps;
    for (var i = 0; i < lamps; i++) {
      final from = gauge.startAngle + step * i + step * .12;
      final arc = Path()
        ..addArc(
          Rect.fromCircle(center: centre, radius: radius),
          from,
          step * .76,
        )
        ..arcTo(
          Rect.fromCircle(center: centre, radius: radius - 8),
          from + step * .76,
          -step * .76,
          false,
        )
        ..close();
      if (i < lit) {
        _glow(
          canvas,
          RRect.fromRectAndRadius(
            Rect.fromCircle(center: centre, radius: radius),
            Radius.zero,
          ),
          light,
          shape: _SliceShape(from, step * .76, 8),
        );
        canvas.drawPath(arc, Paint()..color = light);
      } else {
        canvas.drawPath(arc, Paint()..color = _off);
      }
    }
    canvas
      ..drawLine(
        centre,
        centre + RawGaugeDetails.offsetOf(gauge.valueAngle, radius - 12),
        Paint()
          ..color = c.onReadout
          ..strokeWidth = 1.5
          ..strokeCap = StrokeCap.round,
      )
      ..drawCircle(centre, 3.5, Paint()..color = c.onReadout);
  }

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

  // A tick: the graticule's line on the glass, the numbered ones brighter.
  void paintTick(
    Canvas canvas,
    Size size, {
    required bool major,
    required double distance,
  }) => canvas.drawLine(
    Offset(size.width / 2, 0),
    Offset(size.width / 2, size.height),
    Paint()
      ..color = c.onReadout.withValues(alpha: major ? .7 : .3)
      ..strokeWidth = 1,
  );

  // The indicator: a lamp segment lit in the readout's light; the danger
  // light in error.
  void paintIndicator(
    Canvas canvas,
    Rect scale, {
    required bool error,
    bool focused = false,
  }) {
    final lamp = RRect.fromRectAndRadius(
      Rect.fromCenter(
        center: Offset(scale.center.dx, scale.top + 11),
        width: 4,
        height: 22,
      ),
      const Radius.circular(1),
    );
    final light = error ? _danger : c.readoutLit;
    _glow(canvas, lamp, light);
    canvas.drawRRect(lamp, Paint()..color = light);
  }

  TextStyle rulerReading({required bool error}) =>
      theme.textTheme.readout.copyWith(
        color: error ? _danger : c.onReadout,
        fontFeatures: const [FontFeature.tabularFigures()],
        shadows: c.readoutGlow(error ? _danger : c.onReadout),
      );
}

// The outline of a slice of a ring [width] wide, for a glow that needs no blur.
class _SliceShape extends ShapeBorder {
  const _SliceShape(this.start, this.sweep, this.width);

  final double start, sweep, width;

  @override
  EdgeInsetsGeometry get dimensions => EdgeInsets.zero;

  @override
  Path getOuterPath(Rect rect, {TextDirection? textDirection}) => Path()
    ..arcTo(rect, start, sweep, true)
    ..arcTo(rect.deflate(width), start + sweep, -sweep, false)
    ..close();

  @override
  Path getInnerPath(Rect rect, {TextDirection? textDirection}) =>
      getOuterPath(rect);

  @override
  void paint(Canvas canvas, Rect rect, {TextDirection? textDirection}) {}

  @override
  ShapeBorder scale(double t) => this;

  @override
  bool operator ==(Object other) =>
      other is _SliceShape &&
      other.start == start &&
      other.sweep == sweep &&
      other.width == width;

  @override
  int get hashCode => Object.hash(start, sweep, width);
}
