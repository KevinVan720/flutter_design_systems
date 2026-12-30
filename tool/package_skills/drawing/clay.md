## What it stands on

The bare ground, no card. Clay stands up from it, and what can be filled is a hollow in it. A strip is a
`ClayWell(child: …)`, its pieces 4 in from the edge.

## Colours

- Main shape: `theme.colors.accent`. Where one of many is chosen, it alone takes it, the others are neutral clay:
  `theme.colors.risen`.
- A second kind: `claySeriesColor(theme.colors, 1)`, a third `claySeriesColor(theme.colors, 2)`. A thing's own pastel:
  `theme.colors.tint(…)`.
- Less to more: from `Color.lerp(theme.colors.clay, theme.colors.accent, .12)!` to `theme.colors.accent`.
- Empty part: a hollow, `theme.colors.well`, in a track under 20 high
  `Color.lerp(theme.colors.well, theme.colors.track, .45)!`.
- Now: a peg in `theme.colors.accent`, taller than the strip.
- Good: `theme.colors.success`. Late or low: `claySeriesColor(theme.colors, 4)`. Bad: `theme.colors.danger`.
- Grid and ground line: `const ClayGroove()`, behind the painting.
- Words: `theme.colors.text` for figures, `theme.colors.textSecondary` for the rest, `theme.colors.accentText` for now.

## Line, ends, corners, fill

A mark is a body, lit inside its upper edge, shaded inside its lower one. These draw it:

```dart
/// A box with clay's corners.
Path box(Rect rect, double radius) {
  final path = Path();
  clayAddShape(path, rect, radius);
  return path;
}

/// A piece of clay, [side] thick: any closed [shape]. In a groove it has no
/// shadow.
void raised(
  Canvas canvas,
  ClayThemeData theme,
  Path shape,
  Color color, {
  double? side,
  bool shadow = true,
}) {
  final c = theme.colors, depth = theme.shapeScheme.depth ?? 1;
  final thick = side ?? shape.getBounds().shortestSide;
  if (shadow) {
    clayPaintDrop(
      canvas,
      shape,
      colors: c,
      color: color,
      side: thick,
      depth: depth,
    );
  }
  clayPaintVolume(
    canvas,
    shape,
    colors: c,
    color: color,
    side: thick,
    depth: depth,
  );
}

/// A coil of clay through [points], left to right, and the pale slab under it
/// down to [foot].
void coil(
  Canvas canvas,
  ClayThemeData theme,
  List<Offset> points,
  Color color, {
  double width = 4,
  double? foot,
}) {
  final c = theme.colors, night = c.brightness == Brightness.dark;
  final line = Path()..addPolygon(points, false);
  if (foot != null) {
    final a = points.first, b = points.last;
    final r = math.min(12.0, (foot - math.max(a.dy, b.dy)) / 2);
    final slab = Path.from(line)
      ..lineTo(b.dx, foot - r)
      ..quadraticBezierTo(b.dx, foot, b.dx - r, foot)
      ..lineTo(a.dx + r, foot)
      ..quadraticBezierTo(a.dx, foot, a.dx, foot - r)
      ..close();
    final pale = night
        ? Color.lerp(c.risen, color, .16)!
        : Color.lerp(color, c.clay, .6)!;
    raised(canvas, theme, slab, pale, side: 48, shadow: false);
  }
  void lay(double down, double wide, Color ink, [MaskFilter? soft]) =>
      canvas.drawPath(
        line.shift(Offset(0, down * width)),
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeCap = StrokeCap.round
          ..strokeJoin = StrokeJoin.round
          ..strokeWidth = wide * width
          ..maskFilter = soft
          ..color = ink,
      );
  final shade = c.shadeOf(color), lit = Color.lerp(color, c.light, .55)!;
  final soft = MaskFilter.blur(BlurStyle.normal, .7 * width);
  lay(.7, 1.25, shade.withValues(alpha: .32), soft);
  lay(0, 1, color);
  lay(-.22, .34, lit.withValues(alpha: .6));
  lay(.24, .3, shade.withValues(alpha: night ? .5 : .32));
}
```

