## What it stands on

A sunken well with corners of one pixel, `canvas.well(…)`, on the page itself, in no `PixelCard`. The words of its
scales stand in it too, 4 off its edge. A ring, loose cells or a lone line has none.

## Colours

- Main shape: `theme.colors.fill.face`. Where one of many is chosen, or is today, it alone takes the fill and the others
  are `theme.colors.key.shade`. A line or dots with less than 3:1 on their ground take `theme.colors.fill.shade`.
- A second kind: `theme.colors.success.face`, then `theme.colors.warning.face`.
- Empty part: `theme.colors.well.face` in the same outline.
- Under a finger: `theme.colors.focus` in place of its colour.
- Now: dots in `theme.colors.textMuted`, and on them the charts' picked point.
- Good: `theme.colors.success.face`. Late or low: `theme.colors.warning.face`. Bad: `theme.colors.danger.face`.
- Outline: `theme.colors.edge`, for every colour. Grid: `theme.colors.textFaint`. Floor: `theme.colors.textMuted`.
- Words: `theme.colors.text` for figures, `theme.colors.textMuted` for the rest.

## Line, ends, corners, fill

Paint with `PixelPaint`, not `CustomPaint`. Its `minSize:`, its `PixelCanvas` and every size here count pixels of the
art. Other widgets, such as the box of a scale down the side, take `PixelGrid.of(context).art(…)` for as many.

```dart
/// Any closed [shape] in an outline of one pixel. [level] of every 16 pixels
/// in it are filled.
void filled(
  PixelCanvas canvas,
  PixelColors c,
  Path shape,
  Color face, {
  int level = 16,
}) {
  final box = shape.getBounds();
  final on = {
    for (var y = box.top.floor(); y < box.bottom; y++)
      for (var x = box.left.floor(); x < box.right; x++)
        if (shape.contains(Offset(x + .5, y + .5))) (x, y),
  };
  final inside = PixelRuns(canvas.height), edge = PixelRuns(canvas.height);
  for (final (x, y) in on) {
    final near = [(x - 1, y), (x + 1, y), (x, y - 1), (x, y + 1)];
    (near.every(on.contains) ? inside : edge).add(y, x, x + 1);
  }
  for (final (x, y, w, h) in inside.rects()) {
    canvas.dither(x, y, w, h, face, level);
  }
  canvas.runs(edge, c.edge);
}

/// A line in steps, one pixel wide, and dots under it down to a [foot].
void stepped(
  PixelCanvas canvas,
  List<Offset> points,
  Color ink, {
  double foot = 0,
  int level = 5,
}) {
  final tops = <int, int>{};
  for (var i = 1; i < points.length; i++) {
    final x0 = points[i - 1].dx.floor(), y0 = points[i - 1].dy.floor();
    final dx = points[i].dx.floor() - x0, dy = points[i].dy.floor() - y0;
    final steps = math.max(1, math.max(dx.abs(), dy.abs()));
    for (var s = 0; s <= steps; s++) {
      final x = x0 + (dx * s / steps).round();
      final y = y0 + (dy * s / steps).round();
      canvas.rect(x, y, 1, 1, ink);
      tops[x] = math.min(y, tops[x] ?? y);
    }
  }
  tops.forEach((x, y) {
    canvas.dither(x, y + 1, 1, foot.floor() - y - 1, ink, level);
  });
}

/// Now: dots down to the [foot], and on them the charts' picked point.
void marked(PixelCanvas canvas, PixelColors c, Offset at, double foot) {
  final x = at.dx.floor(), y = at.dy.floor();
  for (var dot = 0; dot < foot; dot += 2) {
    canvas.rect(x, dot, 1, 1, c.textMuted);
  }
  canvas
    ..rect(x - 2, y - 2, 5, 5, c.edge)
    ..rect(x - 1, y - 1, 3, 3, c.focus);
}
```

- One weight, 1, for line, outline, floor and grid. The grid is dots, every second pixel:
  `canvas.dots(0, y, canvas.width, ink)`.
- Corners are square. Bars are 12 wide at most, 1 apart in a group. Nought is a stub, 1 high.
- A point is a square of 3 in its line's colour, left out where two are closer than 6.
- A ring is 7 wide and cut straight: a shape of one `arcTo` on and one back, 7 further in. An open one has a gap
  of a quarter at the foot and is filled up to now.
- `level` is 5 under a line, 10 under a second. For a value it goes up by 4.

## Words

- Every word is a `PixelText`. Write it for the `Text` in `ScaleWords` too, or that lands between two pixels.
- Large figure: `theme.textTheme.display` in a `PixelText` with `fit: true`. In a ring `theme.textTheme.label`.
- Label, above the figure, and a scale, 1 below the floor: `theme.textTheme.caption` in `theme.colors.textMuted`.

## Foreign here

- A line 2 wide, a longer dash, a slope or a round without steps, an axis up the side.
- Half see-through colour, a gradient, a shadow. What is paler has fewer dots.
- A band or a drop under a shape, as a key has.
- Words on a shape, or at an angle.

## One, whole

```dart
import 'dart:math' as math;

import 'package:pixel_art_ui/pixel_art_ui.dart';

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
    final theme = PixelTheme.of(context), c = theme.colors;
    final small = theme.textTheme.caption.copyWith(color: c.textMuted);
    return Semantics(
      label: semanticLabel,
      excludeSemantics: true,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          PixelText(label, style: small),
          const PixelGapY(2),
          PixelText(figure, fit: true, style: theme.textTheme.display),
          const PixelGapY(4),
          PixelPaint(
            painter: (canvas) => canvas.well(
              colors: c,
              effects: theme.relief,
              corner: PixelCorners.small,
            ),
            child: Padding(
              padding: EdgeInsets.all(PixelGrid.of(context).art(4)),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  PixelPaint(
                    minSize: (0, 24),
                    painter: (canvas) => _paint(canvas, c),
                  ),
                  const PixelGapY(1),
                  ScaleWords({
                    for (var h = 6; h <= 22; h += 2) (h - 6) / 16: '$h',
                  }, style: small),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _paint(PixelCanvas canvas, PixelColors c) {
    final wide = canvas.width, foot = canvas.height - 1.0;
    double x(double hour) {
      final at = wide * (hour - 6) / 16;
      return canvas.rtl ? wide - at : at;
    }

    void block((double, double) s, Color face) {
      final box = Rect.fromPoints(Offset(x(s.$1), 6), Offset(x(s.$2), foot));
      filled(canvas, c, Path()..addRect(box), face);
    }

    for (final hours in taken) {
      block(hours, c.key.shade);
    }
    block(chosen, c.fill.face);
    canvas.rect(0, foot.floor(), wide, 1, c.textMuted);
    marked(canvas, c, Offset(x(now), 2), foot);
  }
}
```
