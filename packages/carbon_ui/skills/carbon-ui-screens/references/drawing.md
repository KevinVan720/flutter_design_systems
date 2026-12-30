# Drawing your own in IBM Carbon

Paint a widget only when nothing else shows what the screen needs. Take the first of these that does:

1. **A part of carbon_ui.** These already show data: `CarbonLineChart`, `CarbonAreaChart`, `CarbonBarChart`, `CarbonPieChart`, `CarbonScatter`, `CarbonHeatmap`, `CarbonSparkline`, `CarbonGauge`, `CarbonMeter`, `CarbonProgressBar`, `CarbonSpinner`, `CarbonStepProgress`, `CarbonStat`, `CarbonCounter`, `CarbonSoundBars`, `CarbonTimeline`, `CarbonCalendar`, `CarbonSlider`, `CarbonRangeSlider`, `CarbonRulerPicker`, `CarbonDialPicker`.
2. **An arrangement** of parts, words, lines and icons.
3. **A picture or an icon** for what exists in the world: a person, a car, a fish, a house. A package for a subject of
   its own: a map, a barcode.
4. **A painting** for a shape that the app's own figures make: a tide, the plan of a garden, the taken hours of a day. It
   has to look as if it came with carbon_ui, and this page says how.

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