- A coil is 4 wide, a small one 2.5. Give a curve a point every few pixels.
- A point that counts is a `raised` ball of radius 7 with a dot of .55 of it in `theme.colors.risen`.
- A hollow is `clayPaintWell(…, …, colors: theme.colors, side: …, color: …)`: canvas, shape, thickness, colour.
- Bars take nine tenths of their step, 56 at most, their corners `clayCornerBetween(theme, 12)`. Cells stand 3 apart,
  their corners a quarter of their side. Turn a plan's corners with `quadraticBezierTo`.
- An arc is 10 wide, without a shadow, in a hollow 14 wide, its empty part. It runs 270 degrees, open below, or all
  round from the top. Its outline:
  `ClaySliceShape(start: …, sweep: …, outerCorner: 5, innerCorner: 5)`, in radians, then `.path(centre, outer, inner)`. Now is a
  ball on it, 28 across, in `theme.colors.knob`.
- The parts of a whole stand 4 apart round a hole of .58: `claySliceShapes(…, outer: …, inner: …)` gives one for each
  value. Their colours: `claySliceColor(theme.colors, i)`.
- Right to left, flip the canvas, rings too: the light turns with it.

## Words

- Large figure: `theme.textTheme.display`, in `RawStatValue(fit: true, child: …)`, which shrinks it to fit.
- Label, above the figure: `theme.textTheme.label`.
- In a ring: `theme.textTheme.headline`, its label below in `theme.textTheme.secondary`.
- A scale: `theme.textTheme.caption`, 8 below the drawing, its figures tabular.

## Foreign here

- A line: round a piece, along an axis, dashed.
- A flat block of colour, a gradient, a streak of gloss.
- A grey shadow, or one that falls sideways.
- A square end or a sharp corner.
- Words on a piece, or in capitals.

## One, whole

```dart
import 'dart:math' as math;

import 'package:clay_ui/clay_parts.dart';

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
    final theme = ClayTheme.of(context), type = theme.textTheme;
    final tick = type.caption.copyWith(
      fontFeatures: const [FontFeature.tabularFigures()],
    );
    return Semantics(
      label: semanticLabel,
      excludeSemantics: true,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        spacing: ClaySpacing.small,
        children: [
          Text(label, style: type.label),
          RawStatValue(fit: true, child: Text(figure, style: type.display)),
          ClayWell(
            child: Padding(
              padding: const EdgeInsets.all(ClaySpacing.tight),
              child: Transform.flip(
                flipX: Directionality.of(context) == TextDirection.rtl,
                child: CustomPaint(
                  size: const Size.fromHeight(40),
                  painter: _DayPainter(this, theme),
                ),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: ClaySpacing.tight),
            child: ScaleWords({
              for (var h = 6; h <= 22; h += 2) (h - 6) / 16: '$h',
            }, style: tick),
          ),
        ],
      ),
    );
  }
}

class _DayPainter extends CustomPainter {
  const _DayPainter(this.day, this.theme);

  final DayStrip day;
  final ClayThemeData theme;

  @override
  void paint(Canvas canvas, Size size) {
    final c = theme.colors, corners = theme.shapeScheme.corners;
    double x(double hour) => size.width * (hour - 6) / 16;
    Path span((double, double) s) => box(
      Rect.fromLTRB(x(s.$1), 0, x(s.$2), size.height),
      corners.medium - 4,
    );

    for (final hours in day.taken) {
      raised(canvas, theme, span(hours), c.risen);
    }
    raised(canvas, theme, span(day.chosen), c.accent);
    final now = Rect.fromLTRB(x(day.now) - 3, -10, x(day.now) + 3, 44);
    raised(canvas, theme, box(now, 3), c.accent);
  }

  @override
  bool shouldRepaint(_DayPainter old) => old.day != day || old.theme != theme;
}
```
