## What it stands on

A curve, bars or a plan stand with their scale on a recessed panel, `GlossSpacing.regular - GlossMetrics.borderPadding` in from
its edge: the example's `GlossSurface`, less deep with `.copyWith(lift: -.55)`. A strip is such a panel itself, with its pieces
4 px in. A ring stands on the page.

## Colours

- Main shape: the accent colour, `glossGelOf(theme.colors.jade)`. Where one of many is chosen, the others are pale:
  `glossGelOf(Color.lerp(theme.colors.jade, theme.colors.well, .65)!)`.
- A second kind: `glossGelOf(glossGelAt(theme.colors, null, 1))`, a third with `2`.
- Less to more: from `Color.lerp(theme.colors.well, theme.colors.jade, .14)!` to `theme.colors.jade`.
- Empty part: `GlossSurfaceDecoration.well(theme.colors)`.
- Now: a bar, `GlossSurfaceDecoration.gel(theme.colors, radius: 3)`, 6 wide and taller than the strip.
- Good: `glossGelOf(glossToneColor(theme.colors, GlossBannerTone.success))`. Late or low:
  `glossGelOf(glossToneColor(theme.colors, GlossBannerTone.warning))`. Bad: `GlossSurfaceDecoration.ruby(theme.colors)`.
- Grid and base line: `theme.colors.hairline` and, 1 below it, `theme.colors.lip` at 60 % of its strength.
- Text: `theme.colors.text` for numbers, `theme.colors.textSecondary` for the rest, never the accent colour.

## Line, ends, corners, fill

A box is `paintGlossSurface(…, …, …)`: canvas, box, face. These draw the rest:

```dart
Paint pen(double width, Color ink, [double soft = 0]) => Paint()
  ..style = PaintingStyle.stroke
  ..strokeCap = StrokeCap.round
  ..strokeJoin = StrokeJoin.round
  ..strokeWidth = width
  ..color = ink
  ..maskFilter = soft == 0 ? null : MaskFilter.blur(BlurStyle.normal, soft);

/// The surface [face] in any closed [shape].
void glaze(
  Canvas canvas,
  GlossThemeData theme,
  Path shape,
  GlossSurfaceDecoration face,
) {
  final c = theme.colors, sunk = face.lift < 0;
  canvas
    ..save()
    ..clipPath(shape);
  paintGlossSurface(
    canvas,
    shape.getBounds(),
    face.copyWith(radius: 0, lift: 0),
    brightness: c.brightness,
    glaze: theme.glaze,
  );
  if (sunk) {
    canvas.drawPath(shape.shift(const Offset(0, 1.5)), pen(3, face.shade, 1.5));
  }
  canvas
    ..restore()
    ..drawPath(shape, pen(1, sunk ? c.hairline : face.edge));
}

/// A line in [gel] along [line], left to right, and the area under it to [foot].
void thread(
  Canvas canvas,
  GlossThemeData theme,
  Path line,
  Color gel, {
  double? foot,
}) {
  final box = line.getBounds();
  Color thin(double alpha) => gel.withValues(alpha: alpha);
  if (foot != null) {
    final light = GlossSurfaceDecoration(
      top: thin(.42),
      middle: thin(.21),
      bottom: thin(.04),
      foreground: gel,
    );
    final area = Path.from(line)
      ..lineTo(box.right, foot)
      ..lineTo(box.left, foot)
      ..close();
    glaze(canvas, theme, area, light);
  }
  canvas
    ..drawPath(line.shift(const Offset(0, 2)), pen(5, thin(.18), 3))
    ..drawPath(line, pen(3, gel))
    ..drawPath(
      line.shift(const Offset(0, -.8)),
      pen(.9, theme.colors.lip.withValues(alpha: .55)),
    );
}

/// An arc of [ring]: its track, or the [gel] in it.
void arc(
  Canvas canvas,
  GlossThemeData theme,
  Rect ring,
  double from,
  double sweep, [
  GlossSurfaceDecoration? gel,
]) {
  final c = theme.colors;
  void lay(Rect on, Paint ink) => canvas.drawArc(on, from, sweep, false, ink);
  if (gel == null) {
    lay(ring, pen(15, c.hairline));
    lay(ring, pen(13, Color.alphaBlend(c.wellShade, c.well)));
    return lay(ring.shift(const Offset(0, 1.5)), pen(11, c.well, 1.5));
  }
  final outer = ring.inflate(5), half = 10 / outer.width;
  final tones = RadialGradient(
    colors: [Color.alphaBlend(gel.glow, gel.bottom), gel.middle, gel.top],
    stops: [1 - 2 * half, 1 - half, 1],
  );
  lay(
    ring.shift(const Offset(0, 1)),
    pen(10, c.shadow.withValues(alpha: .3), 1.5),
  );
  lay(ring, pen(11, gel.edge));
  lay(ring, pen(9, gel.middle)..shader = tones.createShader(outer));
  lay(ring.inflate(2), pen(2.2, c.lip.withValues(alpha: .5 * gel.lens)));
}
```

