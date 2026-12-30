## What it stands on

A pane of glass, `FrostedCard`. The drawing brings its own, as `FrostedStat` does, and stands in no other card.

## Colours

A hue is light of two pastels, `a` and `b`.

- Main shape: `theme.hues.iris`, the look's own. More kinds: `theme.hue(0)`, `theme.hue(1)` and on, one for each. What
  is neither, as time that is taken: `theme.hues.slate`.
- The light runs along a piece that lies, `theme.hues.iris.band`, and across a dot, `theme.hues.iris.dot`. In a cell
  `b` is at the top and `a` at the foot. A curve runs through a spectrum, `theme.charts.line`.
- Empty part: an empty well, `theme.glass.track`.
- Chosen: the main hue in full light. Where all have a hue, the others drop to strength .35.
- How much: five strengths, .3 to 1.
- Now: `theme.colorScheme.paceTick` across a tube, `theme.charts.pace` and a dot in a chart.
- Good: `theme.hues.mint`. Late or low: `theme.hues.apricot`. Bad: `theme.hues.coral`. Each with a word.
- Grid: `theme.charts.grid`; the axis is one of its lines.
- Words: each style brings its colour. A word for now takes `theme.colorScheme.textPrimary`.

## Line, ends, corners, fill

A value is light in a tube of glass: a well in a hairline, light in it, a sheen on that. Import
`package:frosted_ui/frosted_parts.dart` in place of the main library: its pens and paths are the charts' own.

```dart
/// Glass of any closed [shape]: an empty well or, given one, a [light] in it,
/// dimmed to [strength].
void glass(
  Canvas canvas,
  FrostedThemeData theme,
  Path shape, [
  Gradient? light,
  double strength = 1,
]) {
  final box = shape.getBounds(), sheen = theme.sheens.tubeSheen;
  if (light == null) {
    canvas
      ..drawPath(shape, frostedRulePaint(theme.sheens.tubeRing, 2))
      ..drawPath(shape, Paint()..color = theme.glass.track);
    return;
  }
  final shine = LinearGradient(
    begin: Alignment.topCenter,
    end: const Alignment(0, .2),
    colors: [sheen, sheen.withValues(alpha: 0)],
  );
  final pen = Paint()..color = sheen.withValues(alpha: strength);
  for (final part in [light, shine]) {
    canvas.drawPath(shape, pen..shader = part.createShader(box));
  }
}

/// A tube bent to an arc of [circle]: empty, or lit in a [hue].
void bent(
  Canvas canvas,
  FrostedThemeData theme,
  Rect circle,
  double from,
  double sweep, [
  FrostedHue? hue,
]) {
  void arc(double out, Paint pen) =>
      canvas.drawArc(circle.inflate(out), from, sweep, false, pen);
  if (hue == null) {
    arc(0, frostedRulePaint(theme.sheens.tubeRing, 14));
    arc(0, frostedRulePaint(theme.glass.track, 12));
    return;
  }
  final light = LinearGradient(
    begin: Alignment.bottomLeft,
    end: Alignment.topRight,
    colors: [hue.b, hue.a],
  );
  arc(0, frostedRulePaint(hue.a, 12)..shader = light.createShader(circle));
  arc(3, frostedRulePaint(theme.sheens.tubeSheen, 4));
}

/// A line through [points] and its light down to [foot]. Its dot is at the
/// point [now], on dashes, else at its end.
void curve(
  Canvas canvas,
  FrostedThemeData theme,
  List<Offset> points,
  double foot, [
  int? now,
]) {
  final line = frostedMonotonePath(points), charts = theme.charts;
  final box = line.getBounds(), at = points[now ?? points.length - 1];
  final under = Path.from(line)
    ..lineTo(box.right, foot)
    ..lineTo(box.left, foot);
  if (now != null) {
    final rule = frostedPolyline([Offset(at.dx, 0), Offset(at.dx, foot)]);
    final pen = frostedRulePaint(charts.pace, 1.5);
    canvas.drawPath(frostedDashes(rule, const [3, 4]), pen);
  }
  canvas
    ..drawPath(under, frostedAreaPaint(box.top, foot, charts))
    ..drawPath(
      line,
      frostedLinePaint(frostedSpectrum(box.topLeft, box.topRight, charts.line)),
    );
  frostedPaintEndDot(canvas, at, charts);
}

/// Now, across a tube from [top] down: a line in a ring.
void tick(Canvas canvas, FrostedThemeData theme, Offset top, double high) {
  final line = frostedPolyline([top, top.translate(0, high)]);
  canvas
    ..drawPath(line, frostedRulePaint(theme.colorScheme.paceTickRing, 4.5))
    ..drawPath(line, frostedRulePaint(theme.colorScheme.paceTick, 1.5));
}
```

