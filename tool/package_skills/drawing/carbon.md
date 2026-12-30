## What it stands on

The page: a chart is directly on it, without a card, a frame or a shadow. Where two shapes meet, the background shows
between them. Its colour is `CarbonLayer.colorOf(context)`, on a `CarbonCard` too.

## Colours

- Main shape: `carbonSeriesColor(theme.colors, 0)`, a purple, in dark mode a lighter one. Only a single value on a
  track, as in `CarbonMeter`, is `theme.colors.interactive`.
- A second kind: `carbonSeriesColor(theme.colors, 1)`, and on in this order, up to 13. More or less of one thing: from
  `Color.lerp(theme.colors.layer01, carbonSeriesColor(theme.colors, 0), .23)` up to the full colour.
- Empty part, on a track, a ring or in a cell: `theme.colors.layerAccent01`.
- Chosen: it keeps its colour, and the others have .3 of their opacity. Where the shades already mean something, it has a
  border of 2 inside its edge instead, in `theme.colors.textPrimary`.
- Now: a line in `theme.colors.layerSelectedInverse`, black in light mode and white in dark mode.
- Good: `theme.colors.supportSuccess`. Late or low: `theme.colors.supportWarning`. Bad: `theme.colors.supportError`.
  Each has a text beside it that says so.
- Grid: `theme.colors.borderSubtle01`. Axis, and the line at a chosen place: `theme.colors.borderStrong01`.
- Text: `theme.colors.textPrimary` for numbers, `theme.colors.textSecondary` for the rest.

## Line, ends, corners, fill

All is flat and cut square. These three draw it:

```dart
/// A line from point to point, sharp at its bends and cut straight at its ends.
/// A curve is 2 wide, the axis 1.4, the grid 1, a ring 16.
void drawn(
  Canvas canvas,
  List<Offset> points,
  Color color, [
  double width = 2,
]) => canvas.drawPath(
  Path()..addPolygon(points, false),
  Paint()
    ..style = PaintingStyle.stroke
    ..strokeWidth = width
    ..color = color,
);

/// An area without an edge: a [box], or any closed [shape]. [strength] is .2
/// below a curve and .3 beside a chosen one.
void filled(
  Canvas canvas,
  Color color, {
  Rect? box,
  Path? shape,
  double strength = 1,
}) => canvas.drawPath(
  shape ?? (Path()..addRect(box!)),
  Paint()..color = color.withValues(alpha: color.a * strength),
);

/// The place that counts on a curve: a square of 8 on one of 12 in the colour
/// of the [ground].
void squared(Canvas canvas, Offset at, Color color, Color ground) {
  for (final (side, ink) in [(12.0, ground), (8.0, color)]) {
    final box = Rect.fromCenter(center: at, width: side, height: side);
    canvas.drawRect(box, Paint()..color = ink);
  }
}
```

- The grid is a line across at every step. The axis is drawn last, over the lower end of the bars. An area ends at it.
- A curve has no dots. At the chosen place, or at now, it has a vertical line 1 wide from the top to zero, and
  `squared`.
- Bars are 16 wide at most, those of one group 4 apart. Zero has no bar.
- A track is 8 to 16 high. Its pieces, and the cells of a plan, are 1 apart, and none is under 3 wide. Now on it: a line
  2 wide, 4 longer at both ends.
- One amount is a half ring 16 thick, from the left by way of the top to the right, on a whole one in the empty colour.
  A timer and the hours of a day go all round from the top, as thick. Only the shares of a whole are a broad ring: its
  hole is .55 of its radius, and its pieces are 2 apart. Now on a ring: the same line, across the ring.

## Words

- Label: `theme.textTheme.helperText01.copyWith(color: theme.colors.textSecondary)`.
- Large number below it: `theme.textTheme.heading05.tabular`. In a ring the number is above its label, which is
  `theme.textTheme.bodyCompact01.copyWith(color: theme.colors.textSecondary)` there.
- A scale: `theme.textTheme.helperText01.tabular` in the label's colour. `CarbonSpacing.spacing03` is between all of
  them and the drawing.
- A legend has a square of 12, then after 6 the text in `theme.colors.textPrimary`, as small as a label.

## Foreign here

- A round corner or a round end. Only the dots of a cloud of points are round, with a radius of 4.
- A panel or a frame around a chart.
- A gradient, a shadow, a hatching.
- A bold number or a text in capitals.
- Dots on a curve where nothing is chosen.

## One, whole

```dart
import 'package:carbon_ui/carbon_parts.dart';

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
    final theme = CarbonTheme.of(context), type = theme.textTheme;
    final quiet = type.helperText01.tabular.copyWith(
      color: theme.colors.textSecondary,
    );
    return Semantics(
      label: semanticLabel,
      excludeSemantics: true,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        spacing: CarbonSpacing.spacing03,
        children: [
          Text(label, style: quiet),
          Text(figure, style: type.heading05.tabular),
          Transform.flip(
            flipX: Directionality.of(context) == TextDirection.rtl,
            child: CustomPaint(
              size: const Size.fromHeight(24),
              painter: _DayPainter(this, theme.colors),
            ),
          ),
          ScaleWords({
            for (var h = 6; h <= 22; h += 2) (h - 6) / 16: '$h',
          }, style: quiet),
        ],
      ),
    );
  }
}

class _DayPainter extends CustomPainter {
  const _DayPainter(this.day, this.colors);

  final DayStrip day;
  final CarbonColors colors;

  @override
  void paint(Canvas canvas, Size size) {
    double x(double hour) => size.width * (hour - 6) / 16;
    void part(double from, double to, Color color, [double strength = 1]) {
      if (to <= from) return;
      final end = to < 22 ? x(to) - 1 : size.width;
      final box = Rect.fromLTRB(x(from), 4, end, 20);
      filled(canvas, color, box: box, strength: strength);
    }

    var free = 6.0;
    for (final hours in [
      ...day.taken,
      day.chosen,
    ]..sort((a, b) => a.$1.compareTo(b.$1))) {
      part(free, hours.$1, colors.layerAccent01);
      part(
        hours.$1,
        hours.$2,
        carbonSeriesColor(colors, 0),
        hours == day.chosen ? 1 : .3,
      );
      free = hours.$2;
    }
    part(free, 22, colors.layerAccent01);
    final now = x(day.now);
    drawn(canvas, [
      Offset(now, 0),
      Offset(now, 24),
    ], colors.layerSelectedInverse);
  }

  @override
  bool shouldRepaint(_DayPainter old) => old.day != day || old.colors != colors;
}
```
