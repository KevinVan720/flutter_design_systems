## What it stands on

A display's glass: pale green under dark ink in light, smoked under lit ink in dark.
`applianceGlass(theme, padding: …, child: …)` paints it with its shade and its lip, as the theme has them, so a painter
paints no ground. The padding is 12, and 8 at the foot. The glass stands on an `AppliancePanel` or on the page itself.

Small in a row there is no glass: a line 1.5 wide in `theme.colors.textMuted`, its last reading a disc of radius 3 in
`theme.colors.signal`.

## Colours

On the glass:

- Main shape: `theme.colors.onDisplay`.
- A second kind: `theme.colors.ready`. A third and a fourth: `applianceTraces(theme.colors)[2]` and
  `applianceTraces(theme.colors)[3]`, the same two a step softer.
- Empty part: `applianceDisplaySlot(theme.colors)`, a slot under every shape, as long as the whole.
- Chosen, and now: `theme.colors.displaySignal`. The chosen shape changes its fill and nothing else.
- Good: `theme.colors.onDisplay`. Late or low: `theme.colors.displaySignal`, or a word where one is chosen too. Bad:
  `theme.colors.danger`.
- Grid: `theme.colors.onDisplay.withValues(alpha: .14)`, the floor line at `.42`.
- Words: `theme.colors.onDisplay` for figures, `applianceDisplayFaint(theme.colors, .7)` for labels, `.6` for a scale.

## Line, ends, corners, fill

These two draw all of it:

```dart
/// A segment behind the glass, flat: a [box], or any closed [shape]. An area
/// under a curve fades down the plot it stands in, [under].
void lit(Canvas canvas, Color color, {Rect? box, Path? shape, Rect? under}) {
  final paint = Paint()..color = color;
  if (under != null) {
    paint.shader = LinearGradient(
      begin: Alignment.topCenter,
      end: Alignment.bottomCenter,
      colors: [color.withValues(alpha: .38), color.withValues(alpha: .04)],
    ).createShader(under);
  }
  if (shape != null) return canvas.drawPath(shape, paint);
  const corner = Radius.circular(2);
  canvas.drawRRect(RRect.fromRectAndRadius(box!, corner), paint);
}

/// A line from reading to reading: a trace, its light round it. The thinner
/// ones are bare: a needle is 1.5 wide, the grid, the floor and a tick 1.
void line(Canvas canvas, Color color, List<Offset> points, [double width = 2]) {
  final path = Path()..addPolygon(points, false);
  final paint = Paint()
    ..style = PaintingStyle.stroke
    ..strokeCap = width < 2 ? StrokeCap.butt : StrokeCap.round
    ..strokeJoin = StrokeJoin.round;
  if (width == 2) {
    paint.color = color.withValues(alpha: .25);
    canvas.drawPath(path, paint..strokeWidth = 5);
  }
  paint.color = color;
  canvas.drawPath(path, paint..strokeWidth = width);
}
```

- Bars, cells and stretches have corners of 2 at any size, and so has the slot under them. A bar's slot is as tall as
  the plot.
- Gaps: a quarter of the step between bars, 3 between cells, 2 between parts laid end to end. Nought is a stub 2 high.
- An arc or a ring is a stroke 12 wide with straight ends (`StrokeCap.butt`), its empty part the slot, as wide and all
  round. Its reading is where the lit part ends. A ring of parts is 18 wide, .04 radians between two.
- A point is a disc of radius 3.5 on one of 4.5 in `theme.colors.display`: 1 of glass parts it from what lies under it.
- The point read out: a line 1 wide through the whole plot, on it discs of 5 and 3 in `theme.colors.displaySignal` and
  `theme.colors.display`, and one of 2 in the trace's colour.
- Now is a needle that stands out 4 at both ends, across a ring too.
- A printed scale: ticks 3 long, the first, the middle and the last 6, in `applianceDisplayFaint(theme.colors, .5)`.
- Only a lamp glows: `ApplianceLamp(lit: true, size: 8, color: …)` before each name of a legend, below the glass.

## Words

- Large figure: `theme.textTheme.display`, a unit given apart `theme.textTheme.heading` at `.76`. Inside an arc
  `theme.textTheme.figure`, its unit too.
- Label: `theme.textTheme.secondary`, above the figure at the start. In an arc it stands below the figure.
- A scale: `theme.textTheme.legend`, not in capitals, right below the ticks. Down the side it ends 6 before the plot.
- Figures that stand in a row or change have `FontFeature.tabularFigures()`.

## Foreign here

- An outline round a bar, a cell or an arc, the chosen one too.
- A shadow, a gloss or a gradient on them.
- Round ends on bars and arcs behind glass.
- A dashed line, or an axis up the side.
- Words on a bar or in a cell.
- The signal as a series' own colour.

## One, whole

```dart
import 'package:appliance_ui/appliance_parts.dart';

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
    final theme = context.applianceTheme, c = theme.colors;
    final type = theme.textTheme;
    const tabular = [FontFeature.tabularFigures()];
    final tick = type.legend.copyWith(
      color: applianceDisplayFaint(c, .6),
      fontFeatures: tabular,
    );
    return Semantics(
      label: semanticLabel,
      excludeSemantics: true,
      child: applianceGlass(
        theme,
        padding: const EdgeInsets.fromLTRB(12, 12, 12, 8),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              label,
              style: type.secondary.copyWith(
                color: applianceDisplayFaint(c, .7),
              ),
            ),
            Text(
              figure,
              style: type.display.copyWith(
                color: c.onDisplay,
                fontFeatures: tabular,
              ),
            ),
            const SizedBox(height: ApplianceSpacing.medium),
            Transform.flip(
              flipX: Directionality.of(context) == TextDirection.rtl,
              child: CustomPaint(
                size: const Size.fromHeight(48),
                painter: _DayPainter(this, c),
              ),
            ),
            ScaleWords({
              for (var h = 6; h <= 22; h += 2) (h - 6) / 16: '$h',
            }, style: tick),
          ],
        ),
      ),
    );
  }
}

class _DayPainter extends CustomPainter {
  const _DayPainter(this.day, this.c);

  final DayStrip day;
  final ApplianceColors c;

  @override
  void paint(Canvas canvas, Size size) {
    double x(num hour) => size.width * (hour - 6) / 16;
    Rect span((double, double) s) => Rect.fromLTRB(x(s.$1), 4, x(s.$2) - 2, 36);
    final whole = Rect.fromLTRB(0, 4, size.width, 36);
    lit(canvas, applianceDisplaySlot(c), box: whole);
    for (final hours in day.taken) {
      lit(canvas, c.onDisplay, box: span(hours));
    }
    lit(canvas, c.displaySignal, box: span(day.chosen));
    for (var h = 6; h <= 22; h++) {
      final to = Offset(x(h), h % 8 == 6 ? 48 : 45);
      line(canvas, applianceDisplayFaint(c, .5), [Offset(to.dx, 42), to], 1);
    }
    final at = x(day.now);
    line(canvas, c.displaySignal, [Offset(at, 0), Offset(at, 40)], 1.5);
  }

  @override
  bool shouldRepaint(_DayPainter old) => old.day != day || old.c != c;
}
```
