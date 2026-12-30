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

## One, whole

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
