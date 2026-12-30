## What it stands on

The white of a `Fluent2Card` or a `Fluent2ListSection`, which the page brings. No chart has a ground, a frame or a
shadow of its own. That white, `theme.surface`, also shows between two shapes and round a dot.

## Colours

- Main shape: `Fluent2ChartHue.brand.of(theme)`, the app's blue. More or less of it: from
  `Color.lerp(theme.surface, Fluent2ChartHue.brand.of(theme), .12)` up to the full blue.
- Kinds side by side leave the blue out. They are `Fluent2ChartHue.cornflower.of(theme)`,
  `Fluent2ChartHue.pumpkin.of(theme)` and on, in the order of `Fluent2ChartHue.categorical`; what is left over is
  `Fluent2ChartHue.neutral.of(theme)`.
- Empty part, on a track or a ring: `fluent2ProgressTrack(theme)`. A cell without a value:
  `theme.colors.neutralBackground3` with an edge of 1 in `theme.colors.neutralStroke2`.
- Chosen: it keeps its strength, and the others fall to .4 of theirs. Where shades already speak, it has an outline of 2
  in `theme.textPrimary` instead.
- Now: a line in `theme.textPrimary`; across a curve one in `theme.edge`.
- Good: `fluent2ProgressFill(theme, Fluent2ProgressColor.success)`. Late or low:
  `fluent2ProgressFill(theme, Fluent2ProgressColor.warning)`. Bad:
  `fluent2ProgressFill(theme, Fluent2ProgressColor.error)`.
- Grid and axis: `fluent2Step(theme, theme.colors.neutralStroke2)`.
- Words: `theme.textPrimary` for figures, `theme.textSecondary` for names, `theme.textTertiary` for a scale.

## Line, ends, corners, fill

All is flat, and a little soft at its corners. These three draw it:

```dart
/// A line from point to point: a curve is 2 wide, the grid and a mark 1. A ring
/// is one too, 12 wide, with straight [ends].
void drawn(
  Canvas canvas,
  List<Offset> points,
  Color color, {
  double width = 2,
  StrokeCap ends = StrokeCap.round,
}) => canvas.drawPath(
  Path()..addPolygon(points, false),
  Paint()
    ..style = PaintingStyle.stroke
    ..strokeCap = ends
    ..strokeJoin = StrokeJoin.round
    ..strokeWidth = width
    ..color = color,
);

/// An area: a [box] with the theme's small corners, or any closed [shape].
/// [strength] is .4 beside a chosen one and .16 below a curve.
void filled(
  Canvas canvas,
  Fluent2ThemeData theme,
  Color color, {
  Rect? box,
  Path? shape,
  double strength = 1,
}) {
  final corner = Radius.circular(theme.radiusSmall);
  canvas.drawPath(
    shape ?? (Path()..addRRect(RRect.fromRectAndRadius(box!, corner))),
    Paint()..color = color.withValues(alpha: color.a * strength),
  );
}

/// The place that counts on a curve or a ring: a dot ringed in the card's
/// white.
void dotted(Canvas canvas, Fluent2ThemeData theme, Offset at, Color color) =>
    canvas
      ..drawCircle(at, 6, Paint()..color = theme.surface)
      ..drawCircle(at, 4, Paint()..color = color);
```

- A curve has `dotted` at its last point, or at the chosen one, there with a line of 1 in `theme.edge` from the top down
  to nought. The area below a curve ends at nought too.
- The grid is three lines across: the top, the half and nought.
- Bars have `theme.radiusSmall` at all four corners, are .6 of their step wide and at most 24. Nought is a stub 2 high.
- Between cells, and between the parts of a track or a ring, are 2 of white.
- A track is a pill, 8 to 12 high, its parts cut straight. Now on it: a line 2 wide, 4 longer at both ends, with 2 of
  white on each side.
- A ring starts at the top, or is open at its foot for a quarter. It is 12 wide, one of several parts 24. The empty part
  is drawn first, all the way. Now on it: `dotted`.

## Words

- Large figure below its label: `Fluent2Stat(label: …, value: …, framed: false)`. In a ring
  `theme.title3.figuresIn(theme)`, below it `theme.body1.c(theme.textSecondary)`.
- A scale: `theme.caption1.figuresIn(theme).c(theme.textTertiary)`, `theme.spacing.s` below the drawing.
- A bar's value stands `theme.spacing.xs` above it: `theme.caption1.c(theme.textSecondary)`. The chosen one's value and
  name are `theme.caption1Strong.c(theme.textPrimary)`.
- A legend's word: `theme.caption1.c(theme.textSecondary)`, after a round dot of 8.

## Foreign here

- A dashed line, a grid that runs upwards.
- A gradient, a shadow, a hatching. An outline round a coloured shape that is not the chosen one.
- A bar that is round at its top only.
- Large round corners: only a track is a pill.
- Strong words on anything but a figure and the chosen one.

## One, whole

```dart
import 'dart:ui' show ClipOp;

import 'package:fluent2_design_ui/fluent2_design_parts.dart';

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
    final theme = Fluent2Theme.of(context);
    return Semantics(
      label: semanticLabel,
      excludeSemantics: true,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        spacing: theme.spacing.s,
        children: [
          Fluent2Stat(label: Text(label), value: Text(figure), framed: false),
          Transform.flip(
            flipX: Directionality.of(context) == TextDirection.rtl,
            child: CustomPaint(
              size: const Size.fromHeight(20),
              painter: _DayPainter(this, theme),
            ),
          ),
          ScaleWords({
            for (var h = 6; h <= 22; h += 2) (h - 6) / 16: '$h',
          }, style: theme.caption1.figuresIn(theme).c(theme.textTertiary)),
        ],
      ),
    );
  }
}

class _DayPainter extends CustomPainter {
  const _DayPainter(this.day, this.theme);

  final DayStrip day;
  final Fluent2ThemeData theme;

  @override
  void paint(Canvas canvas, Size size) {
    double x(double hour) => size.width * (hour - 6) / 16;
    final blue = Fluent2ChartHue.brand.of(theme), now = x(day.now);
    final track = Rect.fromLTRB(0, 4, size.width, 16);
    final pill = Path()
      ..addRRect(RRect.fromRectAndRadius(track, const Radius.circular(6)));
    final gap = Rect.fromLTRB(now - 3, 4, now + 3, 16);
    canvas
      ..save()
      ..clipPath(pill)
      ..clipRect(gap, clipOp: ClipOp.difference);
    void part(double from, double to, Color color, [double strength = 1]) {
      if (to <= from) return;
      final box = Rect.fromLTRB(x(from) + 1, 4, x(to) - 1, 16);
      filled(
        canvas,
        theme,
        color,
        shape: Path()..addRect(box),
        strength: strength,
      );
    }

    var free = 5.0; // an hour past both ends, where the pill cuts
    for (final hours in [
      ...day.taken,
      day.chosen,
    ]..sort((a, b) => a.$1.compareTo(b.$1))) {
      part(free, hours.$1, fluent2ProgressTrack(theme));
      part(hours.$1, hours.$2, blue, hours == day.chosen ? 1 : .4);
      free = hours.$2;
    }
    part(free, 23, fluent2ProgressTrack(theme));
    canvas.restore();
    drawn(canvas, [Offset(now, 1), Offset(now, 19)], theme.textPrimary);
  }

  @override
  bool shouldRepaint(_DayPainter old) => old.day != day || old.theme != theme;
}
```
