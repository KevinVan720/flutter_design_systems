## What it stands on

A plate of clear plastic: its bands are all the colour there is. On the bare page the drawing has a plate of its own,
and its words stand outside. In a card, a dialog or a sheet it lies on that piece's plastic, without a second plate.
`plate` below sees to both. A touch bends the bands by itself.

## Colours

- Main shape: `theme.colors.key`. Where one of many is chosen, or is today, the others have .4 of that ink.
- A second kind: `polariscopeSeriesInk(theme.colors, 1)`. A third: `polariscopeSeriesInk(theme.colors, 2)`.
- How much of one thing, place by place: the ink in five steps, .2, .38, .56, .78 and 1.
- Empty part: the clear plastic, on a ring `theme.colors.rule`. A place without a value is a box with an edge 1 wide in
  `theme.colors.rule`.
- Chosen: all of the ink. Now: the ruler's pointer, in `theme.colors.key`.
- Good: `theme.colors.success`. Late or low: `theme.colors.warning`. Bad: `theme.colors.danger`.
- Grid: `theme.colors.rule`. Base line and marks: `theme.colors.inkFaint`.
- Words: `theme.colors.ink` for figures, `theme.colors.inkSoft` for the rest.

## Line, ends, corners, fill

Every mark is ink, printed flat on the plastic, which shows through the thinner ones:

```dart
/// The clear plate a drawing stands on: on the bare page one of its own, in a
/// card that card's plastic.
Widget plate(
  BuildContext context,
  Widget drawing, {
  double corner = 12,
  EdgeInsets room = const EdgeInsets.fromLTRB(10, 14, 10, 8),
}) {
  if (PolariscopePlastic.maybeOf(context) != null) {
    return Padding(padding: room, child: drawing);
  }
  final clear = PolariscopeTheme.of(context).colors.stage;
  return PolariscopeCard(
    padding: room,
    style: PolariscopeStyle(
      backgroundColor: WidgetStatePropertyAll(clear),
      borderRadius: WidgetStatePropertyAll(BorderRadius.circular(corner)),
    ),
    child: drawing,
  );
}

/// Ink printed flat in a [box], or in any closed [shape]. [share] of the ink:
/// 1, .4 beside a chosen one, .16 under a curve.
void printed(
  Canvas canvas,
  Color ink, {
  Rect? box,
  Path? shape,
  double share = 1,
}) {
  final flat = Paint()..color = ink.withValues(alpha: share);
  if (shape != null) canvas.drawPath(shape, flat);
  if (box == null) return;
  final corner = Radius.circular(math.min(4, box.shortestSide / 2));
  canvas.drawRRect(RRect.fromRectAndRadius(box, corner), flat);
}

/// A line along [path]: a curve, an arc, or 1 wide the base and the grid.
void line(Canvas canvas, Color ink, Path path, {double width = 2.5}) {
  final pen = Paint()
    ..style = PaintingStyle.stroke
    ..strokeWidth = width
    ..strokeCap = StrokeCap.round
    ..strokeJoin = StrokeJoin.round
    ..color = ink;
  canvas.drawPath(path, pen);
}

/// Now: a wedge at [top], and a bar from it down to [foot].
void pointer(Canvas canvas, Color ink, Offset top, double foot) {
  final Offset(:dx, :dy) = top;
  final wedge = [Offset(dx - 6, dy), Offset(dx + 6, dy), Offset(dx, dy + 7)];
  printed(canvas, ink, shape: Path()..addPolygon(wedge, true));
  printed(canvas, ink, box: Rect.fromLTRB(dx - 1.5, dy + 2, dx + 1.5, foot));
}
```

- A curve is 2.5 wide, straight from point to point; a small one without a scale 2. The base and the grid are 1.
- Corners are 4 round. Bars are 48 wide at most and 4 apart in a group, cells 3 apart. Nought is a stub 2 high.
- A point is a disc of radius 3 on one of 5 in `theme.colors.stage`, left out where points stand closer than 22. The
  chosen one is 5 on 7, on a line 1 wide in `theme.colors.inkFaint` from the top to the base.
- A ring stands on a round plate: `plate(…, corner: 90, room: EdgeInsets.zero)` in a square of 180. Its line runs 16
  inside the rim, 5 % of the square thick, with round ends: all the way in `theme.colors.rule`, on it in ink as far as
  reached. Now is a disc of radius 8 on that line. Marks are 1.5 wide and 5 long, 6 inside it. Shares of a whole are
  13 % of the square less 8 thick, cut straight, 3 apart, 4 inside the rim.

## Words

- Large figure: `theme.textTheme.display`, its unit too. In a ring: `theme.textTheme.heading`, its name below.
- Label, 4 above the figure: `theme.textTheme.small`. A `PolariscopeStat` sets both.
- A scale: `theme.textTheme.caption`, 6 below the plate, or 8 beside it.
- Inside one drawing these distances are the charts' own, not the page's.

## Foreign here

- An edge round ink, a shadow, a glow.
- The colours of the bands in a mark. Only sound that was heard has them.
- A curve smoothed between its points.
- A dashed line, an axis up the side.
- Words on ink. They stand off the plate, or in the middle of a ring.

## One, whole

```dart
import 'package:polariscope_ui/polariscope_ui.dart';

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
    final theme = PolariscopeTheme.of(context);
    return Semantics(
      label: semanticLabel,
      excludeSemantics: true,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          PolariscopeStat(label: label, value: figure),
          const SizedBox(height: 12),
          plate(
            context,
            Transform.flip(
              flipX: Directionality.of(context) == TextDirection.rtl,
              child: CustomPaint(
                size: const Size.fromHeight(40),
                painter: _DayPainter(this, theme),
              ),
            ),
          ),
          const SizedBox(height: 6),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 10),
            child: ScaleWords({
              for (var h = 6; h <= 22; h += 2) (h - 6) / 16: '$h',
            }, style: theme.textTheme.caption),
          ),
        ],
      ),
    );
  }
}

class _DayPainter extends CustomPainter {
  const _DayPainter(this.day, this.theme);

  final DayStrip day;
  final PolariscopeThemeData theme;

  @override
  void paint(Canvas canvas, Size size) {
    final ink = theme.colors.key, foot = size.height;
    double x(double hour) => size.width * (hour - 6) / 16;
    Rect hours((double, double) span) =>
        Rect.fromLTRB(x(span.$1), 0, x(span.$2), foot);
    for (final span in day.taken) {
      printed(canvas, ink, box: hours(span), share: .4);
    }
    printed(canvas, ink, box: hours(day.chosen));
    final base = [Offset(0, foot), Offset(size.width, foot)];
    final along = Path()..addPolygon(base, false);
    line(canvas, theme.colors.inkFaint, along, width: 1);
    pointer(canvas, ink, Offset(x(day.now), -10), foot);
  }

  @override
  bool shouldRepaint(_DayPainter old) => old.day != day || old.theme != theme;
}
```
