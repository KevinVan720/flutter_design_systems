# Drawing your own in Ledger

Paint a widget only when nothing else shows what the screen needs. Take the first of these that does:

1. **A part of ledger_ui.** These already show data: `LedgerMonthLine`, `LedgerCumulativeChart`, `LedgerMonthBars`, `LedgerPieChart`, `LedgerScatterChart`, `LedgerHeatmap`, `LedgerSparkline`, `LedgerGauge`, `LedgerProgressBar`, `LedgerProgressRing`, `LedgerStepProgress`, `LedgerStat`, `LedgerCounter`, `LedgerSoundBars`, `LedgerTimeline`, `LedgerDatePicker`, `LedgerSlider`, `LedgerRangeSlider`, `LedgerRulerPicker`, `LedgerDialPicker`.
2. **An arrangement** of parts, words, lines and icons.
3. **A picture or an icon** for what exists in the world: a person, a car, a fish, a house. A package for a subject of
   its own: a map, a barcode.
4. **A painting** for a shape that the app's own figures make: a tide, the plan of a garden, the taken hours of a day. It
   has to look as if it came with ledger_ui, and this page says how.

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

## In every drawing

- Every line, mark and fill stands for a figure of the app. What stands for nothing goes.
- One function turns a value into a place, and all that is painted uses it.
- Words are `Text` widgets above, below or beside the painting, or in the empty middle of a ring. None lies on a line or
  a fill, and no line runs through one. In a ring they stand in a `FittedBox` with `BoxFit.scaleDown`, .7 of the hole
  wide and high, and no hand goes out from the middle. Paint only a word that moves with its mark.
- Days, or whatever comes in a row, take equal steps over the whole width: a bar in the middle of its step, its word
  below it, all of these words on one line. Gaps in points are those between the bars of one group.
- A ring for a day or a timer is closed and starts at the top. All of it is drawn first, as the empty part, then what
  counts on it. Now, and other points, lie on the band. A full turn is `addOval`, for a band twice, with
  `PathFillType.evenOdd`: `arcTo` draws nothing then.
- A hole in any other shape is a second outline in its path, with `PathFillType.evenOdd` too, or a clip with
  `ClipOp.difference` from `dart:ui`. Cut out with `Path.combine`, it comes back filled in a browser.
- The words of a scale are `ScaleWords`, here below. Those down the side of a drawing come first, unless this page says
  that they stand at its end.
- From right to left the drawing is mirrored, and its words are not.
- A screen reader gets one sentence for the whole: `Semantics(label: …, excludeSemantics: true, child: …)`.
- The width comes from the parent, all of it with `size: const Size.fromHeight(…)`: a `CustomPaint` without a size is 0
  wide in a column. The figures come from the constructor, the colours from the theme, and `shouldRepaint` compares
  them all.

```dart
import 'dart:math' as math;

/// The words of a scale, each centred on its place: 0 at the start of the
/// drawing, 1 at its end. Where two would come closer than 8, every second one
/// stands, or every third. [down] the side of a drawing, 0 is at the top, and
/// the words at both ends stand half out of it, so leave them room:
///
///     SizedBox(
///       height: 160,
///       child: Row(
///         spacing: 8,
///         children: [
///           ScaleWords({0: '21', 1: '9'}, style: style, down: true),
///           Expanded(child: drawing),
///         ],
///       ),
///     )
class ScaleWords extends StatelessWidget {
  const ScaleWords(
    this.words, {
    super.key,
    required this.style,
    this.down = false,
  });

  final Map<double, String> words;
  final TextStyle style;
  final bool down;

  @override
  Widget build(BuildContext context) {
    final places = words.keys.toList()..sort();
    final set = DefaultTextStyle.of(context).style.merge(style);
    Size sizeOf(double place) {
      final painter = TextPainter(
        text: TextSpan(text: words[place], style: set),
        textDirection: Directionality.of(context),
        textScaler: MediaQuery.textScalerOf(context),
      )..layout();
      final size = painter.size;
      painter.dispose();
      return size;
    }

    final sizes = {for (final place in places) place: sizeOf(place)};
    double along(double place) =>
        down ? sizes[place]!.height : sizes[place]!.width;
    final across = [
      for (final size in sizes.values) down ? size.width : size.height,
    ].fold(0.0, math.max);
    return SizedBox(
      width: down ? across : null,
      height: down ? null : across,
      child: LayoutBuilder(
        builder: (context, box) {
          final length = down ? box.maxHeight : box.maxWidth;
          double from(double place) {
            final start = place * length - along(place) / 2;
            return down
                ? start
                : math.max(0, math.min(start, length - along(place)));
          }

          var step = 1;
          bool touches(int i) =>
              from(places[i - step]) + along(places[i - step]) + 8 >
              from(places[i]);
          while ([
            for (var i = step; i < places.length; i += step) i,
          ].any(touches)) {
            step++;
          }
          return Stack(
            clipBehavior: Clip.none,
            children: [
              for (var i = 0; i < places.length; i += step)
                PositionedDirectional(
                  start: down ? null : from(places[i]),
                  end: down ? 0 : null,
                  top: down ? from(places[i]) : 0,
                  child: Text(words[places[i]]!, style: style, maxLines: 1),
                ),
            ],
          );
        },
      ),
    );
  }
}
```

## One, whole

A day from 6 to 22: the hours taken, the ones chosen, and now. All the code on this page is one file, its imports first.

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
