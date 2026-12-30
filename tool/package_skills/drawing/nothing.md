## What it stands on

`NothingCard(child: …)`: one step off the page, 16 of room inside, no edge, no shadow. The bare page is right too. A
track is no box: its empty places are dots.

## Colours

- Main shape: `theme.colors.ink`.
- A second and a third kind: greys on the way to `theme.colors.inkFaint`, never a hue. The i-th of three is
  `Color.lerp(theme.colors.ink, theme.colors.inkFaint, i / 2)!`.
- Empty part: `theme.colors.dotOff`. In a flat bar
  `theme.colors.ink.withValues(alpha: theme.colors.isDark ? .12 : .18)`.
- Chosen: `theme.colors.accent`, once in a drawing. A chosen bar keeps its ink, and the others go down to
  `.withValues(alpha: .36)`.
- Now: `theme.colors.accent` too. Where the chosen one has it, a dot 4 wide in `theme.colors.danger` below its place, as
  below today in the calendar. A guide in `theme.colors.tick` leads there.
- Good: `theme.colors.ink`. Late or low: `theme.colors.warning`. Bad, or past a limit: `theme.colors.danger`.
- Grid: `theme.colors.line`. Marks of a scale: `theme.colors.tick`, the main ones `theme.colors.ink`.
- Words: `theme.colors.ink` for figures, `theme.colors.inkMuted` for the rest.

## Line, ends, corners, fill

An amount is dots, a course is a line with fine dots below it, a ring is strokes:

```dart
/// Dots in [area], [across] in a row, each in the colour that [of] gives for
/// its middle. Null leaves it out: so they fill a ring, a plan, any path.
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

/// Fine dots in any closed [shape], such as what lies under a curve.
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

/// A line from point to point. Wide: curve 2, grid, guide and mark 1.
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
- A dot is whole, and as strong as its share: half full is `Color.lerp(theme.colors.dotOff, theme.colors.ink, .5)!`.
- A ring or an arc is no band but strokes, `drawn` from the rim inwards: 60 to a turn, .06 of its width long, 3 wide.
  They are `theme.colors.ink` as far as the value, then `theme.colors.dotOff`. An arc is open below for a quarter turn.
  Now is a disc in `theme.colors.accent` inside them, its radius .05 of the width, .7 of the way from the middle to the
  rim.
- A point on a curve is a disc of radius 6 on one of 8 in `theme.colors.card`, its guide as high as the plot.
- Shares of a whole are flat blocks, 40 high, 2 apart, with corners of 2, at both ends `theme.corners.group`.

## Words

- Large figure: `theme.textTheme.figure`, set in dots, once in a card, its unit too. In a ring
  `theme.textTheme.headline`.
- Label, 16 above the figure: `theme.textTheme.body`.
- A scale: `theme.textTheme.caption`, 8 off the drawing, muted by itself, with `FontFeature.tabularFigures()`.

## Foreign here

- An axis: the base is a line of the grid. Columns of dots have no grid at all.
- A gradient, a shadow, an outline round a shape.
- A colour to tell two kinds apart, or a second thing in the accent.
- A dot cut off at the end of a bar.
- A curve made smooth: lines go straight from value to value.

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
