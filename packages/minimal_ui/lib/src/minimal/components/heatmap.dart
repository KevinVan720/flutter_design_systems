/// A grid of days, a heatmap, a gauge and a scatter chart.
library;

import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/gestures.dart' show PointerDeviceKind;
import 'package:flutter/rendering.dart' show OverflowBoxFit;
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../localizations.dart';
import '../helpers/controls.dart';
import '../helpers/styled.dart';
import '../component_themes.dart';
import '../theme.dart';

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

/// A record of days as small squares, a column for each week, Monday first.
/// Each day is empty, half or full. For other values use [MinimalHeatmap.grid].
///
/// It gets smaller to fit; on a phone, more than a year is too small to see.
///
/// ```dart
/// MinimalHeatmap(levels: last84, today: 81)
/// ```
class MinimalHeatmap extends StatelessWidget {
  /// A square for each day in [levels].
  const MinimalHeatmap({
    super.key,
    required this.levels,
    this.weeks,
    this.today,
    this.legend = false,
    this.semanticLabel,
    this.style,
  }) : values = null,
       rowLabels = null,
       columnLabels = null,
       min = null,
       max = null,
       valueFormat = null,
       formatValue = null,
       highlight = null,
       semanticSummary = null,
       emptyLabel = null,
       onActiveCellChanged = null,
       onShowTable = null,
       focusNode = null,
       autofocus = false,
       interaction = RawChartInteraction.tapAndDrag;

  /// A heatmap of [values], a list for each row. The darker a cell, the higher
  /// its value; pressing one or moving the mouse over it shows the value.
  ///
  /// ```dart
  /// MinimalHeatmap.grid(
  ///   semanticLabel: 'Commits',
  ///   values: const [
  ///     [1, 0, 4],
  ///     [2, 6, null],
  ///   ],
  ///   rowLabels: const ['Mon', 'Tue'],
  ///   columnLabels: const ['9 AM', '10 AM', '11 AM'],
  /// )
  /// ```
  const MinimalHeatmap.grid({
    super.key,
    required List<List<double?>> this.values,
    required List<String> this.rowLabels,
    required List<String> this.columnLabels,
    required String this.semanticLabel,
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
    this.style,
  }) : levels = const [],
       weeks = null,
       today = null;

  /// The days, oldest first: 0 for nothing, 1 for some, 2 for all.
  final List<int> levels;

  /// The values of [MinimalHeatmap.grid], a list for each row; null for an
  /// empty cell.
  final List<List<double?>>? values;

  /// The names of the rows.
  final List<String>? rowLabels;

  /// The names of the columns. When there is no room for all, some are left
  /// out.
  final List<String>? columnLabels;

  /// The value of the lightest cell; null uses the lowest value.
  final double? min;

  /// The value of the darkest cell; null uses the highest value.
  final double? max;

  /// How a value is written, such as with a unit; null writes only the number.
  final RawChartValueFormat? valueFormat;

  /// The text of a value, in place of [valueFormat].
  final RawChartFormat? formatValue;

  /// A cell with a ring around it, such as today's.
  final RawHeatmapCell? highlight;

  /// What a screen reader reads about the data; null builds a sentence from it.
  final String? semanticSummary;

  /// Shown when there are no values; "No data" when null.
  final String? emptyLabel;

  /// Called with the cell that is picked, or with null when none is.
  final ValueChanged<RawHeatmapCell?>? onActiveCellChanged;

  /// Called when somebody asks a screen reader for the values as a table; null
  /// doesn't offer it.
  final VoidCallback? onShowTable;

  /// The focus node; null creates one.
  final FocusNode? focusNode;

  /// Whether it takes the focus when it first appears.
  final bool autofocus;

  /// Which touches pick a cell. The others go to what is around it, such as a
  /// card that can be pressed.
  final RawChartInteraction interaction;

  /// How many weeks it shows; null uses as many as [levels] needs.
  final int? weeks;

  /// The index of today in [levels], which gets a border.
  final int? today;

  /// Whether the colours are explained below it.
  final bool legend;

  /// The name for a screen reader; when null, how many days have something,
  /// such as "71 of 81 days kept". [MinimalHeatmap.grid] needs one.
  final String? semanticLabel;

  /// Its style, over [MinimalComponentThemes.heatmap]: `backgroundColor` is a
  /// full day, `sideColor` an empty one, `side` the border of today, the size
  /// that of a square. [MinimalHeatmap.grid] uses none.
  ///
  /// Uses only `backgroundColor`, `foregroundColor`, `sideColor`, `side`,
  /// `minimumSize`, `maximumSize`, `fixedSize` and `textStyle`.
  final MinimalStyle? style;

