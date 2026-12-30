## What it stands on

The white of an `AntCard`, which the page brings. No chart has a ground, a frame or a shadow of its own, so a painting
has none either. Where two shapes meet, that white (`theme.colors.container`) shows between them.

## Colours

- Main shape: `theme.chartStyle?.backgroundColor?.resolve({}) ?? AntHue.blue.color`. That is the charts' blue: the same
  in the dark, and beside any main colour of the app.
- A second kind: `AntHue.cyan.color`. A third: `AntHue.orange.color`.
- Empty part: the bare white; along a track or a ring `theme.colors.fillSecondary`.
- Chosen: it keeps its strength, and the others fall to .35 of theirs. What a finger has set, such as a handle:
  `theme.colors.primary.base`. Now: a line in `theme.colors.text`.
- Good: `theme.colors.success.base`. Late or low: `theme.colors.warning.base`. Bad: `theme.colors.error.base`.
- Grid: `theme.colors.text` at .1, in the dark .25. There is no axis, only short marks in `theme.colors.textTertiary`.
- Words: `theme.colors.text` for figures, `theme.colors.textTertiary` for the rest.

## Line, ends, corners, fill

All is flat and exact. These three draw it:

```dart
/// A line from point to point, straight between them. Curves are 1 wide too.
void drawn(
  Canvas canvas,
  List<Offset> points,
  Color color, [
  double width = 1,
]) => canvas.drawPath(
  Path()..addPolygon(points, false),
  Paint()
    ..style = PaintingStyle.stroke
    ..strokeCap = StrokeCap.round
    ..strokeJoin = StrokeJoin.round
    ..strokeWidth = width
    ..color = color,
);

/// An area without an edge: a [box], or any closed [shape]. Its [strength] is
/// .95 in a plot, .85 under a curve and 1 on a track.
void filled(
  Canvas canvas,
  Color color, {
  Rect? box,
  Path? shape,
  double strength = .95,
}) => canvas.drawPath(
  shape ?? (Path()..addRect(box!)),
  Paint()..color = color.withValues(alpha: color.a * strength),
);

/// A line of the grid, at nought too: dashes of 3, 4 apart.
void dashed(Canvas canvas, AntThemeData theme, Offset from, Offset to) {
  final way = to - from, length = way.distance;
  final pen = Paint()
    ..strokeWidth = .5
    ..color = theme.colors.text.withValues(alpha: theme.isDark ? .25 : .1);
  for (var at = 0.0; at < length; at += 7) {
    final end = math.min(at + 3, length);
    canvas.drawLine(
      from + way * (at / length),
      from + way * (end / length),
      pen,
    );
  }
}
```

- Corners are square: bars, cells, slices. Only a track has round ends, 8 high or more; the parts on it are cut straight.
- The white between: 1 round a cell, 2 on a track, a tenth of the step between bars. Nought is a line of 1.
- An area ends without a line: its edge is the curve. A curve alone has no dots.
- The chosen place on a curve: an upright line in `theme.colors.text` at .5, in the dark .25, and a disc of radius 3 on
  one of 5 in `theme.colors.container`. Now, on a track, is 2 wide and full.
- A ring is .06 of its width thick, with round ends, from the top, on a whole one in `theme.colors.fillSecondary`:
  `drawn` twice. Now on it: a disc of radius 8 in its colour, on that one of 6 in `theme.colors.elevated`.
- Marks of a scale point outwards, 4 long and 1 wide, from a plot's edge, or 3 off a track or a ring.

## Words

- Large figure below its label: `AntStatistic(title: …, value: …)`, with the painting as its `child:`. In a ring
  `theme.textTheme.heading3`.
- Every other word: `theme.textTheme.small` in `theme.colors.textTertiary`, 4 off the marks. A bar's value stands above
  the bar, in the same style.
- A legend's word is `theme.colors.text`, 8 after a square of 8.

## Foreign here

- An axis line, or a grid drawn through.
- A curve thicker than 1, or one that edges an area.
- Round corners on a bar.
- A gradient, a shadow, a hatching.
- Bold words, capitals.

## One, whole

```dart
import 'package:ant_design_ui/ant_design_ui.dart';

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
    final theme = AntTheme.of(context);
    return Semantics(
      label: semanticLabel,
      excludeSemantics: true,
      child: AntStatistic(
        title: label,
        value: figure,
        child: Column(
          spacing: theme.metrics.xxs,
          children: [
            Transform.flip(
              flipX: Directionality.of(context) == TextDirection.rtl,
              child: CustomPaint(
                size: const Size.fromHeight(31),
                painter: _DayPainter(this, theme),
              ),
            ),
            ScaleWords(
              {for (var h = 6; h <= 22; h += 2) (h - 6) / 16: '$h'},
              style: theme.textTheme.small.copyWith(
                color: theme.colors.textTertiary,
                height: 1.3,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _DayPainter extends CustomPainter {
  const _DayPainter(this.day, this.theme);

  final DayStrip day;
  final AntThemeData theme;

  @override
  void paint(Canvas canvas, Size size) {
    final c = theme.colors;
    final blue =
        theme.chartStyle?.backgroundColor?.resolve({}) ?? AntHue.blue.color;
    double x(double hour) => size.width * (hour - 6) / 16;
    void part((double, double) hours, double strength) {
      Rect box(double by) =>
          Rect.fromLTRB(x(hours.$1) + by, 0, x(hours.$2) - by, 24);
      filled(canvas, c.container, box: box(-1), strength: 1);
      filled(canvas, blue, box: box(1), strength: strength);
    }

    final track = Rect.fromLTWH(0, 0, size.width, 24);
    canvas
      ..save()
      ..clipRRect(RRect.fromRectAndRadius(track, const Radius.circular(12)));
    filled(canvas, c.fillSecondary, box: track, strength: 1);
    for (final hours in day.taken) {
      part(hours, .35);
    }
    part(day.chosen, 1);
    canvas.restore();
    for (var h = 6.0; h <= 22; h += 2) {
      drawn(canvas, [Offset(x(h), 27), Offset(x(h), 31)], c.textTertiary);
    }
    final now = x(day.now);
    drawn(canvas, [Offset(now, -4), Offset(now, 28)], c.text, 2);
  }

  @override
  bool shouldRepaint(_DayPainter old) => old.day != day || old.theme != theme;
}
```
