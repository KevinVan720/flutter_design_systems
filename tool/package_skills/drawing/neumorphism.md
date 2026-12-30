## What it stands on

A bed pressed into the wall: `NeumorphicWell(child: …)`, 14 round the drawing. It brings corners, light and shade. A
strip or a track is a small one: `NeumorphicWell(small: true, padding: const EdgeInsets.all(4), child: …)`. A dial or a
ring stands straight on the wall, or on a card. Words up the side are in the bed, words along the foot below it.

## Colours

- Main shape: `theme.colors.accentMark`. Where one of many is now, or chosen, it alone takes it, and the others are
  `Color.lerp(theme.colors.barStart, theme.colors.barEnd, .5)!`.
- A second kind: `Color.lerp(theme.colors.accentMark, theme.colors.text, .5)!`, its line dashed 7 and 4. A third:
  `theme.colors.textSecondary`, dashed 2 and 4.
- Empty part: a hollow, in the wall's own colour. Nought is the hollow alone.
- Chosen: it stands twice as high. Now: `theme.colors.accentMark`, a line with a bead, or a knob on the curve.
- Good: `theme.colors.accentMark`, for there is no green. Late or low: `theme.colors.text`. Bad: `theme.colors.danger`.
- Grid: `theme.colors.crease`. Ticks: `theme.colors.quiet`, the long ones `theme.colors.text`.
- Words: `theme.colors.text` for figures, `theme.colors.textTertiary` for the rest, `theme.colors.accentText` for now.

## Line, ends, corners, fill

Ink is flat; only its edge takes light and shade, as strong as the theme has them. These three draw all of it:

```dart
/// A hollow, of any closed [shape].
void pressed(
  Canvas canvas,
  NeumorphicThemeData theme,
  Path shape, {
  double deep = 1.5,
}) => neumorphicPaintPressed(
  canvas,
  shape,
  theme.colors,
  light: (Offset(-deep, -deep), 2.2 * deep),
  lightColor: theme.colors.innerHighlight,
  dark: (Offset(deep, deep), 2.2 * deep),
  elevation: NeumorphicReliefDepth(strength: theme.chartRelief),
);

/// A mark that stands up, of any closed [shape].
void raised(
  Canvas canvas,
  NeumorphicThemeData theme,
  Path shape,
  Color ink, {
  bool chosen = false,
}) {
  final by = chosen ? 2.5 : 1.25;
  neumorphicPaintRaised(
    canvas,
    shape,
    theme.colors,
    light: (Offset(-by, -by), 2.8 * by),
    lightColor: theme.colors.highlight,
    dark: (Offset(by, by), 2.8 * by),
    elevation: NeumorphicReliefDepth(strength: theme.chartRelief),
  );
  canvas.drawPath(shape, neumorphicFillPaint(ink));
}

/// A line through [points], and the area under it down to [foot].
void curve(
  Canvas canvas,
  List<Offset> points,
  Color ink, {
  double width = 2,
  double? foot,
}) {
  final along = [...points]..sort((a, b) => a.dx.compareTo(b.dx));
  final line = neumorphicMonotonePath(along);
  if (foot != null) {
    final under = Path.from(line)
      ..lineTo(along.last.dx, foot)
      ..lineTo(along.first.dx, foot)
      ..close();
    canvas.drawPath(under, neumorphicFillPaint(ink.withValues(alpha: .14)));
  }
  canvas.drawPath(line, neumorphicStrokePaint(ink, width));
}
```

- Ends and joins are round. Grid 1, tick 1.6, long tick 2.6, curve 2.
- A point is a `raised` knob of radius 3.5, the chosen one 5.
- Bars are round at both ends, .62 of their step wide and 24 at most. Each stands in a `pressed` hollow as tall as the
  plot, 4 wider all round.
- An arc for one value lies in a dial, one round `pressed` hollow 5 deep. It is a fifteenth of the dial wide, .41 from
  the centre, round at both ends: `neumorphicDialArc(canvas, at, radius, -135, 135, pen)`. Now is a tick across it, 2.6 wide
  and 15 long, in `theme.colors.text`. The figure stands on `neumorphicPaintDome(…)`, .62 of the dial wide.
- A ring of parts is .15 of its size wide, the parts `raised`, cut straight and 3 apart, all in one `pressed` ring 3
  wider on both sides. From the fourth on, a part is an outline of 1.5.
- A box in a bed has the bed's corner less the gap: `NeumorphicShapes.nested(…, 4)`. A plan's corners:
  `neumorphicRoundedPath(…)`.
- More is a larger mark: four steps from .44 to .85 of a cell's side.
- What is still to come is an outline of 1.5 along `neumorphicDashed(path, 3, 3)`, in `theme.colors.accentMark`.
- From right to left mirror the places, not the canvas: the light turns by itself. A ring still runs clockwise.

## Words

- Large figure: `theme.textTheme.figure`, in `RawStatValue(fit: true, child: …)`, which shrinks it into its room. On a
  dial, or several side by side: `theme.textTheme.value`.
- Label, above the figure: `theme.textTheme.micro`, quiet by itself.
- A scale: `theme.textTheme.micro.tabular`, 8 below the bed, or inside it at the start.
- A bar's value: `theme.textTheme.micro` in `theme.colors.text`, 5 above the bar.

## Foreign here

- An outline round a bed, a bar or a point.
- A bar shaded like a tube.
- A coloured shadow: the shade is the wall's own.
- More said by a deeper tint.
- An upright grid, or an axis line up the side.
- Words on ink, or in capitals.

## One, whole

```dart
import 'package:neumorphism_ui/neumorphism_parts.dart';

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
    final theme = context.neumorphicTheme, type = theme.textTheme;
    return Semantics(
      label: semanticLabel,
      excludeSemantics: true,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(label, style: type.micro),
          RawStatValue(fit: true, child: Text(figure, style: type.figure)),
          const SizedBox(height: 16),
          NeumorphicWell(
            small: true,
            padding: const EdgeInsets.all(4),
            child: CustomPaint(
              size: const Size.fromHeight(36),
              painter: _DayPainter(this, theme, Directionality.of(context)),
            ),
          ),
          const SizedBox(height: 8),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 4),
            child: ScaleWords({
              for (var h = 6; h <= 22; h += 2) (h - 6) / 16: '$h',
            }, style: type.micro.tabular),
          ),
        ],
      ),
    );
  }
}

class _DayPainter extends CustomPainter {
  const _DayPainter(this.day, this.theme, this.reading);

  final DayStrip day;
  final NeumorphicThemeData theme;
  final TextDirection reading;

  @override
  void paint(Canvas canvas, Size size) {
    final c = theme.colors, corners = theme.shapes;
    double x(double hour) {
      final at = size.width * (hour - 6) / 16;
      return reading == TextDirection.rtl ? size.width - at : at;
    }

    Path span((double, double) s) =>
        NeumorphicShapes.nested(
          corners.corner(corners.control),
          4,
        ).getOuterPath(
          Rect.fromPoints(Offset(x(s.$1), 0), Offset(x(s.$2), size.height)),
        );
    for (final hours in day.taken) {
      raised(canvas, theme, span(hours), Color.lerp(c.barStart, c.barEnd, .5)!);
    }
    raised(canvas, theme, span(day.chosen), c.accentMark, chosen: true);
    final bead = Offset(x(day.now), -8);
    curve(canvas, [bead, Offset(bead.dx, size.height + 4)], c.accentMark);
    neumorphicPaintLed(canvas, bead, 6, c);
  }

  @override
  bool shouldRepaint(_DayPainter old) =>
      old.day != day || old.theme != theme || old.reading != reading;
}
```
