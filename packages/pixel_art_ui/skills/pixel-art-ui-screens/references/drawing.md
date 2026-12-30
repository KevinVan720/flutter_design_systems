# Drawing your own in Pixel

Paint a widget only when nothing else shows what the screen needs. Take the first of these that does:

1. **A part of pixel_art_ui.** These already show data: `PixelLineChart`, `PixelAreaChart`, `PixelBarChart`, `PixelDonutChart`, `PixelScatterChart`, `PixelHeatmap`, `PixelSparkline`, `PixelGauge`, `PixelMeter`, `PixelProgressBar`, `PixelSpinner`, `PixelStepProgress`, `PixelStat`, `PixelCounter`, `PixelSoundBars`, `PixelTimeline`, `PixelCalendar`, `PixelSlider`, `PixelRangeSlider`, `PixelRulerPicker`, `PixelDialPicker`.
2. **An arrangement** of parts, words, lines and icons.
3. **A picture or an icon** for what exists in the world: a person, a car, a fish, a house. A package for a subject of
   its own: a map, a barcode.
4. **A painting** for a shape that the app's own figures make: a tide, the plan of a garden, the taken hours of a day. It
   has to look as if it came with pixel_art_ui, and this page says how.

## What it stands on

A sunken well with corners of one pixel, `canvas.well(…)`, on the page itself, in no `PixelCard`. The words of its
scales stand in it too, 4 off its edge. A ring, loose cells or a lone line has none.

## Colours

- Main shape: `theme.colors.fill.face`. Where one of many is chosen, or is today, it alone takes the fill and the others
  are `theme.colors.key.shade`. A line or dots with less than 3:1 on their ground take `theme.colors.fill.shade`.
- A second kind: `theme.colors.success.face`, then `theme.colors.warning.face`.
- Empty part: `theme.colors.well.face` in the same outline.
- Under a finger: `theme.colors.focus` in place of its colour.
- Now: dots in `theme.colors.textMuted`, and on them the charts' picked point.
- Good: `theme.colors.success.face`. Late or low: `theme.colors.warning.face`. Bad: `theme.colors.danger.face`.
- Outline: `theme.colors.edge`, for every colour. Grid: `theme.colors.textFaint`. Floor: `theme.colors.textMuted`.
- Words: `theme.colors.text` for figures, `theme.colors.textMuted` for the rest.

## Line, ends, corners, fill

Paint with `PixelPaint`, not `CustomPaint`. Its `minSize:`, its `PixelCanvas` and every size here count pixels of the
art. Other widgets, such as the box of a scale down the side, take `PixelGrid.of(context).art(…)` for as many.

```dart
/// Any closed [shape] in an outline of one pixel. [level] of every 16 pixels
/// in it are filled.
void filled(
  PixelCanvas canvas,
  PixelColors c,
  Path shape,
  Color face, {
  int level = 16,
}) {
  final box = shape.getBounds();
  final on = {
    for (var y = box.top.floor(); y < box.bottom; y++)
      for (var x = box.left.floor(); x < box.right; x++)
        if (shape.contains(Offset(x + .5, y + .5))) (x, y),
  };
  final inside = PixelRuns(canvas.height), edge = PixelRuns(canvas.height);
  for (final (x, y) in on) {
    final near = [(x - 1, y), (x + 1, y), (x, y - 1), (x, y + 1)];
    (near.every(on.contains) ? inside : edge).add(y, x, x + 1);
  }
  for (final (x, y, w, h) in inside.rects()) {
    canvas.dither(x, y, w, h, face, level);
  }
  canvas.runs(edge, c.edge);
}

/// A line in steps, one pixel wide, and dots under it down to a [foot].
void stepped(
  PixelCanvas canvas,
  List<Offset> points,
  Color ink, {
  double foot = 0,
  int level = 5,
}) {
  final tops = <int, int>{};
  for (var i = 1; i < points.length; i++) {
    final x0 = points[i - 1].dx.floor(), y0 = points[i - 1].dy.floor();
    final dx = points[i].dx.floor() - x0, dy = points[i].dy.floor() - y0;
    final steps = math.max(1, math.max(dx.abs(), dy.abs()));
    for (var s = 0; s <= steps; s++) {
      final x = x0 + (dx * s / steps).round();
      final y = y0 + (dy * s / steps).round();
      canvas.rect(x, y, 1, 1, ink);
      tops[x] = math.min(y, tops[x] ?? y);
    }
  }
  tops.forEach((x, y) {
    canvas.dither(x, y + 1, 1, foot.floor() - y - 1, ink, level);
  });
}

/// Now: dots down to the [foot], and on them the charts' picked point.
void marked(PixelCanvas canvas, PixelColors c, Offset at, double foot) {
  final x = at.dx.floor(), y = at.dy.floor();
  for (var dot = 0; dot < foot; dot += 2) {
    canvas.rect(x, dot, 1, 1, c.textMuted);
  }
  canvas
    ..rect(x - 2, y - 2, 5, 5, c.edge)
    ..rect(x - 1, y - 1, 3, 3, c.focus);
}
```

