## What it stands on

The bare page: no card, no frame. Shapes stand on a double rule of brass. Only a strip or a track is a box:
`theme.colors.sunk` in a hairline of `theme.colors.lineStrong`, 1 clear of what lies in it.

## Colours

- Main shape: `theme.colors.accent`.
- A second kind: `theme.colors.info`. A third: `theme.colors.success`. More: `lacquerSeriesColor(theme.colors, 3)`.
- Empty part: `theme.colors.sunk`.
- Chosen: `theme.colors.lacquer`, the red. Words on it are `theme.colors.onLacquer`. The others keep their colour.
- Now: a hairline with a lozenge, both `theme.colors.metal`.
- Good: `theme.colors.success`. Late or low: `theme.colors.warning`. Bad: `theme.colors.danger`.
- Grid: `theme.colors.line`. Axis, edges and points: `theme.colors.metal`.
- Little to much of one thing: `Color.lerp(theme.colors.sunk, theme.colors.lacquer, …)` in four steps, .34 to 1.
- Words: `theme.colors.text` for figures, `theme.colors.textMuted` for the rest.

## Line, ends, corners, fill

Colour lies in flat blocks; brass is a line on them, round them or under them. These draw all of it:

```dart
import 'dart:math' as math;

/// A line from point to point, ruled and never smoothed. Wide: a curve 2, all
/// else `theme.stroke`.
void strung(Canvas canvas, List<Offset> points, Color color, double width) =>
    canvas.drawPath(
      Path()..addPolygon(points, false),
      _pen(color, width)
        ..strokeJoin = StrokeJoin.round
        ..strokeCap = points.length > 2 ? StrokeCap.round : StrokeCap.butt,
    );

/// The double rule of brass that shapes stand on. Laid last, over their feet.
void ruled(Canvas canvas, LacquerThemeData theme, Offset from, double width) {
  for (final y in [from.dy, from.dy + 2 + theme.stroke]) {
    final ends = [Offset(from.dx, y), Offset(from.dx + width, y)];
    strung(canvas, ends, theme.colors.metal, theme.stroke);
  }
}

/// An area of lacquer: a [box] with a line of brass let into it, or any closed
/// [shape] with one round it. [under] a curve it is a thin wash without brass.
void inlaid(
  Canvas canvas,
  LacquerThemeData theme,
  Color color, {
  Rect? box,
  Path? shape,
  bool under = false,
}) {
  final brass = theme.colors.metal, ground = theme.colors.background;
  final area = shape ?? (Path()..addRect(box!));
  final fill = under ? color.withValues(alpha: .18) : color;
  canvas.drawPath(area, Paint()..color = fill);
  if (under) return;
  if (box == null) {
    canvas
      ..drawPath(area, _pen(ground, 3))
      ..drawPath(area, _pen(brass, theme.stroke));
  } else if (box.shortestSide >= 12) {
    // Brass does not show on brass: there the ground shows through instead.
    final a = color.computeLuminance(), b = brass.computeLuminance();
    final shows = (math.max(a, b) + .05) / (math.min(a, b) + .05) >= 1.6;
    final line = shows
        ? brass.withValues(alpha: .8)
        : ground.withValues(alpha: .45);
    lacquerPaintInlay(canvas, box, line, stroke: theme.stroke);
  }
}

/// A point: a lozenge of brass, or larger in the [chosen] one's own colour.
void lozenge(
  Canvas canvas,
  LacquerThemeData theme,
  Offset at, [
  Color? chosen,
]) {
  final (rim, size) = chosen == null ? (9.0, 7.0) : (13.0, 9.0);
  Path cut(double wide) => lacquerLozengePath(at, Size.square(wide));
  canvas
    ..drawPath(cut(rim), Paint()..color = theme.colors.background)
    ..drawPath(cut(size), Paint()..color = chosen ?? theme.colors.metal);
}

Paint _pen(Color color, double width) => Paint()
  ..style = PaintingStyle.stroke
  ..strokeWidth = width
  ..color = color;
```

- Corners are square. Bars are 56 wide at most, 4 apart in a group, each with a cap of brass 2 high; nought is the cap
  alone.
- Points 18 apart or more have their lozenges. From the chosen one a hairline of brass goes down to the axis. A chosen
  box is `lacquerPaintPlaque`.
- A ring is a band 10 wide with flat ends: `theme.colors.sunk` all the way, on it the part that is reached, a hairline
  of brass along both edges, and `lacquerLozengePath(at, Size.square(17))` where the reading ends or now is. A pie's
  shares are `inlaid` shapes.
- A place that still waits for something has a dashed edge, 6 on and 4 off.

## Words

- Large figure: `theme.textTheme.display`. In a ring `theme.textTheme.figure`.
- Label, above the figure and like it in the middle: `theme.textTheme.secondary` in `theme.colors.textMuted`.
- A scale: the same, 8 below the drawing. The chosen one's word is `theme.colors.text`.
- Figures have `FontFeature.tabularFigures()`.

## Foreign here

- A rounded corner, a round dot, a curve smoothed between its points.
- A glow, a shadow, a gradient: only knobs and progress are polished.
- `theme.colors.metal` as a surface: it is a line, a cap or a lozenge.
- A dashed grid, an upright one, an axis up the side.
- A fan, a zigzag, a stepped corner: ornament belongs to the parts.

## One, whole

```dart
import 'package:lacquer_ui/lacquer_parts.dart';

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
    final theme = LacquerTheme.of(context), type = theme.textTheme;
    final small = type.secondary.copyWith(
      color: theme.colors.textMuted,
      fontFeatures: const [FontFeature.tabularFigures()],
    );
    return Semantics(
      label: semanticLabel,
      excludeSemantics: true,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(label, textAlign: TextAlign.center, style: small),
          Text(figure, textAlign: TextAlign.center, style: type.display),
          const SizedBox(height: LacquerSpacing.medium),
          Transform.flip(
            flipX: Directionality.of(context) == TextDirection.rtl,
            child: CustomPaint(
              size: const Size.fromHeight(44),
              painter: _DayPainter(this, theme),
            ),
          ),
          const SizedBox(height: LacquerSpacing.small),
          ScaleWords({
            for (var h = 6; h <= 22; h += 2) (h - 6) / 16: '$h',
          }, style: small),
        ],
      ),
    );
  }
}

class _DayPainter extends CustomPainter {
  const _DayPainter(this.day, this.theme);

  final DayStrip day;
  final LacquerThemeData theme;

  @override
  void paint(Canvas canvas, Size size) {
    final c = theme.colors, line = theme.stroke, box = Offset.zero & size;
    double x(double hour) => size.width * (hour - 6) / 16;
    Rect span((double, double) s) =>
        Rect.fromLTRB(x(s.$1), line + 1, x(s.$2), size.height - line - 1);
    canvas
      ..drawRect(box, Paint()..color = c.sunk)
      ..drawRect(box.deflate(line / 2), _pen(c.lineStrong, line));
    for (final hours in day.taken) {
      inlaid(canvas, theme, c.accent, box: span(hours));
    }
    const shape = LacquerTrimShape.pins;
    lacquerPaintPlaque(canvas, span(day.chosen), theme, 1, shape: shape);
    final top = Offset(x(day.now), -6), foot = Offset(top.dx, size.height + 4);
    strung(canvas, [top, foot], c.background, 3);
    strung(canvas, [top, foot], c.metal, line);
    lozenge(canvas, theme, top);
  }

  @override
  bool shouldRepaint(_DayPainter old) => old.day != day || old.theme != theme;
}
```
