## What it stands on

The bare page, or the `ExpressiveCard` that the content lies in, with 16 of padding. No plate, no frame.

## Colours

- Main shape: `theme.colors.primary`, as a curve `theme.chartColors.series ?? theme.colors.primary`, the area under it
  `theme.colors.primaryContainer`. Bars and stretches rest in a lighter tone, `atRest` below, so that one can be chosen.
- A second kind: `theme.colors.tertiary`, a third `theme.colors.secondary`, more in
  `expressivePartColors(theme.colors)`.
- Empty part: `theme.colors.secondaryContainer` in a track, `theme.colors.surfaceContainerHighest` in an arc or a cell.
- Chosen, or today: the full `theme.colors.primary`. Now: a handle in it, with bare page on both sides.
- Good: `theme.colors.primary`. Late or low: `theme.colors.tertiary`. Bad: `theme.colors.error`.
- Base line: `theme.colors.outlineVariant`. Grid: `theme.colors.surfaceContainerHighest`. No axis up the side.
- Words: `theme.colors.onSurface` for figures and the chosen one, `theme.colors.onSurfaceVariant` for the rest.

## Line, ends, corners, fill

These draw all of it:

```dart
/// A mark at rest: [color] over the page, at the least strength from 60 % that
/// still stands 3 to 1 off it.
Color atRest(ExpressiveThemeData theme, Color color) {
  final page = theme.colors.surface;
  double light(Color c) => c.computeLuminance() + .05;
  for (var part = .6; part < 1; part += .05) {
    final tone = Color.lerp(page, color, part)!;
    final apart = light(tone) / light(page);
    if (math.max(apart, 1 / apart) >= 3) return tone;
  }
  return color;
}

/// A flat area: a [box], or any closed [shape]. A [gap] clears the drawing
/// round it: then paint between canvas.saveLayer and canvas.restore.
void filled(
  Canvas canvas,
  Color color, {
  Rect? box,
  Path? shape,
  double corner = 16,
  double gap = 0,
}) {
  final round = math.min(corner, (box?.shortestSide ?? 0) / 2);
  final path =
      shape ??
      (Path()..addRRect(RRect.fromRectAndRadius(box!, Radius.circular(round))));
  if (gap > 0) {
    final clear = Paint()..blendMode = BlendMode.clear;
    canvas.drawPath(path, clear);
    clear.style = PaintingStyle.stroke;
    canvas.drawPath(path, clear..strokeWidth = 2 * gap);
  }
  canvas.drawPath(path, Paint()..color = color);
}

/// A line with round ends: a curve 4 wide, the base line and the grid 1. The
/// second kind of a curve is [dashed].
void stroked(
  Canvas canvas,
  Color color,
  List<Offset> points, {
  double width = 4,
  bool dashed = false,
}) {
  final path = Path()..addPolygon(points, false);
  final pen = Paint()
    ..style = PaintingStyle.stroke
    ..strokeCap = StrokeCap.round
    ..strokeJoin = StrokeJoin.round
    ..strokeWidth = width
    ..color = color;
  if (!dashed) return canvas.drawPath(path, pen);
  for (final run in path.computeMetrics()) {
    for (var at = 0.0; at < run.length; at += 14) {
      canvas.drawPath(run.extractPath(at, at + 4), pen);
    }
  }
}
```

- Bars are 48 wide at most and 8 apart, 2 if there are more than 12. Nought is a pill 4 high and half as wide, in
  `theme.colors.outline`.
- Cells are 4 apart, their corner a quarter of the side, 8 at most, their tone one of four steps to the full colour.
  The chosen one is outlined, 2 wide, in `theme.colors.onSurface`.
- A track is 16, 24 or 40 high, its ends rounded by 8, 8 or 12, its parts by 2 and 4 apart. Its handle is 4 wide and
  44, 44 or 52 high, with a gap of 6.
- A point on a curve is a disc of radius 6 with a gap of 2, the second kind's a diamond. None where they come closer
  than 20.
- An arc or a ring is a stroke 12 wide with round ends (`StrokeCap.round`), its empty part as wide, 4 of bare page
  between the ends. A ring of parts is a quarter of its radius wide. Now on it is the handle, out 8 at both sides.
- A plan has round corners, 16 in radius:
  `expressiveCubicsPath(ExpressiveRoundedPolygon.fromVertices(…, rounding: …).cubics)`.
- A goal is a row of dots, 1.5 in radius and 6 apart, in `theme.colors.outline`.

## Words

- Large figure: `theme.type.headlineMedium`, its unit too. In an arc `theme.type.headlineSmallEmphasized`.
- Label, above the figure: `theme.type.labelLarge`. In an arc, below the figure: `theme.type.bodyMedium`.
- A scale: `theme.type.labelSmall`, 8 below. The chosen one's word is `theme.type.labelSmallEmphasized`.
- Figures have `FontFeature.tabularFigures()`.

## Foreign here

- A square bar, a curve thinner than 4 or with square ends.
- An outline round a bar or a part: bare page parts them, and a stronger tone marks the chosen one.
- A gradient, a shadow, a glow. The area under a curve is one flat tone.
- A needle thinner than the handle.
- Words on a bar.

## One, whole

```dart
import 'package:material_expressive_ui/material_expressive_parts.dart';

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
    final theme = context.expressiveTheme, c = theme.colors, type = theme.type;
    const tabular = [FontFeature.tabularFigures()];
    return Semantics(
      label: semanticLabel,
      excludeSemantics: true,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            label,
            style: type.labelLarge.copyWith(color: c.onSurfaceVariant),
          ),
          const SizedBox(height: ExpressiveSpacing.s4),
          Text(
            figure,
            style: type.headlineMedium.copyWith(
              color: c.onSurface,
              fontFeatures: tabular,
            ),
          ),
          const SizedBox(height: ExpressiveSpacing.s8),
          Transform.flip(
            flipX: Directionality.of(context) == TextDirection.rtl,
            child: CustomPaint(
              size: const Size.fromHeight(52),
              painter: _DayPainter(this, theme),
            ),
          ),
          const SizedBox(height: ExpressiveSpacing.s8),
          ScaleWords(
            {for (var h = 6; h <= 22; h += 2) (h - 6) / 16: '$h'},
            style: type.labelSmall.copyWith(
              color: c.onSurfaceVariant,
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
  final ExpressiveThemeData theme;

  @override
  void paint(Canvas canvas, Size size) {
    final c = theme.colors, rest = atRest(theme, c.primary);
    double x(double hour) => size.width * (hour - 6) / 16;
    Rect span((double, double) s) => Rect.fromLTRB(x(s.$1), 6, x(s.$2), 46);
    canvas.saveLayer(Offset.zero & size, Paint());
    filled(canvas, c.secondaryContainer, box: span((6, 22)), corner: 12);
    for (final hours in day.taken) {
      filled(canvas, rest, box: span(hours), corner: 2, gap: 4);
    }
    filled(canvas, c.primary, box: span(day.chosen), corner: 2, gap: 4);
    final now = Rect.fromLTRB(x(day.now) - 2, 0, x(day.now) + 2, 52);
    filled(canvas, c.primary, box: now, gap: 6);
    canvas.restore();
  }

  @override
  bool shouldRepaint(_DayPainter old) => old.day != day || old.theme != theme;
}
```
