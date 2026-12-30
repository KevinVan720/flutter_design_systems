# Drawing your own in Terminal

Paint a widget only when nothing else shows what the screen needs. Take the first of these that does:

1. **A part of terminal_ui.** These already show data: `TermLineChart`, `TermAreaChart`, `TermBarChart`, `TermScatterChart`, `TermHeatmap`, `TermSparkline`, `TermGauge`, `TermMeter`, `TermProgressBar`, `TermSpinner`, `TermSteps`, `TermStat`, `TermCounter`, `TermSoundBars`, `TermTimeline`, `TermCalendar`, `TermSlider`, `TermRangeSlider`, `TermRulerPicker`, `TermDialPicker`.
2. **An arrangement** of parts, words, lines and icons.
3. **A picture or an icon** for what exists in the world: a person, a car, a fish, a house. A package for a subject of
   its own: a map, a barcode.
4. **A painting** for a shape that the app's own figures make: a tide, the plan of a garden, the taken hours of a day. It
   has to look as if it came with terminal_ui, and this page says how.

## What it stands on

The page: a drawing is directly on it, without a background or a frame. Every position and size is in whole cells of
`context.termGrid`: `grid.cols(…)` across, `grid.lines(…)` down. `TermSnap` with its `fill` on takes the whole width. A
frame with a title is a `TermPane` with its `title:`.

## Colours

- Main shape: `theme.accent`. Where one of many is chosen, or is today, only that one has the accent colour and the others
  are `theme.dim`.
- A second kind: `theme.palette.magenta`. A third: `theme.palette.yellow`.
- What is empty: a dot in `theme.rule` for each cell.
- Now: a block in `theme.foreground`, like the thumb of a `TermSlider`. In a chart its column, a cell wide, is shaded in
  `theme.rule` at .35.
- Good: `theme.success`. Late or low: `theme.warning`. Bad: `theme.danger`. A character is beside them:
  `context.termGlyphs.check`, `context.termGlyphs.warning`, `context.termGlyphs.cross`.
- Grid and axis: `theme.rule`.
- Text: `theme.foreground` for numbers, `theme.dim` for the rest.

## Line, ends, corners, fill

Everything is made of blocks, one for a cell, or of braille dots, two across and four down in a cell:

```dart
/// A line of cells: a block in each one's colour, or the dot of an empty one.
void blocks(
  Canvas canvas,
  TermThemeData theme,
  TermGrid grid,
  List<Color?> cells, {
  int line = 0,
}) {
  final bars = theme.bars, scale = grid.fontSize / theme.grid.fontSize;
  final style = theme.textStyle.apply(fontSizeFactor: scale);
  for (final (i, ink) in cells.indexed) {
    final cell = Offset(grid.cols(i), grid.lines(line)) & grid.cell;
    final paint = Paint()
      ..color = ink ?? theme.rule
      ..isAntiAlias = ink == null;
    if (ink == null ? bars.empty : bars.full case final glyph?) {
      termPaintGlyphCell(canvas, cell, glyph, paint.color, grid, style: style);
    } else if (ink == null) {
      canvas.drawCircle(cell.center, grid.fontSize * .1, paint);
    } else {
      final block = Size(cell.width, grid.fontSize);
      canvas.drawRect(Alignment.center.inscribe(block, cell), paint);
    }
  }
}

/// Any closed [shape] in dots: full ones along its edge, and in it as strong as
/// [inner] says, which is 1 in a ring.
void dotted(
  Canvas canvas,
  TermGrid grid,
  Path shape,
  Color ink, {
  double inner = .35,
}) {
  final w = grid.cellWidth / 2, h = grid.lineHeight / 4;
  final box = shape.getBounds(), faint = ink.withValues(alpha: inner);
  final size = math.max(1.0, grid.cellWidth * (inner == 1 ? .15 : .11));
  for (var y = h / 2; y < box.bottom; y += h) {
    for (var x = w / 2; x < box.right; x += w) {
      if (!shape.contains(Offset(x, y))) continue;
      final near = [
        Offset(x - w, y),
        Offset(x + w, y),
        Offset(x, y - h),
        Offset(x, y + h),
      ];
      final color = near.every(shape.contains) ? faint : ink;
      canvas.drawCircle(Offset(x, y), size, Paint()..color = color);
    }
  }
}

/// A line through points, from left to right, and faint dots under it down to a
/// [foot], or none where [inner] is 0.
void plotted(
  Canvas canvas,
  TermGrid grid,
  List<Offset> points,
  Color ink, {
  required double foot,
  double inner = .35,
}) {
  final from = points.first, to = points.last, past = grid.cellWidth;
  final low = foot - grid.lineHeight / 4;
  final under = [
    Offset(from.dx - past, foot + past),
    from.translate(-past, 0),
    for (final at in points) Offset(at.dx, math.min(at.dy, low)),
    to.translate(past, 0),
    Offset(to.dx + past, foot + past),
  ];
  canvas
    ..save()
    ..clipRect(Rect.fromLTRB(from.dx, 0, to.dx, foot));
  dotted(canvas, grid, Path()..addPolygon(under, true), ink, inner: inner);
  canvas.restore();
}

/// Now: a block in the cell where it falls.
void marked(Canvas canvas, TermThemeData theme, TermGrid grid, Offset at) {
  final left = grid.cols(grid.colsIn(at.dx)),
      top = grid.lines(grid.linesIn(at.dy));
  final block = (Offset(left, top) & grid.cell).deflate(grid.lineHeight * .08);
  canvas.drawRect(block, Paint()..color = theme.foreground);
}
```

