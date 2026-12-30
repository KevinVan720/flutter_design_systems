## What it stands on

The `ComicPanel` of its subject, or the bare page: a drawing brings no ground. A strip is a box of `theme.colors.card`
in the ink line, 54 high.

## Colours

- Main shape: `theme.colors.series.first`. A second kind: `theme.colors.drama`. A third: `theme.colors.shade`.
- In a strip what is done is flat `theme.colors.caption`. Other kinds are dots on the box: `theme.colors.shade`, small,
  then large, then `theme.colors.drama`.
- What fills up, a meter or an arc: `theme.colors.shadeTint` under dots of `theme.colors.shade`.
- Empty part: `theme.colors.card` in a strip, `theme.colors.track` in a meter or an arc.
- Chosen, or the reader's own: `theme.colors.primary`, flat. Now: `theme.colors.caption`, flat.
- Good: `theme.colors.tones.success`. Late or low: `theme.colors.tones.warning`. Bad: `theme.colors.tones.danger`.
- Ink line: `theme.colors.darkModeLine`. Grid: `theme.colors.divider`. Base line: `theme.colors.text`.
- Words: `theme.colors.text` for figures, `theme.colors.textSecondary` for the rest.

## Line, ends, corners, fill

Flat colour or dots, in an ink line. These three draw it:

```dart
/// A [box], or any closed [shape], in the ink line: [flat] colour, [dots] of
/// [size], or both. A bar is [cast]: it stands on the hard shadow. [under] a
/// curve it is dots alone.
void printed(
  Canvas canvas,
  ComicThemeData theme,
  double dpr, {
  Rect? box,
  Path? shape,
  Color? flat,
  Color? dots,
  double size = 1.6,
  bool cast = false,
  bool under = false,
}) {
  final path = shape ?? (Path()..addRect(box!)), c = theme.colors;
  if (cast) {
    final step = theme.print.step(3 * theme.depth, TextDirection.ltr);
    final plate = theme.print.plate ?? c.outline;
    canvas.drawPath(path.shift(step), comicFillPaint(plate));
  }
  if (flat != null) canvas.drawPath(path, comicFillPaint(flat));
  if (dots != null) {
    theme.screen.paintPath(
      canvas,
      path,
      dots,
      dpr: dpr,
      pitch: under ? 5 : 7,
      radius: under ? 1.05 : size,
    );
  }
  if (under) return;
  final rim = theme.borderWidth(), ink = cast ? c.outline : c.darkModeLine;
  final edge = box == null ? path : (Path()..addRect(box.deflate(rim / 2)));
  theme.pen.paintPath(canvas, edge, ink, rim);
}

/// An arc 16 thick, for [printed], round at its ends; [cut], it ends straight.
/// Angles in radians, 0 at three o'clock.
Path band(
  Offset centre,
  double radius,
  double from,
  double sweep, {
  bool cut = false,
}) {
  Rect at(double r) => Rect.fromCircle(center: centre, radius: r);
  Offset on(double angle, double r) =>
      centre + Offset.fromDirection(angle, radius + r);
  const cap = Radius.circular(8);
  final to = from + sweep,
      path = Path()..arcTo(at(radius + 8), from, sweep, true);
  if (!cut) path.arcToPoint(on(to, -8), radius: cap);
  return path
    ..arcTo(at(radius - 8), to, -sweep, false)
    ..arcToPoint(on(from, 8), radius: cap)
    ..close();
}

/// A line through [points]: grid 1, needle 1.5, base line 2, curve 2.5. A
/// curve too pale for the paper lies on ink.
void line(
  Canvas canvas,
  ComicThemeData theme,
  List<Offset> points,
  Color color,
  double width,
) {
  final path = comicPolyPath(points, close: false), c = theme.colors;
  double apart(Color other) => RawPalette.contrastRatio(color, other);
  final pale = width == 2.5 && apart(c.card) < apart(c.text);
  for (final (ink, wide) in [if (pale) (c.text, 5.0), (color, width)]) {
    final pen = comicStrokePaint(ink, wide);
    if (pale) pen.strokeJoin = StrokeJoin.round;
    if (pale) pen.strokeCap = StrokeCap.round;
    canvas.drawPath(path, pen);
  }
}
```

- Corners are square. Pieces that touch share one ink line.
- Bars take six tenths of their step, 44 at most. Nought is a stub 2 high. Their line and shadow are
  `theme.colors.outline`, black in the dark too.
- An arc is 270° of a `band`, open at the foot: all of it in `theme.colors.track`, then the part that is reached, `cut`.
  Its figure stands in the middle. Now on it is a disc of radius 11.
- A curve needs a point every few pixels.
- A point is a square of 6 in the line's colour. The chosen one is 10, on a needle in `theme.colors.textSecondary`.
- Now is a disc of radius 7 on a needle.
- How much, cell by cell: dots of 1, 1.6, 2.2 and 2.8, then flat. Cells stand 4 apart.

## Words

- Large figure: `theme.type.section`, through `comicDisplayFor(…)`; its unit `theme.type.item`.
- Label, above the figure: a `ComicCaption`. In an arc, below it: `theme.type.label` in `theme.colors.textSecondary`.
- A scale: `theme.type.small`, 8 off the drawing.
- Figures are `.tabular`.

## Foreign here

- A gradient, a soft shadow, a see-through colour: what is lighter is dots.
- A colour without its ink line, or two that touch without one between them.
- A round corner or a round end: only an arc's ends and discs are round.
- Balloons, bursts, action lines.

## One, whole

```dart
import 'package:comic_ui/comic_parts.dart';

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
    final theme = ComicTheme.of(context), type = theme.type;
    return Semantics(
      label: semanticLabel,
      excludeSemantics: true,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          ComicCaption(Text(label), free: true),
          const SizedBox(height: ComicSpace.close),
          Text(figure, style: comicDisplayFor(figure, type.section).tabular),
          const SizedBox(height: ComicSpace.gap),
          Transform.flip(
            flipX: Directionality.of(context) == TextDirection.rtl,
            child: CustomPaint(
              size: const Size.fromHeight(54),
              painter: _DayPainter(
                this,
                theme,
                MediaQuery.devicePixelRatioOf(context),
              ),
            ),
          ),
          const SizedBox(height: ComicSpace.close),
          ScaleWords({
            for (var h = 6; h <= 22; h += 2) (h - 6) / 16: '$h',
          }, style: type.small.tabular),
        ],
      ),
    );
  }
}

class _DayPainter extends CustomPainter {
  const _DayPainter(this.day, this.theme, this.dpr);

  final DayStrip day;
  final ComicThemeData theme;
  final double dpr;

  @override
  void paint(Canvas canvas, Size size) {
    final c = theme.colors;
    double x(double hour) => size.width * (hour - 6) / 16;
    Rect span((double, double) s) =>
        Rect.fromLTRB(x(s.$1), 0, x(s.$2), size.height);
    printed(canvas, theme, dpr, box: Offset.zero & size, flat: c.card);
    for (final hours in day.taken) {
      printed(canvas, theme, dpr, box: span(hours), dots: c.shade);
    }
    printed(canvas, theme, dpr, box: span(day.chosen), flat: c.primary);
    final top = Offset(x(day.now), 0), foot = Offset(top.dx, size.height);
    line(canvas, theme, [top, foot], c.darkModeLine, 1.5);
    final disc = Path()..addOval(Rect.fromCircle(center: top, radius: 7));
    printed(canvas, theme, dpr, shape: disc, flat: c.caption);
  }

  @override
  bool shouldRepaint(_DayPainter old) =>
      old.day != day || old.theme != theme || old.dpr != dpr;
}
```