  /// The size of a square, when all fit.
  static const double cell = 11;

  /// The gap between two squares, when all fit.
  static const double gap = 3;

  /// The width of today's border.
  static const double ringStroke = 1.5;

  /// The colour of a day with the [level] 0, 1 or 2.
  static Color levelColor(MinimalThemeData t, int level) => switch (level) {
    <= 0 => t.isLightAppearance ? t.border : t.borderStrong,
    1 => t.success.withValues(alpha: t.isLightAppearance ? 0.45 : 0.6),
    _ => t.success,
  };

  @override
  Widget build(BuildContext context) {
    final values = this.values;
    if (values != null) {
      return _MinimalHeatGrid(
        values: values,
        rowLabels: rowLabels ?? const [],
        columnLabels: columnLabels ?? const [],
        semanticLabel: semanticLabel ?? '',
        min: min,
        max: max,
        valueFormat: valueFormat,
        formatValue: formatValue,
        highlight: highlight,
        legend: legend,
        semanticSummary: semanticSummary,
        emptyLabel: emptyLabel,
        onActiveCellChanged: onActiveCellChanged,
        onShowTable: onShowTable,
        focusNode: focusNode,
        autofocus: autofocus,
        interaction: interaction,
      );
    }
    assert(
      levels.every((level) => level >= 0 && level <= 2),
      'a day\'s level is 0, 1 or 2',
    );
    assert(
      today == null || (today! >= 0 && today! < levels.length),
      'today is an index into levels',
    );
    assert(weeks == null || weeks! > 0, 'weeks is at least 1');
    final t = context.minimalTheme;
    final ink = _MinimalDataInk.of(context);
    final so = RawStyleOf([style, t.components.heatmap], const {});
    final full = so.backgroundColor;
    Color levelOf(int level) => switch (level) {
      <= 0 => so.sideColor ?? levelColor(t, 0),
      1 =>
        full == null
            ? levelColor(t, 1)
            : full.withValues(
                alpha: full.a * (t.isLightAppearance ? 0.45 : 0.6),
              ),
      _ => full ?? levelColor(t, 2),
    };
    final square = so.boxSize(const Size.square(cell)).shortestSide;
    final words = so.textStyle == null && so.foregroundColor == null
        ? t.caption
        : so.text(
            t.caption,
            so.foregroundColor ?? t.caption.color ?? t.foreground,
          );
    final say = switch (MinimalLocalizations.of(context)) {
      final MinimalLocalizationsEn words => words,
      _ => const MinimalLocalizationsEn(),
    };
    final raw = RawWidgetsLocalizations.of(context);
    final columns = weeks ?? (levels.length / 7).ceil();
    final kept = levels.where((l) => l > 0).length;
    // A row per weekday, Monday first, a column per week; days past the
    // record (the future) have no value.
    final days = [
      for (var day = 0; day < 7; day++)
        [
          for (var week = 0; week < columns; week++)
            if (week * 7 + day < levels.length)
              levels[week * 7 + day].toDouble()
            else
              null,
        ],
    ];
    final day = today;
    final todayCell = day == null ? null : RawHeatmapCell(day % 7, day ~/ 7);
    final grid = LayoutBuilder(
      builder: (context, box) {
        // Squares and gaps shrink together: a column is cell + gap at full
        // size, scaled to share out the width.
        final fit = box.hasBoundedWidth
            ? box.maxWidth / math.max(columns, 1) * square / (square + gap)
            : square;
        final side = math.max(0.0, math.min(square, fit));
        final space = side < square ? gap * side / square : gap;
        return Align(
          alignment: AlignmentDirectional.centerStart,
          heightFactor: 1,
          // The grid is its squares and the gaps between them alone: no
          // gap after the last column or under the last row.
          child: SizedBox(
            width: math.max(0, math.max(1, columns) * (side + space) - space),
            height: math.max(0, 7 * (side + space) - space),
            child: RawHeatmap(
              values: days,
              rowLabels: [
                for (var day = 1; day <= 7; day++) raw.formatShortWeekday(day),
              ],
              columnLabels: [
                for (var week = 1; week <= columns; week++)
                  say.heatmapWeek(week),
              ],
              semanticLabel:
                  semanticLabel ?? say.daysKeptOf(kept, levels.length),
              semanticSummary: semanticLabel == null
                  ? say.heatmapWeeks(columns)
                  : say.daysKeptOf(kept, levels.length),
              min: 0,
              max: 2,
              formatValue: (level) => say.heatmapLevel(level.round()),
              builder: (context, map) {
                final active = map.active;
                final rect = active == null
                    ? null
                    : _daySquare(map, active, side, space);
                return ink.focusFrame(
                  context,
                  focused: map.states.contains(WidgetState.focused),
                  frame: map.grid,
                  child: Stack(
                    clipBehavior: Clip.none,
                    children: [
                      CustomPaint(
                        size: map.size,
                        painter: _HeatmapPainter(
                          map: map,
                          today: todayCell,
                          side: side,
                          space: space,
                          colors: [for (var l = 0; l <= 2; l++) levelOf(l)],
                          ring: so.side?.color ?? t.foreground,
                          ink: ink,
                        ),
                      ),
                      if (active != null && rect != null)
                        if (map.valueAt(active) case final level?)
                          Positioned.fill(
                            child: _Readout(
                              anchor: rect.topCenter,
                              lift: map.activeBy == PointerDeviceKind.touch
                                  ? 40
                                  : ink.gap,
                              child: ink.readout(
                                context,
                                '${raw.formatShortWeekday(active.row + 1)}, ${say.heatmapWeek(active.column + 1)}',
                                [(null, '', say.heatmapLevel(level.round()))],
                              ),
                            ),
                          ),
                    ],
                  ),
                );
              },
            ),
          ),
        );
      },
    );
    if (!legend) return grid;
    return RawChartBounds(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          grid,
          const SizedBox.square(dimension: MinimalSpacing.s8),
          ExcludeSemantics(
            child: FittedBox(
              fit: BoxFit.scaleDown,
              alignment: AlignmentDirectional.centerStart,
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(say.less, style: words),
                  const SizedBox.square(dimension: 6),
                  for (var l = 0; l <= 2; l++) ...[
                    if (l > 0) const SizedBox.square(dimension: gap),
                    Container(
                      width: square,
                      height: square,
                      decoration: BoxDecoration(
                        color: levelOf(l),
                        borderRadius: BorderRadius.circular(t.smallRadius / 2),
                      ),
                    ),
                  ],
                  const SizedBox.square(dimension: 6),
                  Text(say.more, style: words),
                ],
              ),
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
      ..add(IterableProperty<int>('levels', levels))
      ..add(IntProperty('weeks', weeks, defaultValue: null))
      ..add(IntProperty('today', today, defaultValue: null))
      ..add(FlagProperty('legend', value: legend, ifTrue: 'legend'))
      ..add(StringProperty('semanticLabel', semanticLabel, defaultValue: null))
      ..add(
        IterableProperty<List<double?>>('values', values, defaultValue: null),
      )
      ..add(
        IterableProperty<String>('rowLabels', rowLabels, defaultValue: null),
      )
      ..add(
        IterableProperty<String>(
          'columnLabels',
          columnLabels,
          defaultValue: null,
        ),
      )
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
      )
      ..add(
        DiagnosticsProperty<MinimalStyle>('style', style, defaultValue: null),
      );
  }
}

