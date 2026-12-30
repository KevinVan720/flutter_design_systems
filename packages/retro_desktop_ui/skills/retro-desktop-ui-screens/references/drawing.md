# Drawing your own in Retro Desktop

Paint a widget only when nothing else shows what the screen needs. Take the first of these that does:

1. **A part of retro_desktop_ui.** These already show data: `RetroDesktopLineChart`, `RetroDesktopAreaChart`, `RetroDesktopBarChart`, `RetroDesktopPieChart`, `RetroDesktopScatterChart`, `RetroDesktopHeatmap`, `RetroDesktopSparkline`, `RetroDesktopGauge`, `RetroDesktopMeter`, `RetroDesktopLinearProgressIndicator`, `RetroDesktopCircularProgressIndicator`, `RetroDesktopStepProgress`, `RetroDesktopStat`, `RetroDesktopCounter`, `RetroDesktopSoundBars`, `RetroDesktopTimeline`, `RetroDesktopCalendar`, `RetroDesktopSlider`, `RetroDesktopRangeSlider`, `RetroDesktopRulerPicker`, `RetroDesktopDialPicker`.
2. **An arrangement** of parts, words, lines and icons.
3. **A picture or an icon** for what exists in the world: a person, a car, a fish, a house. A package for a subject of
   its own: a map, a barcode.
4. **A painting** for a shape that the app's own figures make: a tide, the plan of a garden, the taken hours of a day. It
   has to look as if it came with retro_desktop_ui, and this page says how.

## What it stands on

A `RetroDesktopWell`, the white panel, with `RetroDesktopSpacing.s10` inside it and all the texts in it. It is in a
`RetroDesktopWindow`, as everything on a page is.

## Colours

- Main shape: `theme.colors.chartTones[0]`, solid. A second kind: `theme.colors.chartTones[1]` with the pattern of kind
  1, and so on to 4. No colour comes without its pattern.
- One of many of a kind: with the pattern in `theme.colors.hatch`. Only the chosen one, or today, is striped in
  `theme.colors.highlight` and `theme.colors.highlightDark`.
- How far something is: `theme.colors.highlight`, solid. What is empty: `theme.colors.paper`.
- More or less of one thing: four steps of `Color.lerp(theme.colors.paper, theme.colors.chartTones[0], …)`.
- Now: `theme.colors.highlight` with an outline in `theme.colors.outline`, or in `theme.colors.paper` on a filled shape.
- Good, late, low: no colour, a word in a `RetroDesktopTag` says it. Bad, or below zero:
  `theme.colors.illustration.stop`.
- Grid: `theme.colors.divider`. Axis: `theme.colors.text`. A limit: `theme.colors.textTertiary`.
- Text: `theme.colors.text` for numbers, `theme.colors.textTertiary` for a scale.

## Line, ends, corners, fill

Everything is on whole pixels: the painter is a `RetroDesktopPixelPainter` in a `RetroDesktopPixelPaint` and paints
with the `px` it is given: `px.fill`, `px.frame`, `px.ruleAcross` and `px.ruleDown` make sharp boxes and lines.

```dart
/// A part of a whole or one of several kinds: a box, or any closed [shape], in
/// [color], with the hatch of its [kind], 0 to 4, cut into it.
void filled(
  RetroDesktopPixelGrid px,
  RetroDesktopColors c,
  Color color, {
  Rect? box,
  Path? shape,
  int kind = 0,
}) {
  final r = px.snap(box ?? shape!.getBounds()), tall = r.height;
  final area = shape ?? (Path()..addRect(r)), cut = _line(c.paper, 1);
  px.canvas
    ..save()
    ..clipPath(area)
    ..drawRect(r, Paint()..color = color);
  for (var x = r.left - tall; x < r.right + tall; x += 6) {
    switch (kind) {
      case 1:
        px.canvas.drawLine(Offset(x, r.bottom), Offset(x + tall, r.top), cut);
      case 2:
        px.canvas.drawLine(Offset(x, r.top), Offset(x + tall, r.bottom), cut);
      case 3:
        px.ruleDown(r.top, r.bottom, x, c.paper);
      case 4:
        px.ruleAcross(r.left, r.right, r.top + x - r.left, c.paper);
    }
  }
  px.canvas.restore();
  final empty = color == c.paper;
  if (box == null) {
    px.canvas.drawPath(area, _line(empty ? c.control : c.outline, 1));
  } else {
    empty ? px.frame(r, c.control) : px.bevel(r, c.bevelLight, c.bevelDark);
  }
}

/// One of many of a kind, with a pattern. The [chosen] one is striped.
void hatched(
  RetroDesktopPixelGrid px,
  RetroDesktopColors c,
  Rect box, {
  bool chosen = false,
}) {
  chosen
      ? px.diagonal(box, 6, 3, c.highlight, between: c.highlightDark)
      : px.diagonal(box, 3, 1, c.hatch);
  px.frame(box, chosen ? c.outline : c.text);
}

/// A line through [points]. With a [foot] the area down to there is tinted.
void traced(
  RetroDesktopPixelGrid px,
  RetroDesktopThemeData theme,
  List<Offset> points,
  Color color, {
  double? foot,
}) {
  final share = theme.brightness == Brightness.dark ? .34 : .2;
  if (foot != null) {
    final area = [
      Offset(points.first.dx, foot),
      ...points,
      Offset(points.last.dx, foot),
    ];
    px.canvas.drawPath(
      Path()..addPolygon(area, true),
      Paint()..color = Color.lerp(theme.colors.paper, color, share)!,
    );
  }
  px.canvas.drawPath(
    Path()..addPolygon(points, false),
    _line(color, theme.strokes.heavy),
  );
}

/// Now: a pin 3 wide, or on a curve a square of 8.
void lit(RetroDesktopPixelGrid px, RetroDesktopColors c, Rect box) {
  px.fill(box, c.highlight);
  px.frame(box, c.outline);
}

Paint _line(Color color, double width) => Paint()
  ..style = PaintingStyle.stroke
  ..strokeWidth = width
  ..color = color;
```

