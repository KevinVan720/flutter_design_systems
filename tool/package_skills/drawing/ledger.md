## What it stands on

The page: a drawing is directly on it, without a card, a box or a background. It has a line below it. A strip or a track is
an empty frame, 22 high.

## Colours

- Main shape: `theme.textPrimary`, in parallel lines. A drawing may be all in `theme.pace` instead, as `LedgerMonthBars` is.
- A second kind: `theme.pace`, its lines the other way, 3.4 apart. A third: `theme.textFaint`, 4.4 apart.
- What is empty: the background in a light frame.
- Chosen: `theme.textPrimary`, solid. Now: `theme.pace`, the green.
- Good: `theme.moneyIn`. Late or low: `theme.warning`, a grey. Bad: `theme.over`, for what is past its limit.
- Grid: `ledgerDotted(canvas, y, left, right, theme.textPrimary)`, light by itself. Axis: `theme.textPrimary`.
- Text: `theme.textPrimary` for numbers, `theme.textTertiary` for the rest.

## Line, ends, corners, fill

Everything is drawn in fine lines, as on a banknote. These four functions do it:

```dart
/// A [box], or any closed [shape], hatched in [color] and edged, its strokes
/// [gap] apart. A gap of 0 prints it solid; null leaves an empty frame.
void engraved(
  Canvas canvas,
  LedgerThemeData theme,
  double? gap, {
  Rect? box,
  Path? shape,
  Color? color,
  double angle = 60,
}) {
  final path = shape ?? (Path()..addRect(box!)), r = path.getBounds();
  final ink = color ?? theme.textPrimary;
  if (gap == null) {
    final faint = ledgerWithOpacity(ink, .22);
    return canvas.drawPath(path, ledgerStroke(faint, .7));
  }
  if (gap == 0) return canvas.drawPath(path, Paint()..color = ink);
  final strokes = ledgerHatch(
    (x, y) => true,
    r.left,
    r.top,
    r.right,
    r.bottom,
    gap,
    angle: angle,
  );
  canvas
    ..save()
    ..clipPath(path)
    ..drawPath(strokes, ledgerStroke(ledgerWithOpacity(ink, .85), .7))
    ..restore()
    ..drawPath(path, ledgerStroke(ink, .8));
}

/// A curve through [points], the ground under it engraved down to [foot]. It
/// takes long to cut, so don't let it move.
void curve(
  Canvas canvas,
  LedgerThemeData theme,
  List<Offset> points,
  double foot,
) {
  final ink = theme.textPrimary;
  final ground = ledgerEngravedArea(points, 0, foot, 3.1);
  ledgerPaintArea(canvas, ground, ledgerFade(ink, 0, foot), ink, .6);
  ledgerStrokedLine(canvas, points, ink, theme.background);
}

/// Now: a line from [a] to [b], across a strip or a band.
void nowLine(Canvas canvas, LedgerThemeData theme, Offset a, Offset b) => canvas
  ..drawLine(a, b, ledgerStroke(theme.background, 3))
  ..drawLine(a, b, ledgerStroke(theme.pace, 1.3));

/// A piece of a ring 7 thick, for [engraved]. Angles in radians, 0 at three
/// o'clock; the whole ring sweeps 6.283.
Path band(Offset centre, double radius, double from, double sweep) {
  Rect at(double r) => Rect.fromCircle(center: centre, radius: r);
  return Path()
    ..arcTo(at(radius + 3.5), from, sweep, true)
    ..arcTo(at(radius - 3.5), from + sweep, -sweep, false)
    ..close();
}
```

- Corners are square, and lines end without a round cap. An edge is .8 wide, a base line 1, a curve 1.5.
- How much, cell by cell: lines 9, 5 and 2.6 apart, then solid. Cells are 4 apart.
- Bars are half as wide as their step. The last one, or the chosen one, is solid. Below them is
  `ledgerDoubleRule(canvas, y, left, right, theme.textPrimary)`.
- A ring or an arc is a `band`: all of it empty, and on it what is reached, its lines 3.3 apart.
- Now is a `nowLine` across a strip or a band, 4 longer on either side.
- A curve needs a point every few pixels. An important one is `ledgerRing(canvas, at, ink, theme.background)`. Now is
  `ledgerNowMark(canvas, at, theme.pace, theme.background)`, and `ledgerDrop(canvas, at, foot, theme.pace)` down to the
  base line.
- A time axis has marks below its base line, `ledgerRulerTicks` as in the example: the long ones are where there is a
  label. What is still to come may be shaded by `ledgerAhead(canvas, box, ink)`.
- A plan or a forecast is a `ledgerStrokedLine` too, dashed 5 on and 3 off.

## Words

- Large number: `theme.figureSmall`, the serif. The main amount of a page is a `LedgerFigure`.
- Label, above the number: `theme.label`, in capitals by `upperCaseFor(…)`.
- A scale: `theme.plotScale(LedgerLayout.isWide(context))`, 4 below the marks. The numbers of a vertical scale are at its end.
- A text beside now's point: `theme.plotPoint`, green. A note: `theme.plotNote`.

## Foreign here

- A light, flat fill: a shape is made of lines, or it is solid.
- A third colour: the text colour, green and lines are enough. Red means too much.
- A thick line, a round end, a round corner.
- A box, a card or a shadow around the drawing.
- A gradient: only the lines below a curve fade.

## One, whole

```dart
import 'package:ledger_ui/ledger_parts.dart';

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
    final theme = context.ledgerTheme;
    final name = upperCaseFor(label, Localizations.maybeLocaleOf(context));
    return Semantics(
      label: semanticLabel,
      excludeSemantics: true,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(name, style: theme.label),
          const SizedBox(height: LedgerSpacing.s6),
          Text(figure, style: theme.figureSmall),
          const SizedBox(height: LedgerSpacing.s8),
          Transform.flip(
            flipX: Directionality.of(context) == TextDirection.rtl,
            child: CustomPaint(
              size: const Size.fromHeight(34),
              painter: _DayPainter(this, theme),
            ),
          ),
          const SizedBox(height: LedgerSpacing.s4),
          ScaleWords({
            for (var h = 6; h <= 22; h += 2) (h - 6) / 16: '$h',
          }, style: theme.plotScale(LedgerLayout.isWide(context))),
        ],
      ),
    );
  }
}

class _DayPainter extends CustomPainter {
  const _DayPainter(this.day, this.theme);

  final DayStrip day;
  final LedgerThemeData theme;

  @override
  void paint(Canvas canvas, Size size) {
    const top = 4.0, foot = 26.0;
    final ink = theme.textPrimary;
    double x(num hour) => size.width * (hour - 6) / 16;
    Rect span((double, double) s) => Rect.fromLTRB(x(s.$1), top, x(s.$2), foot);
    engraved(canvas, theme, null, box: span((6, 22)));
    for (final hours in day.taken) {
      engraved(canvas, theme, 2.6, box: span(hours));
    }
    engraved(canvas, theme, 0, box: span(day.chosen));
    nowLine(canvas, theme, Offset(x(day.now), 0), Offset(x(day.now), foot + 4));
    final end = Offset(size.width, foot);
    canvas.drawLine(const Offset(0, foot), end, ledgerStroke(ink, 1));
    // A tick for each hour from 6 to 22, long where a word stands.
    final long = {for (var h = 6; h <= 22; h += 2) h};
    ledgerRulerTicks(canvas, x, foot, 22, 22, ink, from: 6, long: long);
  }

  @override
  bool shouldRepaint(_DayPainter old) => old.day != day || old.theme != theme;
}
```