// A day's square: a square and a gap to a column and a row from the grid's
// reading start. The grid holds no gap past its last square, so each square
// stands inside the cell ui_core hit-tests for it.
Rect _daySquare(
  RawHeatmapDetails map,
  RawHeatmapCell cell,
  double side,
  double space,
) {
  final pitch = side + space;
  final grid = map.grid;
  return Rect.fromLTWH(
    map.textDirection == TextDirection.rtl
        ? grid.right - cell.column * pitch - side
        : grid.left + cell.column * pitch,
    grid.top + cell.row * pitch,
    side,
    side,
  );
}

class _HeatmapPainter extends CustomPainter {
  _HeatmapPainter({
    required this.map,
    required this.today,
    required this.side,
    required this.space,
    required this.colors,
    required this.ring,
    required this.ink,
  });

  final RawHeatmapDetails map;
  final RawHeatmapCell? today;
  final double side;
  final double space;
  final List<Color> colors;
  final Color ring;
  final _MinimalDataInk ink;

  @override
  void paint(Canvas canvas, Size size) {
    if (side <= 0) return;
    final corner = Radius.circular(side * 2 / 11);
    for (var r = 0; r < map.rows; r++) {
      for (var c = 0; c < map.columns; c++) {
        final cell = RawHeatmapCell(r, c);
        final level = map.valueAt(cell);
        if (level == null) continue;
        final rect = _square(cell);
        canvas.drawRRect(
          RRect.fromRectAndRadius(rect, corner),
          Paint()..color = colors[level.round().clamp(0, 2)],
        );
        if (cell == today) {
          // The current day is said in ink, as Minimal says every current
          // thing: one rim just inside the square's edge, so the square stays
          // its neighbours' size, the day's level still shows in the middle
          // and the mark is the same on any level. It thins with the squares
          // (1.5 px at 11 px).
          final stroke = math.min(
            MinimalHeatmap.ringStroke,
            side * MinimalHeatmap.ringStroke / MinimalHeatmap.cell,
          );
          canvas.drawRRect(
            RRect.fromRectAndRadius(
              rect.deflate(stroke / 2),
              Radius.circular(math.max(0, corner.x - stroke / 2)),
            ),
            Paint()
              ..style = PaintingStyle.stroke
              ..strokeWidth = stroke
              ..color = ring,
          );
        }
      }
    }
    // The picked day ringed in the gap round it.
    final active = map.active;
    if (active != null && map.valueAt(active) != null) {
      ink.paintCellMark(canvas, _square(active));
    }
  }

