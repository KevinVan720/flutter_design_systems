# Drawing your own in Sketch

Paint a widget only when nothing else shows what the screen needs. Take the first of these that does:

1. **A part of sketch_ui.** These already show data: `SketchLineChart`, `SketchAreaChart`, `SketchBarChart`, `SketchPieChart`, `SketchScatterChart`, `SketchHeatmap`, `SketchSparkline`, `SketchGauge`, `SketchMeter`, `SketchProgressBar`, `SketchSpinner`, `SketchStepProgress`, `SketchStat`, `SketchCounter`, `SketchSoundBars`, `SketchTimeline`, `SketchCalendar`, `SketchSlider`, `SketchRangeSlider`, `SketchRulerPicker`, `SketchDialPicker`.
2. **An arrangement** of parts, words, lines and icons.
3. **A picture or an icon** for what exists in the world: a person, a car, a fish, a house. A package for a subject of
   its own: a map, a barcode.
4. **A painting** for a shape that the app's own figures make: a tide, the plan of a garden, the taken hours of a day. It
   has to look as if it came with sketch_ui, and this page says how.

## What it stands on

The page's own paper: no card, no panel, nothing painted behind. Shapes stand on one pencil line. Only a strip or a track
is a box, of paper pressed in: `SketchFrame` draws it, and the painting is its `child:`.

## Colours

- Main shape: `theme.colors.accent`. Where one of many is chosen, or is today, it alone takes the accent and the others
  are `theme.colors.pencil`.
- A second kind: `theme.colors.info`, hatched the other way. A third: `theme.colors.success`, hatched upright.
- Empty part: bare paper; in a box `theme.colors.sunk`.
- Chosen: hatched twice, crosswise. Now: a needle in `theme.colors.text` with a dot in `theme.colors.pencil`.
- Good: `theme.colors.success`. Late or low: `theme.colors.warning`. Bad: `theme.colors.danger`.
- Grid: `theme.colors.hairline`. Axis and marks: `theme.colors.pencil`.
- Words: `theme.colors.text` for figures, `theme.colors.textMuted` for the rest.

## Line, ends, corners, fill

Every line is the pencil's, from a fixed seed, so it is the same in every frame. These two draw all of it:

```dart
/// A line from point to point. Wide: grid 1, mark 1.2, axis 1.4, needle 2,
/// curve 2.2.
void drawn(
  Canvas canvas,
  SketchThemeData theme,
  List<Offset> points,
  Color color,
  double width,
) {
  final path = Path(), hand = SketchRandom(points.first.dx.round());
  final shake = theme.effects.line * (points.length == 2 ? 1.4 : .4);
  for (var i = 1; i < points.length; i++) {
    SketchPencil.stroke(path, hand, points[i - 1], points[i], shake, 0);
  }
  canvas.drawPath(path, _pen(color, width));
}

/// An area hatched by hand: a [box], or any closed [shape]. [under] a curve it
/// is lighter and has no edge.
void hatched(
  Canvas canvas,
  SketchThemeData theme,
  Color color, {
  Rect? box,
  Path? shape,
  bool chosen = false,
  bool under = false,
}) {
  final rect = box ?? shape!.getBounds(), inside = Path();
  final rough = theme.effects.line, hatch = theme.effects.hatch;
  final seed = rect.left.round() + 1;
  final edge = box != null
      ? SketchPencil.box(
          seed,
          rect,
          wobble: 1.5 * rough,
          overshoot: .8 * rough,
          fill: inside,
        )
      : SketchPencil.trace(
          seed,
          shape!,
          wobble: 1.5 * rough,
          over: 0,
          fill: inside,
        );
  final ink = color.withValues(alpha: chosen ? .9 : (under ? .45 : .6));
  canvas
    ..save()
    ..clipPath(inside);
  if (hatch.pattern == SketchHatchPattern.solid) {
    canvas.drawPath(inside, Paint()..color = ink);
  }
  for (final falling in [false, if (chosen) true]) {
    hatch.paint(
      canvas,
      rect,
      seed: seed,
      gap: under ? 8.5 : 6.4,
      width: chosen && !falling ? 1.6 : (under ? 1 : 1.2),
      color: ink,
      falling: falling,
    );
  }
  canvas.restore();
  if (!under) canvas.drawPath(edge, _pen(color, chosen ? 2.2 : 1.6));
}

Paint _pen(Color color, double width) => Paint()
  ..style = PaintingStyle.stroke
  ..strokeCap = StrokeCap.round
  ..strokeJoin = StrokeJoin.round
  ..strokeWidth = width
  ..color = color;
```