- A tube is a capsule: 16 high below a figure, 40 by itself, 8 or 12 for one share. Pieces in it end square, 1 apart.
- Bars stand in such tubes, as high as the plot, .62 of their step and at most 28 wide. There a hue is one ink,
  `theme.hues.iris.foreground`, in the dark `theme.hues.iris.a`, with the sheen down its middle.
- A cell has corners of `FrostedCorners.r6` and stands 4 from the next.
- An arc is 12 thick with round ends: 270° from the lower left, empty first, then lit from its start. On a dial a white
  knob, 22 across, marks the value. A ring of shares is flat: .28 of its radius thick, each share its hue's `a`, cut 2
  apart.
- Grid: `frostedPaintGrid(canvas, [y], right, theme.charts.grid)`, lines 1 wide, whole, across only.

## Words

- Large figure: `theme.textTheme.displaySmall`, 8 below its label in `theme.textTheme.labelMedium`.
- In an arc: `theme.textTheme.stat`, its label below it.
- A scale: `theme.textTheme.bodySmall`, 8 below the drawing; values stand at its end.

## Foreign here

- A bar, a band or an arc without its well.
- Square ends on a tube, a curve that breaks at its points.
- An outline round a light, a shadow below it, a pattern in it.
- An axis stronger than the grid.
- A needle on an arc.

## One, whole

```dart
import 'package:frosted_ui/frosted_parts.dart';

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
    final theme = context.frostedTheme, type = theme.textTheme;
    return Semantics(
      label: semanticLabel,
      excludeSemantics: true,
      child: FrostedCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: FrostedSpacing.s8,
          children: [
            Text(label, style: type.labelMedium),
            RawStatValue(
              fit: true,
              child: Text(figure, style: type.displaySmall.tabular),
            ),
            Transform.flip(
              flipX: Directionality.of(context) == TextDirection.rtl,
              child: CustomPaint(
                size: const Size.fromHeight(26),
                painter: _DayPainter(this, theme),
              ),
            ),
            ScaleWords({
              for (var h = 6; h <= 22; h += 2) (h - 6) / 16: '$h',
            }, style: type.bodySmall.tabular),
          ],
        ),
      ),
    );
  }
}

class _DayPainter extends CustomPainter {
  const _DayPainter(this.day, this.theme);

  final DayStrip day;
  final FrostedThemeData theme;

  @override
  void paint(Canvas canvas, Size size) {
    double x(double hour) => size.width * (hour - 6) / 16;
    void lit((double, double) s, FrostedHue hue) {
      final span = Rect.fromLTRB(x(s.$1) + .5, 5, x(s.$2) - .5, 21);
      glass(canvas, theme, Path()..addRect(span), hue.band);
    }

    const end = Radius.circular(8);
    final tube = Path()..addRRect(RRect.fromLTRBR(0, 5, size.width, 21, end));
    glass(canvas, theme, tube);
    canvas
      ..save()
      ..clipPath(tube);
    for (final hours in day.taken) {
      lit(hours, theme.hues.slate);
    }
    lit(day.chosen, theme.hues.iris);
    canvas.restore();
    tick(canvas, theme, Offset(x(day.now), 0), 26);
  }

  @override
  bool shouldRepaint(_DayPainter old) => old.day != day || old.theme != theme;
}
```
