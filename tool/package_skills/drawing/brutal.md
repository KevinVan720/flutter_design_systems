## What it stands on

The bare page: no panel holds a chart, and nothing is painted behind it. A strip or a track is a `BrutalSurface`, a box
in the rule: 28 high with pieces in it, 16 with one. The painting lies on it.

## Colours

- Main shape: `theme.colors.blue`, in a rule of `theme.ruleColor`.
- A second kind: `theme.colors.pink`. A third: `theme.colors.violet`.
- Empty part: `theme.colors.surface` in the rule. A figure that is missing: `theme.colors.paper`, crossed out in
  `theme.colors.textMuted`.
- How much, cell by cell: five steps of `Color.lerp(theme.colors.surface, theme.colors.blue, …)`, from .2 to 1.
- Chosen: ink, `theme.colors.foreground`.
- Now: `theme.colors.signal`, in the rule.
- Good: `theme.colors.blue`. Late or low: `theme.colors.signal`. Bad: `theme.colors.danger`.
- Grid: `Color.lerp(theme.colors.paper, theme.colors.textMuted, .35)`. Axis: `theme.ruleColor`.
- Words: `theme.colors.foreground` for figures, `theme.colors.textMuted` for the rest.

## Line, ends, corners, fill

All is flat colour in one heavy rule. These three draw it:

```dart
/// A flat block of [color] in the rule: a [box], or any closed [shape].
/// [raised] it stands on the hard shadow. [under] a curve it has no rule.
void block(
  Canvas canvas,
  BrutalThemeData theme,
  Color color, {
  Rect? box,
  Path? shape,
  bool raised = false,
  bool under = false,
}) {
  final path = shape ?? (Path()..addRect(box!)), rule = theme.borderWidth;
  if (raised) {
    final shadow = theme.shadow, dark = theme.shadowColor;
    final cast = path.shift(shadow.offset);
    final heavy = rule > 0 ? rule : BrutalMetrics.borderWidth;
    if (shadow.fill == BrutalShadowFill.solid) {
      canvas.drawPath(cast, Paint()..color = dark);
    } else if (shadow.fill == BrutalShadowFill.outline) {
      canvas.drawPath(cast, _pen(dark, heavy));
    }
    canvas
      ..save()
      ..clipPath(cast);
    final area = cast.getBounds();
    brutalPaintPattern(canvas, area, shadow, dark, ruleWidth: heavy);
    canvas.restore();
  }
  canvas.drawPath(path, Paint()..color = color);
  if (under || rule == 0) return;
  final edge = box == null ? path : (Path()..addRect(box.deflate(rule / 2)));
  canvas.drawPath(edge, _pen(theme.ruleColor, rule));
}

/// A piece of a ring, for [block]. Angles in radians, 0 at three o'clock; the
/// whole ring sweeps 6.283.
Path band(Offset centre, double radius, double from, double sweep) {
  Rect at(double r) => Rect.fromCircle(center: centre, radius: r);
  return Path()
    ..arcTo(at(radius + 10), from, sweep, true)
    ..arcTo(at(radius - 10), from + sweep, -sweep, false)
    ..close();
}

/// A line through [points]. Grid 1 and [dashed], axis and mark
/// theme.borderWidth, curve 3.
void line(
  Canvas canvas,
  List<Offset> points,
  Color color,
  double width, {
  bool dashed = false,
}) {
  final path = Path()..addPolygon(points, false), pen = _pen(color, width);
  if (!dashed) return canvas.drawPath(path, pen);
  for (final run in path.computeMetrics()) {
    for (var at = 0.0; at < run.length; at += 8) {
      canvas.drawPath(run.extractPath(at, at + 4), pen);
    }
  }
}

Paint _pen(Color color, double width) => Paint()
  ..style = PaintingStyle.stroke
  ..strokeWidth = width
  ..color = color;
```

- Corners are square, joins sharp, ends cut off. Pieces that touch share one rule.
- The hard shadow means press. In a drawing only bars, a ring and a grid of cells have it; a strip, a track and an area
  are flat.
- Bars take seven tenths of their step. Nought is a stub 2 high.
- A ring or an arc is 20 thick: a raised `band` of `theme.colors.surface`, and on it one of `theme.colors.blue` from the
  start to the reading. A gauge is 270° of it, open at the foot, with its figure in the middle.
- A line has the colour of its kind and goes straight from point to point: a curve needs a point every few pixels. Over
  an area it is `theme.ruleColor`.
- A point is a square of 10. The one that counts is 16, `theme.colors.signal`, raised, with a rule down to the axis. On
  a ring it sits upright on the band.
- Now on a strip is a block 10 wide, 4 out above and below.
- The axis runs along the foot and up the side where the scale begins.

## Words

- Large figure: `theme.textTheme.headline`, its unit `theme.textTheme.title` in `theme.colors.textMuted`.
- Label, above the figure: `theme.textTheme.caption`, in capitals by `theme.letters(…)`.
- A scale: `theme.textTheme.caption` in `theme.colors.textMuted`, 8 off the drawing.
- Figures have `FontFeature.tabularFigures()`.

## Foreign here

- A round corner, a round end, a round dot.
- A block of colour without its rule, or two that touch without one between them.
- A gradient, a soft shadow, a see-through colour.
- A thin line: only the grid is thinner than the rule.
- A line that bends between its points.

## One, whole

```dart
import 'package:brutal_ui/brutal_ui.dart';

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
    final theme = BrutalTheme.of(context), type = theme.textTheme;
    final c = theme.colors;
    const tabular = [FontFeature.tabularFigures()];
    return Semantics(
      label: semanticLabel,
      excludeSemantics: true,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        spacing: BrutalSpacing.small,
        children: [
          Text(theme.letters(label), style: type.caption),
          Text(figure, style: type.headline.copyWith(fontFeatures: tabular)),
          Transform.flip(
            flipX: Directionality.of(context) == TextDirection.rtl,
            child: CustomPaint(
              foregroundPainter: _DayPainter(this, theme),
              child: SizedBox(
                height: 28,
                child: BrutalSurface(
                  decoration: BrutalSurfaceDecoration(
                    fill: c.surface,
                    border: theme.ruleColor,
                    foreground: c.foreground,
                  ),
                ),
              ),
            ),
          ),
          ScaleWords(
            {for (var h = 6; h <= 22; h += 2) (h - 6) / 16: '$h'},
            style: type.caption.copyWith(
              color: c.textMuted,
              fontFeatures: tabular,
            ),
          ),
        ],
      ),
    );
  }
}

class _DayPainter extends CustomPainter {
  const _DayPainter(this.day, this.theme);

  final DayStrip day;
  final BrutalThemeData theme;

  @override
  void paint(Canvas canvas, Size size) {
    final c = theme.colors;
    double x(double hour) => size.width * (hour - 6) / 16;
    Rect span((double, double) s) =>
        Rect.fromLTRB(x(s.$1), 0, x(s.$2), size.height);
    for (final hours in day.taken) {
      block(canvas, theme, c.blue, box: span(hours));
    }
    block(canvas, theme, c.foreground, box: span(day.chosen));
    final now = Rect.fromLTRB(-5, -4, 5, size.height + 4);
    block(canvas, theme, c.signal, box: now.translate(x(day.now), 0));
  }

  @override
  bool shouldRepaint(_DayPainter old) => old.day != day || old.theme != theme;
}
```