- Corners are square, and the strokes cross there by a hair. Bars stand a tenth of their step apart, 56 wide at most.
  Nought is a dash 2 wide, 4 above the axis.
- A point is a ring of radius 3.2, 1.6 wide, with `theme.colors.paper` inside. The chosen one is a disc of 4.5 on one of
  6.5 in `theme.colors.paper`, with a mark down to the axis. `SketchPencil.disc` draws both.
- A dial or a thin ring is a pencil line 1.4 wide, the part reached a line of 3 in the main colour, 4 inside the first,
  with marks 11 long across both. A ring of some width is `hatched`, each piece a `shape`.
- A place that still waits for something has a dashed edge: `SketchPen.dashPath(…, const [7, 5])`.

## Words

- Large figure: `theme.textTheme.display`, by hand, its unit too. On a dial `theme.textTheme.title`.
- Label, above the figure: `theme.textTheme.bodySmall`, muted by itself.
- A scale: `theme.textTheme.bodySmall`, 8 off the drawing. The chosen one's word is `theme.colors.accent`.
- Figures that stand in a row or change have `FontFeature.tabularFigures()`.

## Foreign here

- A ruled line, a true circle, a rounded corner.
- A flat block of colour, a gradient, a shadow. Only dots and a thin meter are flat.
- A dashed grid, or an axis up the side.
- Words on hatching: a bar's value stands above it.
- Words in capitals or at an angle, doodles, arrows.
- More shake than here: the hand is steady.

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
import 'package:sketch_ui/sketch_ui.dart';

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
    final theme = context.sketchTheme, c = theme.colors, type = theme.textTheme;
    final tick = type.bodySmall.copyWith(
      fontFeatures: const [FontFeature.tabularFigures()],
    );
    return Semantics(
      label: semanticLabel,
      excludeSemantics: true,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(label, style: type.bodySmall),
          Text(figure, style: type.display),
          const SizedBox(height: SketchSpacing.medium),
          SketchFrame(
            seed: sketchSeed(label),
            decoration: SketchDecoration(
              fill: c.sunk,
              edge: c.pencil,
              stroke: theme.stroke,
            ),
            child: Transform.flip(
              flipX: Directionality.of(context) == TextDirection.rtl,
              child: CustomPaint(
                size: const Size.fromHeight(40),
                painter: _DayPainter(this, theme),
              ),
            ),
          ),
          const SizedBox(height: SketchSpacing.small),
          ScaleWords({
            for (var h = 6; h <= 22; h += 2) (h - 6) / 16: '$h',
          }, style: tick),
        ],
      ),
    );
  }
}

class _DayPainter extends CustomPainter {
  const _DayPainter(this.day, this.theme);

  final DayStrip day;
  final SketchThemeData theme;

  @override
  void paint(Canvas canvas, Size size) {
    final c = theme.colors;
    double x(double hour) => size.width * (hour - 6) / 16;
    Rect span((double, double) s) =>
        Rect.fromLTRB(x(s.$1), 1, x(s.$2), size.height - 1);
    for (final hours in day.taken) {
      hatched(canvas, theme, c.pencil, box: span(hours));
    }
    hatched(canvas, theme, c.accent, box: span(day.chosen), chosen: true);
    final top = Offset(x(day.now), -6), foot = Offset(top.dx, size.height + 4);
    drawn(canvas, theme, [top, foot], c.text, 2);
    final hub = Rect.fromCircle(center: top, radius: 4);
    final dot = SketchPencil.disc(7, hub, wobble: .5 * theme.effects.line);
    canvas.drawPath(dot, Paint()..color = c.pencil);
  }

  @override
  bool shouldRepaint(_DayPainter old) => old.day != day || old.theme != theme;
}
```