- Corners are square, ends cut straight. A curve is `theme.strokes.heavy` wide, every other line 1. Each value on it
  is a square of 4 in its colour.
- Bars are `hatched`, 6 apart, and the axis is drawn after them, across their lower ends. Bars of several kinds are `filled`.
- A grid line is dotted, 1 on and 1 off, a limit dashed, 2 on and 2 off.
- A ring is .42 of its radius thick. Each share is a `filled` `shape` of two arcs, the empty one drawn first. Now is a
  pin across it, 4 longer at both ends.
- On a curve, now is the square, a line of `theme.colors.textTertiary` down the plot behind it.

## Words

- Large number: `theme.textTheme.big`, in the pixel font. Label, above it: `theme.textTheme.caption`.
- In a ring the label is below the number, both in a `FittedBox` inside the hole.
- A scale, and a bar's value above it: `theme.textTheme.mono(12, 16, color: theme.colors.textTertiary)`, 4 off the
  drawing, 8 where a pin reaches out. The chosen one's is `theme.colors.text`.

## Foreign here

- A round end, a rounded corner, a shadow, a gradient.
- A line that curves between two values.
- An area one sees through: its tint covers the grid.
- A green for good, a yellow for late.
- The accent colour on what is neither chosen, nor reached, nor now.
- A drawing directly on the desktop.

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
import 'package:retro_desktop_ui/retro_desktop_parts.dart';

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
    final theme = context.retroDesktopTheme, type = theme.textTheme;
    return Semantics(
      label: semanticLabel,
      excludeSemantics: true,
      child: RetroDesktopWell(
        padding: const EdgeInsets.all(RetroDesktopSpacing.s10),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(label, style: type.caption),
            Text(figure, style: type.big),
            const SizedBox(height: RetroDesktopSpacing.s12),
            Transform.flip(
              flipX: Directionality.of(context) == TextDirection.rtl,
              child: RetroDesktopPixelPaint(
                painter: _DayPainter(this, theme.colors),
                child: const SizedBox(height: 40),
              ),
            ),
            const SizedBox(height: RetroDesktopSpacing.s8),
            ScaleWords({
              for (var h = 6; h <= 22; h += 2) (h - 6) / 16: '$h',
            }, style: type.mono(12, 16, color: theme.colors.textTertiary)),
          ],
        ),
      ),
    );
  }
}

class _DayPainter extends RetroDesktopPixelPainter {
  const _DayPainter(this.day, this.colors);

  final DayStrip day;
  final RetroDesktopColors colors;

  @override
  void paint(RetroDesktopPixelGrid px, Size size) {
    final foot = size.height;
    double x(double hour) => size.width * (hour - 6) / 16;
    Rect span((double, double) s) => Rect.fromLTRB(x(s.$1), 0, x(s.$2), foot);
    for (final hours in day.taken) {
      hatched(px, colors, span(hours));
    }
    hatched(px, colors, span(day.chosen), chosen: true);
    px.ruleAcross(0, size.width, foot - 1, colors.text);
    final now = Offset(x(day.now), foot / 2);
    lit(px, colors, Rect.fromCenter(center: now, width: 3, height: foot + 8));
  }

  @override
  bool shouldRepaint(_DayPainter old) => old.day != day || old.colors != colors;
}
```