- One weight, 1, for line, outline, floor and grid. The grid is dots, every second pixel:
  `canvas.dots(0, y, canvas.width, ink)`.
- Corners are square. Bars are 12 wide at most, 1 apart in a group. Nought is a stub, 1 high.
- A point is a square of 3 in its line's colour, left out where two are closer than 6.
- A ring is 7 wide and cut straight: a shape of one `arcTo` on and one back, 7 further in. An open one has a gap
  of a quarter at the foot and is filled up to now.
- `level` is 5 under a line, 10 under a second. For a value it goes up by 4.

## Words

- Every word is a `PixelText`. Write it for the `Text` in `ScaleWords` too, or that lands between two pixels.
- Large figure: `theme.textTheme.display` in a `PixelText` with `fit: true`. In a ring `theme.textTheme.label`.
- Label, above the figure, and a scale, 1 below the floor: `theme.textTheme.caption` in `theme.colors.textMuted`.

## Foreign here

- A line 2 wide, a longer dash, a slope or a round without steps, an axis up the side.
- Half see-through colour, a gradient, a shadow. What is paler has fewer dots.
- A band or a drop under a shape, as a key has.
- Words on a shape, or at an angle.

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
import 'dart:math' as math;

import 'package:pixel_art_ui/pixel_art_ui.dart';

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
    final theme = PixelTheme.of(context), c = theme.colors;
    final small = theme.textTheme.caption.copyWith(color: c.textMuted);
    return Semantics(
      label: semanticLabel,
      excludeSemantics: true,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          PixelText(label, style: small),
          const PixelGapY(2),
          PixelText(figure, fit: true, style: theme.textTheme.display),
          const PixelGapY(4),
          PixelPaint(
            painter: (canvas) => canvas.well(
              colors: c,
              effects: theme.relief,
              corner: PixelCorners.small,
            ),
            child: Padding(
              padding: EdgeInsets.all(PixelGrid.of(context).art(4)),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  PixelPaint(
                    minSize: (0, 24),
                    painter: (canvas) => _paint(canvas, c),
                  ),
                  const PixelGapY(1),
                  ScaleWords({
                    for (var h = 6; h <= 22; h += 2) (h - 6) / 16: '$h',
                  }, style: small),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _paint(PixelCanvas canvas, PixelColors c) {
    final wide = canvas.width, foot = canvas.height - 1.0;
    double x(double hour) {
      final at = wide * (hour - 6) / 16;
      return canvas.rtl ? wide - at : at;
    }

    void block((double, double) s, Color face) {
      final box = Rect.fromPoints(Offset(x(s.$1), 6), Offset(x(s.$2), foot));
      filled(canvas, c, Path()..addRect(box), face);
    }

    for (final hours in taken) {
      block(hours, c.key.shade);
    }
    block(chosen, c.fill.face);
    canvas.rect(0, foot.floor(), wide, 1, c.textMuted);
    marked(canvas, c, Offset(x(now), 2), foot);
  }
}
```
