## What it stands on

An `AuroraCard`, which is a grey panel, or the page itself; never a card in a card.

## Colours

Greys without a tint. Colour is only light, on what is chosen or at the end of a value.

- Main shape: a column `theme.colors.bar`, a line `theme.colors.ink`, a ring `theme.colors.value`.
- More kinds: greys from `Color.lerp(theme.colors.bar, theme.colors.ink, .6)`, the first, to .1. How much: 0 to .72.
- What is empty: `theme.colors.tray` behind pieces; `theme.colors.track` behind one value and in a ring.
- Chosen: a `piece` in `theme.colors.lit` with an edge of .16, and `lit` above it. Without light it is
  `theme.colors.ink`.
- Now: `theme.colors.ink`, a line 2 wide across a band or ring, a knob on a curve.
- Good: `theme.colors.success`. Late or low: `theme.colors.warning`. Bad: `theme.colors.danger`. Flat, never lit.
- Grid and axis: `theme.colors.rule`, 1 wide, across only.
- Text: `theme.colors.ink` for a number, `theme.colors.inkMuted` for the rest.

## Line, ends, corners, fill

```dart
/// A piece of any closed [shape]: a column's grey and hairline, or its own.
void piece(
  Canvas canvas,
  AuroraThemeData theme,
  Path shape, [
  Color? grey,
  double edge = .09,
]) => canvas
  ..save()
  ..clipPath(shape)
  ..drawPath(shape, Paint()..color = grey ?? theme.colors.bar)
  ..drawPath(shape, pen(theme.colors.ink.withValues(alpha: edge), 2))
  ..restore();

Paint pen(Color color, double width) => Paint()
  ..style = PaintingStyle.stroke
  ..strokeCap = StrokeCap.round
  ..strokeJoin = StrokeJoin.round
  ..strokeWidth = width
  ..color = color;

/// A line through [points] and its grey down to [foot]. The point [now] has a
/// knob, and light that hangs from the line.
void curve(
  Canvas canvas,
  AuroraThemeData theme,
  List<Offset> points,
  double foot, [
  int? now,
]) {
  final c = theme.colors, line = Path()..addPolygon(points, false);
  final under = Path.from(line)
    ..lineTo(points.last.dx, foot)
    ..lineTo(points.first.dx, foot);
  final fade = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [c.ink.withValues(alpha: .16), c.ink.withValues(alpha: .03)],
  ).createShader(under.getBounds());
  canvas.drawPath(under, Paint()..shader = fade);
  if (now == null) {
    canvas.drawPath(line, pen(c.ink, 1.75));
    return;
  }
  final at = points[now], step = math.min(78, foot - at.dy) / 24;
  final near = Rect.fromLTRB(at.dx - 66, 0, at.dx + 66, foot);
  final power = (c.isDark ? .8 : .62) * (theme.effects.light ?? 1);
  final hues = [...theme.lights.colors.reversed]..removeAt(3);
  final glow = LinearGradient(
    colors: [
      for (final (i, hue) in hues.indexed)
        hue.withValues(alpha: power * math.pow(math.sin(math.pi * i / 6), 2)),
    ],
  ).createShader(near);
  canvas
    ..saveLayer(near, Paint())
    ..clipPath(under)
    ..drawRect(near, Paint()..shader = glow);
  for (var i = 1; i < 25; i++) {
    canvas.drawPath(
      under.shift(Offset(0, i * step)),
      Paint()
        ..blendMode = BlendMode.dstOut
        ..color = c.ink.withValues(alpha: math.max(.12, i / 12 - 1)),
    );
  }
  canvas
    ..restore()
    ..drawPath(line, pen(c.ink, 1.75))
    ..drawCircle(at, 6.5, Paint()..color = c.panel)
    ..drawCircle(at, 4.5, Paint()..color = c.ink);
}

/// The light of what is chosen, for a [Stack] above the painting: it rises
/// from the lower end of any closed [shape].
Widget lit(AuroraThemeData theme, Path shape) {
  final box = shape.getBounds(), high = (box.height * .8).clamp(26.0, 72.0);
  return Positioned.fromRect(
    rect: box,
    child: ClipPath(
      clipper: _Cut(shape.shift(-box.topLeft)),
      child: AuroraSurface(
        face: AuroraFace(
          fill: theme.colors.lit,
          bare: true,
          hairline: 0,
          radius: 0,
          reach: 0,
          flare: AuroraFlare(width: 1, height: high),
        ),
      ),
    ),
  );
}

class _Cut extends CustomClipper<Path> {
  const _Cut(this.shape);

  final Path shape;

  @override
  Path getClip(Size size) => shape;

  @override
  bool shouldReclip(_Cut old) => old.shape != shape;
}
```