- A line is 3 wide. Between measured points it curves softly: `cubicTo` with both handles halfway across, each level with its
  point.
- A point is a dot with a radius of 4.5, or 7.5 when chosen or now.
- A bar has round ends, .62 of its step wide and at most 28, in a track of `theme.colors.well` as high as the plot, with an edge
  of `theme.colors.wellShade`.
- Cells are 3 apart, their corners `glossCorner(theme, RawCorner.small)`, at most a quarter of their side. Round the corners of
  a plan with `quadraticBezierTo`.
- An arc is 10 wide in a track 14 wide, both with round ends, 270 degrees, open at the bottom. Now is a round handle on it, 28
  across: `GlossSurfaceDecoration.pearl(theme.colors)`.
- In right-to-left, flip the canvas, rings too.

## Words

- Large number: `theme.textTheme.display` in `RawStatValue(fit: true, child: …)`, in an arc `theme.textTheme.headline`.
- Label: `theme.textTheme.secondary`, above the number, in an arc below it.
- Scale: `theme.textTheme.caption` in `theme.colors.textSecondary`, 4 to 8 below the drawing, with tabular numbers.

## Foreign here

- A flat colour.
- A bar, an arc or a piece without a track or a panel behind it.
- Light from the side, or a shadow that falls far.
- Another accent colour for decoration.
- A sharp corner or a dashed line.

## One, whole

```dart
import 'dart:math' as math;

import 'package:gloss_ui/gloss_parts.dart';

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
    final theme = GlossTheme.of(context), type = theme.textTheme;
    final tick = type.caption.copyWith(
      color: theme.colors.textSecondary,
      fontFeatures: const [FontFeature.tabularFigures()],
    );
    return Semantics(
      label: semanticLabel,
      excludeSemantics: true,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        spacing: GlossSpacing.small,
        children: [
          Text(label, style: type.secondary),
          RawStatValue(fit: true, child: Text(figure, style: type.display)),
          GlossSurface(
            decoration: GlossSurfaceDecoration.well(
              theme.colors,
              radius: glossCorner(theme, RawCorner.medium),
            ),
            child: Padding(
              padding: const EdgeInsets.all(GlossSpacing.tight),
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
            padding: const EdgeInsets.symmetric(horizontal: GlossSpacing.tight),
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
  final GlossThemeData theme;

  @override
  void paint(Canvas canvas, Size size) {
    final c = theme.colors, corner = glossCorner(theme, RawCorner.small);
    double x(double hour) => size.width * (hour - 6) / 16;
    void lay(double from, double to, double out, GlossSurfaceDecoration face) =>
        paintGlossSurface(
          canvas,
          Rect.fromLTRB(from, -out, to, size.height + out),
          face,
          brightness: c.brightness,
          glaze: theme.glaze,
        );

    final clouded = Color.lerp(c.jade, c.well, .65)!;
    for (final (from, to) in day.taken) {
      lay(x(from), x(to), 0, glossGelOf(clouded, radius: corner));
    }
    final (from, to) = day.chosen;
    lay(x(from), x(to), 0, glossGelOf(c.jade, radius: corner));
    final now = GlossSurfaceDecoration.gel(c, radius: 3);
    lay(x(day.now) - 3, x(day.now) + 3, 10, now);
  }

  @override
  bool shouldRepaint(_DayPainter old) => old.day != day || old.theme != theme;
}
```