- Bars are horizontal, one on a line, between the label and the number, never vertical.
- Kinds in one bar differ in their character too, `█`, `▒`, `╱`, a cell apart. A value in a grid is `░`, `▒`, `▓` or `█`
  in `theme.foreground`. `termPaintGlyphCell(…)` paints one.
- An axis is at the start and at the bottom, `termStrokeWidth(theme, context.termGrid)` wide. A grid is dots, two in a cell.
- A ring is `dotted` with `inner` 1, half a line thick, one `arcTo` forward and one back, open by a quarter at the bottom
  unless it is for a day. What is empty in it is `theme.rule`, and now is a block on it.

## Words

- Large number: `theme.displayStyle`. In a ring `theme.boldStyle` in the main colour, between `[` and `]`.
- Label, above the number, and a scale, on the next line: `theme.dimStyle`. There is no gap between lines.

## Foreign here

- A smooth curve, a diagonal line, a round corner.
- A pie, a needle, a vertical bar.
- A gradient, a shadow, a lighter block.
- Smaller text, capitals, text at an angle.

## In every drawing

- Every line, mark and fill stands for a figure of the app. What stands for nothing goes.
- One function turns a value into a place, and all that is painted uses it.
- Words are `Text` widgets above, below or beside the painting, or in the empty middle of a ring. None lies on a line or
  a fill, and no line runs through one. In a ring they stand in a `FittedBox` with `BoxFit.scaleDown`, .7 of the hole
  wide and high, and no hand goes out from the middle. Paint only a word that moves with its mark.
- Days, or whatever comes in a row, take equal steps over the whole width: a bar in the middle of its step, its word
  below it, all of these words on one line. Gaps in points are those between the bars of one group.
- A ring for a day or a timer is closed and starts at the top. All of it is drawn first, as the empty part, then what
  counts on it. Now, and other points, lie on the band. A full turn is `addOval`, for a band twice, with
  `PathFillType.evenOdd`: `arcTo` draws nothing then.
- A hole in any other shape is a second outline in its path, with `PathFillType.evenOdd` too, or a clip with
  `ClipOp.difference` from `dart:ui`. Cut out with `Path.combine`, it comes back filled in a browser.
- The words of a scale are `ScaleWords`, here below. Those down the side of a drawing come first, unless this page says
  that they stand at its end.
- From right to left the drawing is mirrored, and its words are not.
- A screen reader gets one sentence for the whole: `Semantics(label: …, excludeSemantics: true, child: …)`.
- The width comes from the parent, all of it with `size: const Size.fromHeight(…)`: a `CustomPaint` without a size is 0
  wide in a column. The figures come from the constructor, the colours from the theme, and `shouldRepaint` compares
  them all.