- A line: 1.75 wide, straight from point to point.
- A column: .86 of its step, at most 32 wide; corners .32 of its width, at most 8, at its lower end too; lit from its top,
  `fromTop: true` on the `AuroraFlare` in `lit`.
- A tray of pieces: 20 high, corners 9; the pieces 3 inside it, 2 apart, corners 6. Cells: 3 apart, corners 5.
- A ring for one value is `AuroraGauge`: 7 thick, round ends, lit at its end. A day's ring is as thick.
  Of several shares: .115 of its size thick, the shares 2.5 apart, corners 4.5.

## Words

- Large number: `theme.textTheme.headline`, 3 below its label in `theme.textTheme.secondary`; in a ring the label is
  below.
- A scale: `theme.textTheme.caption`, 8 below the drawing; values at its start.

## Foreign here

- A hue as a fill, or a tinted grey.
- Two lit pieces in one drawing.
- A line bent smooth between its points.
- Gradients, glows or shadows beyond these functions.

## One, whole

```dart
import 'package:northern_lights_ui/northern_lights_ui.dart';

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
    final theme = AuroraTheme.of(context), type = theme.textTheme;
    return Semantics(
      label: semanticLabel,
      excludeSemantics: true,
      child: AuroraCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(label, style: type.secondary),
            const SizedBox(height: 3),
            FittedBox(
              fit: BoxFit.scaleDown,
              alignment: AlignmentDirectional.centerStart,
              child: Text(figure, style: type.headline),
            ),
            const SizedBox(height: 12),
            Transform.flip(
              flipX: Directionality.of(context) == TextDirection.rtl,
              child: SizedBox(
                height: 28,
                child: LayoutBuilder(
                  builder: (context, box) => Stack(
                    children: [
                      CustomPaint(
                        size: box.biggest,
                        painter: _DayPainter(this, theme),
                      ),
                      lit(theme, _span(chosen, box.maxWidth)),
                    ],
                  ),
                ),
              ),
            ),
            const SizedBox(height: 8),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 3),
              child: ScaleWords({
                for (var h = 6; h <= 22; h += 2) (h - 6) / 16: '$h',
              }, style: type.caption),
            ),
          ],
        ),
      ),
    );
  }
}

double _x(double hour, double width) => 3 + (width - 6) * (hour - 6) / 16;

Path _span((double, double) hours, double width) {
  final from = _x(hours.$1, width) + 1, to = _x(hours.$2, width) - 1;
  return Path()
    ..addRRect(RRect.fromLTRBR(from, 7, to, 21, const Radius.circular(6)));
}

class _DayPainter extends CustomPainter {
  const _DayPainter(this.day, this.theme);

  final DayStrip day;
  final AuroraThemeData theme;

  @override
  void paint(Canvas canvas, Size size) {
    final c = theme.colors, x = _x(day.now, size.width);
    final tray = RRect.fromLTRBR(
      0,
      4,
      size.width,
      24,
      const Radius.circular(9),
    );
    piece(canvas, theme, Path()..addRRect(tray), c.tray, .07);
    final grey = Color.lerp(c.bar, c.ink, .35);
    for (final hours in day.taken) {
      piece(canvas, theme, _span(hours, size.width), grey, 0);
    }
    final face = theme.effects.light == 0 ? c.ink : c.lit;
    piece(canvas, theme, _span(day.chosen, size.width), face, .16);
    canvas.drawLine(Offset(x, 1), Offset(x, 27), pen(c.ink, 2));
  }

  @override
  bool shouldRepaint(_DayPainter old) => old.day != day || old.theme != theme;
}
```
