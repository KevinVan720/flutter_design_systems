## What it stands on

`NothingCard(child: …)`: with 16 of space inside, without an outline or a shadow. A drawing can be directly on the page
too. An empty bar has no box: its empty places are dots.

## Colours

- Main shape: `theme.colors.ink`.
- A second and a third kind: greys between that and `theme.colors.inkFaint`, never a colour. The i-th of three is
  `Color.lerp(theme.colors.ink, theme.colors.inkFaint, i / 2)!`.
- What is empty: `theme.colors.dotOff`. In a flat bar
  `theme.colors.ink.withValues(alpha: theme.colors.isDark ? .12 : .18)`.
- Chosen: `theme.colors.accent`, once in a drawing. A chosen bar keeps its colour, and the others get
  `.withValues(alpha: .36)`.
- Now: `theme.colors.accent` too. Where the chosen one has it, a dot 4 wide in `theme.colors.danger` below its place, as
  for today in the calendar, with a thin line in `theme.colors.tick` to it.
- Good: `theme.colors.ink`. Late or low: `theme.colors.warning`. Bad, or past a limit: `theme.colors.danger`.
- Grid: `theme.colors.line`. Marks of a scale: `theme.colors.tick`, the main ones `theme.colors.ink`.
- Text: `theme.colors.ink` for numbers, `theme.colors.inkMuted` for the rest.

## Line, ends, corners, fill

An amount is made of dots, a change over time is a line with fine dots below it, a ring is made of short lines:

```dart
/// Dots in [area], [across] in a row, each in the colour that [of] gives for
/// its middle. Null leaves a dot out, so that they can fill any shape.
void dots(Canvas canvas, Rect area, int across, Color? Function(Offset at) of) {
  final step = area.width / across, paint = Paint();
  final rows = math.max(1, (area.height / step).round());
  for (var i = 0; i < across * rows; i++) {
    final at = area.topLeft + Offset(i % across + .5, i ~/ across + .5) * step;
    if (of(at) case final color?) {
      canvas.drawCircle(at, step / 4, paint..color = color);
    }
  }
}

/// Fine dots in any closed [shape], such as the area below a curve.
void shaded(Canvas canvas, Path shape, Color color) {
  final box = shape.getBounds();
  final paint = Paint()..color = color.withValues(alpha: .4);
  canvas
    ..save()
    ..clipPath(shape);
  for (var y = box.top + 6; y < box.bottom; y += 6) {
    for (var x = box.left + 3; x < box.right; x += 6) {
      canvas.drawCircle(Offset(x, y), 1, paint);
    }
  }
  canvas.restore();
}

/// A line from point to point: a curve is 2 wide, a grid and a mark 1.
void drawn(Canvas canvas, List<Offset> points, Color color, double width) =>
    canvas.drawPath(
      Path()..addPolygon(points, false),
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round
        ..strokeWidth = width
        ..color = color,
    );
```

- Dots are 4 to 8 wide, half of their step. A bar is one column of them, in an area 16 wide from the base to the top of
  the scale.
- A dot is never cut, and its colour shows its share: half full is `Color.lerp(theme.colors.dotOff, theme.colors.ink, .5)!`.
- A ring or an arc is made of short lines, `drawn` from its edge inwards: 60 for a whole ring, .06 of its width long, 3 wide.
  They are `theme.colors.ink` up to the value, then `theme.colors.dotOff`. An arc is open at the bottom for a quarter.
  Now is a circle in `theme.colors.accent` inside them, its radius .05 of the width, .7 of the way from the middle to the
  edge.
- A point on a curve is a circle of radius 6 on one of 8 in `theme.colors.card`, with a thin line as high as the chart.
- Shares of a whole are flat blocks, 40 high, 2 apart, with corners of 2, and `theme.corners.group` at both ends.

## Words

- Large number: `theme.textTheme.figure`, made of dots, once in a card, with its unit. In a ring
  `theme.textTheme.headline`.
- Label, 16 above the number: `theme.textTheme.body`.
- A scale: `theme.textTheme.caption`, 8 from the drawing, which is grey by itself, with `FontFeature.tabularFigures()`.

## Foreign here

- An axis: the lowest line of the grid is enough. Columns of dots have no grid at all.
- A gradient, a shadow or an outline around a shape.
- A colour to tell two kinds apart, or a second thing in the accent colour.
- A dot that is cut off at the end of a bar.
- A smooth curve: lines go straight from value to value.

## One, whole

```dart
import 'package:nothing_ui/nothing_ui.dart';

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
    final theme = NothingTheme.of(context), type = theme.textTheme;
    final tick = type.caption.copyWith(
      fontFeatures: const [FontFeature.tabularFigures()],
    );
    return Semantics(
      label: semanticLabel,
      excludeSemantics: true,
      child: NothingCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(label, style: type.body),
            const SizedBox(height: 16),
            FittedBox(
              fit: BoxFit.scaleDown,
              alignment: AlignmentDirectional.centerStart,
              child: Text(figure, style: type.figure),
            ),
            const SizedBox(height: 16),
            Transform.flip(
              flipX: Directionality.of(context) == TextDirection.rtl,
              child: CustomPaint(
                size: const Size.fromHeight(40),
                painter: _DayPainter(this, theme),
              ),
            ),
            const SizedBox(height: 8),
            ScaleWords({
              for (var h = 6; h <= 22; h += 2) (h - 6) / 16: '$h',
            }, style: tick),
          ],
        ),
      ),
    );
  }
}

class _DayPainter extends CustomPainter {
  const _DayPainter(this.day, this.theme);

  final DayStrip day;
  final NothingThemeData theme;

  @override
  void paint(Canvas canvas, Size size) {
    final c = theme.colors;
    double x(double hour) => size.width * (hour - 6) / 16;
    // As many dots to an hour as are 4 to 8 wide.
    final across = 16 * (size.width / 160).round().clamp(1, 99);
    final half = size.width / across / 2;
    dots(canvas, Offset.zero & size, across, (at) {
      double share((double, double) s) {
        final from = math.max(x(s.$1), at.dx - half);
        return math.max(0, math.min(x(s.$2), at.dx + half) - from) / half / 2;
      }

      final mine = share(day.chosen);
      final others = day.taken.fold(0.0, (sum, s) => sum + share(s));
      final full = mine > others ? c.accent : c.ink;
      return Color.lerp(c.dotOff, full, math.max(mine, others));
    });
    final now = Offset(x(day.now), size.height + 4);
    drawn(canvas, [Offset(now.dx, -4), now], c.tick, 1);
    canvas.drawCircle(now, 2, Paint()..color = c.danger);
  }

  @override
  bool shouldRepaint(_DayPainter old) => old.day != day || old.theme != theme;
}
```