```dart
import 'dart:math' as math;

/// The words of a scale, each centred on its place: 0 at the start of the
/// drawing, 1 at its end. Where two would come closer than 8, every second one
/// stands, or every third. [down] the side of a drawing, 0 is at the top, and
/// the words at both ends stand half out of it, so leave them room:
///
///     SizedBox(
///       height: 160,
///       child: Row(
///         spacing: 8,
///         children: [
///           ScaleWords({0: '21', 1: '9'}, style: style, down: true),
///           Expanded(child: drawing),
///         ],
///       ),
///     )
class ScaleWords extends StatelessWidget {
  const ScaleWords(
    this.words, {
    super.key,
    required this.style,
    this.down = false,
  });

  final Map<double, String> words;
  final TextStyle style;
  final bool down;

  @override
  Widget build(BuildContext context) {
    final places = words.keys.toList()..sort();
    final set = DefaultTextStyle.of(context).style.merge(style);
    Size sizeOf(double place) {
      final painter = TextPainter(
        text: TextSpan(text: words[place], style: set),
        textDirection: Directionality.of(context),
        textScaler: MediaQuery.textScalerOf(context),
      )..layout();
      final size = painter.size;
      painter.dispose();
      return size;
    }

    final sizes = {for (final place in places) place: sizeOf(place)};
    double along(double place) =>
        down ? sizes[place]!.height : sizes[place]!.width;
    final across = [
      for (final size in sizes.values) down ? size.width : size.height,
    ].fold(0.0, math.max);
    return SizedBox(
      width: down ? across : null,
      height: down ? null : across,
      child: LayoutBuilder(
        builder: (context, box) {
          final length = down ? box.maxHeight : box.maxWidth;
          double from(double place) {
            final start = place * length - along(place) / 2;
            return down
                ? start
                : math.max(0, math.min(start, length - along(place)));
          }

          var step = 1;
          bool touches(int i) =>
              from(places[i - step]) + along(places[i - step]) + 8 >
              from(places[i]);
          while ([
            for (var i = step; i < places.length; i += step) i,
          ].any(touches)) {
            step++;
          }
          return Stack(
            clipBehavior: Clip.none,
            children: [
              for (var i = 0; i < places.length; i += step)
                PositionedDirectional(
                  start: down ? null : from(places[i]),
                  end: down ? 0 : null,
                  top: down ? from(places[i]) : 0,
                  child: Text(words[places[i]]!, style: style, maxLines: 1),
                ),
            ],
          );
        },
      ),
    );
  }
}
```

## One, whole

A day from 6 to 22: the hours taken, the ones chosen, and now. All the code on this page is one file, its imports first.

```dart
import 'dart:math' as math;

import 'package:terminal_ui/terminal_parts.dart';

class DayStrip extends StatelessWidget {
  const DayStrip({
    super.key,
    required this.label,
    required this.figure,
    required this.semanticLabel,
    required this.taken,
    required this.chosen,
    required this.now,
  });

  final String label, figure, semanticLabel;
  final List<(double, double)> taken; // (8, 10.5) is 8:00 to 10:30
  final (double, double) chosen;
  final double now;

  @override
  Widget build(BuildContext context) {
    final theme = context.termTheme, grid = context.termGrid;
    return Semantics(
      label: semanticLabel,
      excludeSemantics: true,
      child: Align(
        alignment: AlignmentDirectional.topStart,
        heightFactor: 1,
        child: TermSnap(
          grid: grid,
          fill: true,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(label, style: theme.dimStyle),
              FittedBox(
                fit: BoxFit.scaleDown,
                alignment: AlignmentDirectional.centerStart,
                child: Text(figure, style: theme.displayStyle),
              ),
              Transform.flip(
                flipX: Directionality.of(context) == TextDirection.rtl,
                child: CustomPaint(
                  size: Size.fromHeight(grid.lineHeight),
                  painter: _DayPainter(this, theme, grid),
                ),
              ),
              ScaleWords({
                for (var h = 6; h <= 22; h += 2) (h - 6) / 16: '$h',
              }, style: theme.dimStyle),
            ],
          ),
        ),
      ),
    );
  }
}

class _DayPainter extends CustomPainter {
  const _DayPainter(this.day, this.theme, this.grid);

  final DayStrip day;
  final TermThemeData theme;
  final TermGrid grid;

  @override
  void paint(Canvas canvas, Size size) {
    double x(double hour) => size.width * (hour - 6) / 16;
    int cell(double hour) => (x(hour) / grid.cellWidth).round();
    final cells = List<Color?>.filled(grid.colsIn(size.width), null);
    for (final (from, to) in day.taken) {
      cells.fillRange(cell(from), cell(to), theme.dim);
    }
    cells.fillRange(cell(day.chosen.$1), cell(day.chosen.$2), theme.accent);
    blocks(canvas, theme, grid, cells);
    marked(canvas, theme, grid, Offset(x(day.now), 0));
  }

  @override
  bool shouldRepaint(_DayPainter old) =>
      old.day != day || old.theme != theme || old.grid != grid;
}
```
