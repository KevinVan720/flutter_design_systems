## What it stands on

The page's own paper: no card, no panel, nothing painted behind. Shapes stand on one pencil line. Only a strip or a track
is a box, of paper pressed in: `SketchFrame` draws it, and the painting is its `child:`.

## Colours

- Main shape: `theme.colors.accent`. Where one of many is chosen, or is today, it alone takes the accent and the others
  are `theme.colors.pencil`.
- A second kind: `theme.colors.info`, hatched the other way. A third: `theme.colors.success`, hatched upright.
- Empty part: bare paper; in a box `theme.colors.sunk`.
- Chosen: hatched twice, crosswise. Now: a needle in `theme.colors.text` with a dot in `theme.colors.pencil`.
- Good: `theme.colors.success`. Late or low: `theme.colors.warning`. Bad: `theme.colors.danger`.
- Grid: `theme.colors.hairline`. Axis and marks: `theme.colors.pencil`.
- Words: `theme.colors.text` for figures, `theme.colors.textMuted` for the rest.

## Line, ends, corners, fill

Every line is the pencil's, from a fixed seed, so it is the same in every frame. These two draw all of it:

```dart
/// A line from point to point. Wide: grid 1, mark 1.2, axis 1.4, needle 2,
/// curve 2.2.
void drawn(
  Canvas canvas,
  SketchThemeData theme,
  List<Offset> points,
  Color color,
  double width,
) {
  final path = Path(), hand = SketchRandom(points.first.dx.round());
  final shake = theme.effects.line * (points.length == 2 ? 1.4 : .4);
  for (var i = 1; i < points.length; i++) {
    SketchPencil.stroke(path, hand, points[i - 1], points[i], shake, 0);
  }
  canvas.drawPath(path, _pen(color, width));
}

/// An area hatched by hand: a [box], or any closed [shape]. [under] a curve it
/// is lighter and has no edge.
void hatched(
  Canvas canvas,
  SketchThemeData theme,
  Color color, {
  Rect? box,
  Path? shape,
  bool chosen = false,
  bool under = false,
}) {
  final rect = box ?? shape!.getBounds(), inside = Path();
  final rough = theme.effects.line, hatch = theme.effects.hatch;
  final seed = rect.left.round() + 1;
  final edge = box != null
      ? SketchPencil.box(
          seed,
          rect,
          wobble: 1.5 * rough,
          overshoot: .8 * rough,
          fill: inside,
        )
      : SketchPencil.trace(
          seed,
          shape!,
          wobble: 1.5 * rough,
          over: 0,
          fill: inside,
        );
  final ink = color.withValues(alpha: chosen ? .9 : (under ? .45 : .6));
  canvas
    ..save()
    ..clipPath(inside);
  if (hatch.pattern == SketchHatchPattern.solid) {
    canvas.drawPath(inside, Paint()..color = ink);
  }
  for (final falling in [false, if (chosen) true]) {
    hatch.paint(
      canvas,
      rect,
      seed: seed,
      gap: under ? 8.5 : 6.4,
      width: chosen && !falling ? 1.6 : (under ? 1 : 1.2),
      color: ink,
      falling: falling,
    );
  }
  canvas.restore();
  if (!under) canvas.drawPath(edge, _pen(color, chosen ? 2.2 : 1.6));
}

Paint _pen(Color color, double width) => Paint()
  ..style = PaintingStyle.stroke
  ..strokeCap = StrokeCap.round
  ..strokeJoin = StrokeJoin.round
  ..strokeWidth = width
  ..color = color;
```

- Corners are square, and the strokes cross there by a hair. Bars stand a tenth of their step apart, 56 wide at most.
  Nought is a dash 2 wide, 4 above the axis.
- A point is a ring of radius 3.2, 1.6 wide, with `theme.colors.paper` inside. The chosen one is a disc of 4.5 on one of
  6.5 in `theme.colors.paper`, with a mark down to the axis. `SketchPencil.disc` draws both.
- A dial or a thin ring is a pencil line 1.4 wide, the part reached a line of 3 in the main colour, 4 inside the first,
  with marks 11 long across both. A ring of some width is `hatched`, each piece a `shape`.
- A place that still waits for something has a dashed edge: `SketchPen.dashPath(…, const [7, 5])`.

## Words

- Large figure: `theme.textTheme.display`, by hand, its unit too. On a dial `theme.textTheme.title`.
- Label, above the figure: `theme.textTheme.bodySmall`, muted by itself.
- A scale: `theme.textTheme.bodySmall`, 8 off the drawing. The chosen one's word is `theme.colors.accent`.
- Figures that stand in a row or change have `FontFeature.tabularFigures()`.

## Foreign here

- A ruled line, a true circle, a rounded corner.
- A flat block of colour, a gradient, a shadow. Only dots and a thin meter are flat.
- A dashed grid, or an axis up the side.
- Words on hatching: a bar's value stands above it.
- Words in capitals or at an angle, doodles, arrows.
- More shake than here: the hand is steady.

## One, whole

```dart
import 'package:sketch_ui/sketch_ui.dart';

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
    final theme = context.sketchTheme, c = theme.colors, type = theme.textTheme;
    final tick = type.bodySmall.copyWith(
      fontFeatures: const [FontFeature.tabularFigures()],
    );
    return Semantics(
      label: semanticLabel,
      excludeSemantics: true,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(label, style: type.bodySmall),
          Text(figure, style: type.display),
          const SizedBox(height: SketchSpacing.medium),
          SketchFrame(
            seed: sketchSeed(label),
            decoration: SketchDecoration(
              fill: c.sunk,
              edge: c.pencil,
              stroke: theme.stroke,
            ),
            child: Transform.flip(
              flipX: Directionality.of(context) == TextDirection.rtl,
              child: CustomPaint(
                size: const Size.fromHeight(40),
                painter: _DayPainter(this, theme),
              ),
            ),
          ),
          const SizedBox(height: SketchSpacing.small),
          ScaleWords({
            for (var h = 6; h <= 22; h += 2) (h - 6) / 16: '$h',
          }, style: tick),
        ],
      ),
    );
  }
}

class _DayPainter extends CustomPainter {
  const _DayPainter(this.day, this.theme);

  final DayStrip day;
  final SketchThemeData theme;

  @override
  void paint(Canvas canvas, Size size) {
    final c = theme.colors;
    double x(double hour) => size.width * (hour - 6) / 16;
    Rect span((double, double) s) =>
        Rect.fromLTRB(x(s.$1), 1, x(s.$2), size.height - 1);
    for (final hours in day.taken) {
      hatched(canvas, theme, c.pencil, box: span(hours));
    }
    hatched(canvas, theme, c.accent, box: span(day.chosen), chosen: true);
    final top = Offset(x(day.now), -6), foot = Offset(top.dx, size.height + 4);
    drawn(canvas, theme, [top, foot], c.text, 2);
    final hub = Rect.fromCircle(center: top, radius: 4);
    final dot = SketchPencil.disc(7, hub, wobble: .5 * theme.effects.line);
    canvas.drawPath(dot, Paint()..color = c.pencil);
  }

  @override
  bool shouldRepaint(_DayPainter old) => old.day != day || old.theme != theme;
}
```