  Rect _square(RawHeatmapCell cell) => _daySquare(map, cell, side, space);

  @override
  bool shouldRepaint(_HeatmapPainter old) =>
      old.map != map ||
      old.space != space ||
      old.today != today ||
      old.side != side ||
      old.ring != ring ||
      old.ink != ink ||
      !listEquals(old.colors, colors);
}

/// A gauge that shows a value on a scale, such as a speed.
///
/// With [low], [high] and [optimum] it turns amber or red where the value isn't
/// good, as the HTML `meter` does.
///
/// ```dart
/// MinimalGauge(
///   value: 72,
///   max: 120,
///   high: 100,
///   label: 'Speed',
///   valueFormat: const RawChartValueFormat(suffix: ' km/h'),
/// )
/// ```
class MinimalGauge extends StatelessWidget {
  /// A gauge from [min] to [max], at [value].
  const MinimalGauge({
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

  /// The value; outside the scale it shows the nearest end.
  final double value;

  /// The lowest value.
  final double min;

  /// The highest value.
  final double max;

  /// Where the low part of the scale ends; null for none.
  final double? low;

  /// Where the high part of the scale starts; null for none.
  final double? high;

  /// The best value: the part of the scale it is in is the good one. Null is
  /// the middle.
  final double? optimum;

  /// The label below the value, also the name for a screen reader.
  final String? label;

  /// How the value and the two ends are written, such as with a unit; null
  /// writes a percentage.
  final RawChartValueFormat? valueFormat;

  /// About how many marks stand around it.
  final int tickCount;

  /// Its width and height.
  final double size;

  /// The name for a screen reader; null uses [label].
  final String? semanticLabel;

  /// What a screen reader reads as the value; null uses the text that is shown.
  final String? semanticValue;

  @override
  Widget build(BuildContext context) {
    final ink = _MinimalDataInk.of(context);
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
            painter: _MinimalGaugePainter(gauge, ink, scaler, ends),
            child: Padding(
              padding: ink.gaugeInner(size),
              child: _MinimalArcWords(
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
class _MinimalArcWords extends StatelessWidget {
  const _MinimalArcWords({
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

class _MinimalGaugePainter extends CustomPainter {
  _MinimalGaugePainter(this.gauge, this.ink, this.scaler, this.ends);

  final RawGaugeDetails gauge;
  final _MinimalDataInk ink;
  final TextScaler scaler;

  /// The text of the lowest and the highest value.
  final (String, String) ends;

  @override
  void paint(Canvas canvas, Size size) {
    ink.paintGauge(canvas, size, gauge);
    // The scale's ends, written under the arc's ends.
    final centre = size.center(Offset.zero);
    final radius = ink.gaugeRadius(size);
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
    final half = (size.width - ink.gap) / 2;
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
          0,
          math.max(0.0, size.width - text.width),
        ),
        math.min(end.dy + ink.gap, size.height - text.height),
      );
      text
        ..paint(canvas, at)
        ..dispose();
    }
  }

  @override
  bool shouldRepaint(_MinimalGaugePainter old) =>
      old.gauge != gauge ||
      old.ink != ink ||
      old.scaler != scaler ||
      old.ends != ends;
}

/// The heatmap of [MinimalHeatmap.grid].
///
/// ```dart
/// MinimalHeatmap.grid(
///   semanticLabel: 'Commits',
///   values: const [
///     [1, 0, 4],
///     [2, 6, null],
///   ],
///   rowLabels: const ['Mon', 'Tue'],
///   columnLabels: const ['9 AM', '10 AM', '11 AM'],
/// )
/// ```
class _MinimalHeatGrid extends StatelessWidget {
  const _MinimalHeatGrid({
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

  /// The values, a list for each row; null for an empty cell.
  final List<List<double?>> values;

  /// The names of the rows.
  final List<String> rowLabels;

  /// The names of the columns.
  final List<String> columnLabels;

  /// The name for a screen reader.
  final String semanticLabel;

  /// The value of the lightest cell; null uses the lowest value.
  final double? min;

  /// The value of the darkest cell; null uses the highest value.
  final double? max;

  /// How a value is written; null writes only the number.
  final RawChartValueFormat? valueFormat;

  /// The text of a value, in place of [valueFormat].
  final RawChartFormat? formatValue;

  /// A cell with a ring around it.
  final RawHeatmapCell? highlight;

  /// Whether the colours are explained below it.
  final bool legend;

  /// What a screen reader reads about the data; null builds a sentence from it.
  final String? semanticSummary;

  /// Shown when there are no values.
  final String? emptyLabel;

  /// Called with the cell that is picked, or with null when none is.
  final ValueChanged<RawHeatmapCell?>? onActiveCellChanged;

  /// Called when somebody asks a screen reader for the values as a table.
  final VoidCallback? onShowTable;

  /// The focus node; null creates one.
  final FocusNode? focusNode;

  /// Whether it takes the focus when it first appears.
  final bool autofocus;

  /// Which touches pick a cell.
  final RawChartInteraction interaction;

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    // The row names' gutter is measured again when a font arrives.
    listenable: PaintingBinding.instance.systemFonts,
    builder: (context, _) => _heatmap(context),
  );

  Widget _heatmap(BuildContext context) {
    final ink = _MinimalDataInk.of(context);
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
        start: rowGutter,
        bottom: line + ink.gap,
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
                  painter: _MinimalHeatmapPainter(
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
              padding: EdgeInsetsDirectional.only(start: rowGutter),
              child: Wrap(
                crossAxisAlignment: WrapCrossAlignment.center,
                spacing: ink.gap,
                runSpacing: ink.gap / 2,
                children: [
                  Text(say(least), style: ink.label),
                  CustomPaint(
                    size: Size(5 * ink.swatch + 4 * ink.cellGap, ink.swatch),
                    painter: _MinimalRampPainter(
                      ink,
                      signed: least < 0 && most > 0,
                      rtl: direction == TextDirection.rtl,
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

class _MinimalHeatmapPainter extends CustomPainter {
  _MinimalHeatmapPainter(
    this.map,
    this.ink,
    this.scaler, {
    required this.rowLabels,
    required this.columnLabels,
    required this.highlight,
  });

  final RawHeatmapDetails map;
  final _MinimalDataInk ink;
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
      to: size.width,
      gap: ink.gap,
      style: ink.label,
      scaler: scaler,
      direction: map.textDirection,
    );
  }

  Rect _inset(Rect cell) => cell.deflate(ink.cellGap / 2);

  @override
  bool shouldRepaint(_MinimalHeatmapPainter old) =>
      old.map != map ||
      old.ink != ink ||
      old.scaler != scaler ||
      old.highlight != highlight ||
      !listEquals(old.rowLabels, rowLabels) ||
      !listEquals(old.columnLabels, columnLabels);
}

/// Paints the scale: five cells from the lowest value to the highest.
class _MinimalRampPainter extends CustomPainter {
  _MinimalRampPainter(this.ink, {required this.signed, required this.rtl});

  final _MinimalDataInk ink;
  final bool signed;

  /// Whether the lowest value is at the right.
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
  bool shouldRepaint(_MinimalRampPainter old) =>
      old.ink != ink || old.signed != signed || old.rtl != rtl;
}

/// A scatter chart: a dot for each pair of values. A second series gets another
/// shape, not another colour.
///
/// Pressing a dot or moving the mouse near it shows its values.
///
/// ```dart
/// MinimalScatterChart(
///   semanticLabel: 'Height and weight',
///   series: const [
///     RawChartSeries(label: 'Cats', points: [
///       RawChartPoint(2.1, 3.9),
///       RawChartPoint(2.6, 4.4),
///     ]),
///   ],
/// )
/// ```
class MinimalScatterChart extends StatelessWidget {
  /// A chart of [series].
  const MinimalScatterChart({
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

  /// The series, each with its points in any order. In [RawChartPointRef.index]
  /// they are sorted by `x`.
  final List<RawChartSeries> series;

  /// The name for a screen reader.
  final String semanticLabel;

  /// The height with the labels, but without the legend that more than one
  /// series gets.
  final double height;

  /// The text of an `x` value; null writes only the number.
  final RawChartFormat? formatX;

  /// The text of a `y` value, in place of [valueFormat].
  final RawChartFormat? formatY;

  /// How `y` values are written, such as with a unit; null writes only the
  /// number.
  final RawChartValueFormat? valueFormat;

  /// What a screen reader reads about the data; null builds a sentence from it.
  final String? semanticSummary;

  /// Shown when there are no points; "No data" when null.
  final String? emptyLabel;

  /// Called with the point that is picked, or with null when none is.
  final ValueChanged<RawChartPointRef?>? onActivePointChanged;

  /// Called when somebody asks a screen reader for the values as a table; null
  /// doesn't offer it.
  final VoidCallback? onShowTable;

  /// The focus node; null creates one.
  final FocusNode? focusNode;

  /// Whether it takes the focus when it first appears.
  final bool autofocus;

  /// Which touches pick a point. The others go to what is around it, such as a
  /// card that can be pressed.
  final RawChartInteraction interaction;

  @override
  Widget build(BuildContext context) {
    final ink = _MinimalDataInk.of(context);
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
          line / 2 + ink.markRadius * 2,
          line / 2,
          line + ink.gap,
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
                    painter: _MinimalScatterPainter(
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
                              painter: _MinimalKeyPainter(ink, s),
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

class _MinimalScatterPainter extends CustomPainter {
  _MinimalScatterPainter(
    this.chart,
    this.ink,
    this.scaler, {
    required this.many,
  });

  final RawChartDetails chart;
  final _MinimalDataInk ink;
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
  bool shouldRepaint(_MinimalScatterPainter old) =>
      old.chart != chart ||
      old.ink != ink ||
      old.scaler != scaler ||
      old.many != many;
}

/// Paints the mark of a series in the legend.
class _MinimalKeyPainter extends CustomPainter {
  _MinimalKeyPainter(this.ink, this.series);

  final _MinimalDataInk ink;
  final int series;

  @override
  void paint(Canvas canvas, Size size) =>
      ink.paintMark(canvas, size.center(Offset.zero), series, picked: false);

  @override
  bool shouldRepaint(_MinimalKeyPainter old) =>
      old.ink != ink || old.series != series;
}

/// Puts [child] above [anchor], or below it when there is no room.
class _Readout extends StatelessWidget {
  const _Readout({
    required this.anchor,
    required this.lift,
    this.extent = 0,
    required this.child,
  });

  final Offset anchor;
  final double lift;

  /// How far the mark reaches below [anchor].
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

/// The mark of a series: a circle, a square, a triangle or a diamond.
Path _markPath(int shape, Offset centre, double radius) {
  switch (shape % 4) {
    case 0:
      return Path()..addOval(Rect.fromCircle(center: centre, radius: radius));
    case 1:
      return Path()
        ..addRect(Rect.fromCircle(center: centre, radius: radius * 0.89));
    case 2:
      final r = radius * 1.3;
      return Path()
        ..moveTo(centre.dx, centre.dy - r)
        ..lineTo(centre.dx + r * 0.866, centre.dy + r / 2)
        ..lineTo(centre.dx - r * 0.866, centre.dy + r / 2)
        ..close();
    default:
      final r = radius * 1.25;
      return Path()
        ..moveTo(centre.dx, centre.dy - r)
        ..lineTo(centre.dx + r, centre.dy)
        ..lineTo(centre.dx, centre.dy + r)
        ..lineTo(centre.dx - r, centre.dy)
        ..close();
  }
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

/// Which marks of the scale get a text, so that texts [line] high don't touch:
/// 1 for all, 2 for every second.
int _tickStride(List<RawScaleTick> ticks, double line) {
  if (ticks.length < 2) return 1;
  final pitch = (ticks[1].position - ticks[0].position).abs();
  return pitch <= 0 ? ticks.length : math.max(1, (line / pitch).ceil());
}

/// Paints [names] below a chart, or only some of them when they don't fit.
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

class _MinimalDataInk {
  _MinimalDataInk._(this.t);

  factory _MinimalDataInk.of(BuildContext context) =>
      _MinimalDataInk._(context.minimalTheme);

  final MinimalThemeData t;

  TextStyle get figure => t.countFigure.c(t.mutedForeground);
  TextStyle get label => t.caption.c(t.mutedForeground);
  TextStyle get caption => t.caption.c(t.mutedForeground);

  double get gap => 6;
  double get markRadius => 3.5;
  double get cellGap => 2;
  double get swatch => 11;

  double get _rule => math.max(t.hairline, 1);

  Color _zone(RawMeterZone zone, {bool text = false}) => switch (zone) {
    RawMeterZone.optimum => t.foreground,
    RawMeterZone.suboptimal => text ? t.warningText : t.warning,
    RawMeterZone.critical => text ? t.destructiveText : t.destructive,
  };

  TextStyle readingOf(RawGaugeDetails gauge) => t.h2
      .c(_zone(gauge.zone, text: true))
      .copyWith(fontFeatures: const [FontFeature.tabularFigures()]);

  // A monochrome instrument: the plot is the page, its scale hairline rules.
  void paintPlot(Canvas canvas, Rect plot) {}

  void paintRule(Canvas canvas, Rect plot, double y) => canvas.drawLine(
    Offset(plot.left, y),
    Offset(plot.right, y),
    Paint()
      ..color = t.border
      ..strokeWidth = _rule,
  );

  void paintBaseline(Canvas canvas, Rect plot) => canvas.drawLine(
    Offset(plot.left, plot.bottom),
    Offset(plot.right, plot.bottom),
    Paint()
      ..color = t.borderStrong
      ..strokeWidth = _rule,
  );

  // A 4 px dot in the tertiary ink; the read one in the foreground, larger.
  // A second series takes the next mark, not a colour.
  void paintMark(
    Canvas canvas,
    Offset centre,
    int series, {
    required bool picked,
  }) {
    final radius = picked ? 3.5 : (series % 4 == 0 ? 2.0 : 2.5);
    canvas.drawPath(
      _markPath(series, centre, radius),
      Paint()..color = picked ? t.foreground : t.textTertiary,
    );
  }

  void paintGuides(Canvas canvas, Rect plot, Offset at) {
    final guide = Paint()
      ..color = t.textTertiary
      ..strokeWidth = _rule;
    canvas
      ..drawLine(Offset(at.dx, at.dy), Offset(at.dx, plot.bottom), guide)
      ..drawLine(
        Offset(plot.left, at.dy),
        Offset(plot.right, at.dy),
        guide..color = t.border,
      );
  }

  // Square cells in four steps from the muted grey to the foreground; below
  // zero (a diverging scale), the same steps drawn as outlines.
  void paintCell(Canvas canvas, Rect cell, double f, double? signed) {
    final step = ((signed?.abs() ?? f) * 4).round() / 4;
    final ink = Color.lerp(
      t.isLightAppearance ? t.border : t.borderStrong,
      t.foreground,
      step,
    )!;
    final shape = RRect.fromRectAndRadius(
      cell,
      Radius.circular(t.smallRadius / 2),
    );
    if (signed != null && signed < 0) {
      final stroke = math.min(2.0, cell.shortestSide / 4);
      canvas.drawRRect(
        shape.deflate(stroke / 2),
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = stroke
          ..color = ink,
      );
    } else {
      canvas.drawRRect(shape, Paint()..color = ink);
    }
  }

  // The picked cell (or the app's own) ringed in ink just outside its edge,
  // in the gap, so the ring reads on the darkest cell too.
  void paintCellMark(Canvas canvas, Rect cell) => canvas.drawRRect(
    RRect.fromRectAndRadius(
      cell.inflate(1.25),
      Radius.circular(t.smallRadius / 2 + 1.25),
    ),
    Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5
      ..color = t.foreground,
  );

  Widget readout(
    BuildContext context,
    String title,
    List<(int?, String, String)> rows,
  ) => Container(
    padding: const EdgeInsets.symmetric(
      horizontal: MinimalSpacing.s8,
      vertical: MinimalSpacing.s4 + 2,
    ),
    decoration: minimalFrame(
      t.shapes.small,
      fill: t.card,
      side: minimalLineSide(t.border, t.hairline),
      shadows: t.shadowSm,
    ),
    child: Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (title.isNotEmpty)
          Text(title, style: t.caption.medium.c(t.foreground)),
        for (final (series, name, value) in rows)
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (series != null) ...[
                CustomPaint(
                  size: const Size.square(8),
                  painter: _MinimalKeyPainter(this, series),
                ),
                const SizedBox(width: MinimalSpacing.s4 + 2),
              ],
              Flexible(
                child: Wrap(
                  crossAxisAlignment: WrapCrossAlignment.center,
                  spacing: MinimalSpacing.s4,
                  children: [
                    if (name.isNotEmpty)
                      Text(name, style: t.caption.c(t.mutedForeground)),
                    Text(value, style: t.countFigure.c(t.foreground)),
                  ],
                ),
              ),
            ],
          ),
      ],
    ),
  );

  // Minimal keeps its ring: the accent, the theme's focus width, 2 px out.
  Widget focusFrame(
    BuildContext context, {
    required bool focused,
    required Rect frame,
    Rect? mark,
    required Widget child,
  }) => Stack(
    clipBehavior: Clip.none,
    children: [
      child,
      if (focused)
        Positioned.fromRect(
          rect: frame.inflate(2 + t.focusWidth),
          child: IgnorePointer(
            child: DecoratedBox(
              decoration: minimalFrame(
                t.shapes.small,
                side: minimalLineSide(t.ring, t.focusWidth),
              ),
            ),
          ),
        ),
    ],
  );

  Widget empty(BuildContext context, String? words, double height) => SizedBox(
    height: height,
    child: CustomPaint(
      painter: _MinimalEmptyRules(t.border, t.hairline),
      child: Center(
        child: Text(
          words ?? MinimalLocalizations.of(context).noData,
          style: t.bodySmall.c(t.mutedForeground),
        ),
      ),
    ),
  );

  double gaugeRadius(Size size) => size.shortestSide / 2 - 10;

  EdgeInsets gaugeInner(double size) => EdgeInsets.all(size * 0.2);

  // A hairline arc for the scale, the reading a thin arc of ink over it, and
  // hairline ticks outside it.
  void paintGauge(Canvas canvas, Size size, RawGaugeDetails gauge) {
    final centre = size.center(Offset.zero);
    final radius = gaugeRadius(size);
    final arc = Rect.fromCircle(center: centre, radius: radius);
    canvas.drawArc(
      arc,
      gauge.startAngle,
      gauge.sweepAngle,
      false,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = _rule
        ..color = t.borderStrong,
    );
    final tick = Paint()
      ..color = t.textTertiary
      ..strokeWidth = _rule;
    for (final mark in gauge.ticks) {
      canvas.drawLine(
        centre + RawGaugeDetails.offsetOf(mark.position, radius + 3),
        centre + RawGaugeDetails.offsetOf(mark.position, radius + 7),
        tick,
      );
    }
    final sweep = gauge.valueAngle - gauge.startAngle;
    if (sweep.abs() > 0.001) {
      canvas.drawArc(
        arc,
        gauge.startAngle,
        sweep,
        false,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 3
          ..color = _zone(gauge.zone),
      );
    }
  }

  // The ruler and the dial.

  double get tickSpacing => 10;

  // How far the look's frame stands round the ruler's scale.
  double get frameOutset => 0;
  double get offOpacity => 0.5;
  bool get rulerFade => true;

  double tickLength({required bool major}) => major ? 14 : 7;

  // How far down the scale its numbers start: past the indicator's foot, so it
  // never stands on the number it picks.
  double get numberTop => 20;

  // A tick: a hairline, the numbered ones in the muted foreground.
  void paintTick(
    Canvas canvas,
    Size size, {
    required bool major,
    required double distance,
  }) => canvas.drawLine(
    Offset(size.width / 2, 0),
    Offset(size.width / 2, size.height),
    Paint()
      ..color = major ? t.mutedForeground : t.borderStrong
      ..strokeWidth = _rule,
  );

  // The indicator: a 2 px line in the foreground; the destructive ink in
  // error.
  void paintIndicator(
    Canvas canvas,
    Rect scale, {
    required bool error,
    bool focused = false,
  }) => canvas.drawRect(
    Rect.fromCenter(
      center: Offset(scale.center.dx, scale.top + 9),
      width: 2,
      height: 18,
    ),
    Paint()..color = error ? t.destructive : t.foreground,
  );

  TextStyle rulerReading({required bool error}) => t.h2
      .c(error ? t.destructiveText : t.foreground)
      .copyWith(fontFeatures: const [FontFeature.tabularFigures()]);

  // The knob: the slider's thumb on the arc, a 16 px disc in the background
  // ringed in the foreground.
  void paintKnob(
    Canvas canvas,
    Offset centre,
    double radius,
    double angle,
    Set<WidgetState> states,
  ) {
    final at = centre + RawGaugeDetails.offsetOf(angle, radius);
    canvas
      ..drawCircle(at, 8, Paint()..color = t.background)
      ..drawCircle(
        at,
        7.5,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1
          ..color = states.contains(WidgetState.error)
              ? t.destructive
              : t.foreground,
      );
  }
}

/// Paints the lines of a chart without values.
class _MinimalEmptyRules extends CustomPainter {
  const _MinimalEmptyRules(this.rule, this.stroke);

  final Color rule;
  final double stroke;

  @override
  void paint(Canvas canvas, Size size) {
    if (stroke <= 0) return;
    final line = Paint()
      ..color = rule
      ..strokeWidth = stroke;
    for (var i = 0; i <= 3; i++) {
      final y = ((size.height * i / 3).roundToDouble() + stroke / 2).clamp(
        stroke / 2,
        size.height - stroke / 2,
      );
      canvas.drawLine(Offset(0, y), Offset(size.width, y), line);
    }
  }

  @override
  bool shouldRepaint(_MinimalEmptyRules old) =>
      old.rule != rule || old.stroke != stroke;
}
