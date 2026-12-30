# Drawing your own in Art Deco

Paint a widget only when nothing else shows what the screen needs. Take the first of these that does:

1. **A part of lacquer_ui.** These already show data: `LacquerLineChart`, `LacquerAreaChart`, `LacquerBarChart`, `LacquerPieChart`, `LacquerScatterChart`, `LacquerHeatmap`, `LacquerSparkline`, `LacquerGauge`, `LacquerMeter`, `LacquerProgressBar`, `LacquerSpinner`, `LacquerStepProgress`, `LacquerStat`, `LacquerCounter`, `LacquerSoundBars`, `LacquerTimeline`, `LacquerCalendar`, `LacquerSlider`, `LacquerRangeSlider`, `LacquerRulerPicker`, `LacquerDialPicker`.
2. **An arrangement** of parts, words, lines and icons.
3. **A picture or an icon** for what exists in the world: a person, a car, a fish, a house. A package for a subject of
   its own: a map, a barcode.
4. **A painting** for a shape that the app's own figures make: a tide, the plan of a garden, the taken hours of a day. It
   has to look as if it came with lacquer_ui, and this page says how.

## What it stands on

The bare page: no card, no frame. Shapes stand on a double rule of brass. Only a strip or a track is a box:
`theme.colors.sunk` in a hairline of `theme.colors.lineStrong`, 1 clear of what lies in it.

## Colours

- Main shape: `theme.colors.accent`.
- A second kind: `theme.colors.info`. A third: `theme.colors.success`. More: `lacquerSeriesColor(theme.colors, 3)`.
- Empty part: `theme.colors.sunk`.
- Chosen: `theme.colors.lacquer`, the red. Words on it are `theme.colors.onLacquer`. The others keep their colour.
- Now: a hairline with a lozenge, both `theme.colors.metal`.
- Good: `theme.colors.success`. Late or low: `theme.colors.warning`. Bad: `theme.colors.danger`.
- Grid: `theme.colors.line`. Axis, edges and points: `theme.colors.metal`.
- Little to much of one thing: `Color.lerp(theme.colors.sunk, theme.colors.lacquer, …)` in four steps, .34 to 1.
- Words: `theme.colors.text` for figures, `theme.colors.textMuted` for the rest.

## Line, ends, corners, fill

Colour lies in flat blocks; brass is a line on them, round them or under them. These draw all of it:

```dart
import 'dart:math' as math;

/// A line from point to point, ruled and never smoothed. Wide: a curve 2, all
/// else `theme.stroke`.
void strung(Canvas canvas, List<Offset> points, Color color, double width) =>
    canvas.drawPath(
      Path()..addPolygon(points, false),
      _pen(color, width)
        ..strokeJoin = StrokeJoin.round
        ..strokeCap = points.length > 2 ? StrokeCap.round : StrokeCap.butt,
    );

/// The double rule of brass that shapes stand on. Laid last, over their feet.
void ruled(Canvas canvas, LacquerThemeData theme, Offset from, double width) {
  for (final y in [from.dy, from.dy + 2 + theme.stroke]) {
    final ends = [Offset(from.dx, y), Offset(from.dx + width, y)];
    strung(canvas, ends, theme.colors.metal, theme.stroke);
  }
}

/// An area of lacquer: a [box] with a line of brass let into it, or any closed
/// [shape] with one round it. [under] a curve it is a thin wash without brass.
void inlaid(
  Canvas canvas,
  LacquerThemeData theme,
  Color color, {
  Rect? box,
  Path? shape,
  bool under = false,
}) {
  final brass = theme.colors.metal, ground = theme.colors.background;
  final area = shape ?? (Path()..addRect(box!));
  final fill = under ? color.withValues(alpha: .18) : color;
  canvas.drawPath(area, Paint()..color = fill);
  if (under) return;
  if (box == null) {
    canvas
      ..drawPath(area, _pen(ground, 3))
      ..drawPath(area, _pen(brass, theme.stroke));
  } else if (box.shortestSide >= 12) {
    // Brass does not show on brass: there the ground shows through instead.
    final a = color.computeLuminance(), b = brass.computeLuminance();
    final shows = (math.max(a, b) + .05) / (math.min(a, b) + .05) >= 1.6;
    final line = shows
        ? brass.withValues(alpha: .8)
        : ground.withValues(alpha: .45);
    lacquerPaintInlay(canvas, box, line, stroke: theme.stroke);
  }
}

/// A point: a lozenge of brass, or larger in the [chosen] one's own colour.
void lozenge(
  Canvas canvas,
  LacquerThemeData theme,
  Offset at, [
  Color? chosen,
]) {
  final (rim, size) = chosen == null ? (9.0, 7.0) : (13.0, 9.0);
  Path cut(double wide) => lacquerLozengePath(at, Size.square(wide));
  canvas
    ..drawPath(cut(rim), Paint()..color = theme.colors.background)
    ..drawPath(cut(size), Paint()..color = chosen ?? theme.colors.metal);
}

Paint _pen(Color color, double width) => Paint()
  ..style = PaintingStyle.stroke
  ..strokeWidth = width
  ..color = color;
```

- Corners are square. Bars are 56 wide at most, 4 apart in a group, each with a cap of brass 2 high; nought is the cap
  alone.
- Points 18 apart or more have their lozenges. From the chosen one a hairline of brass goes down to the axis. A chosen
  box is `lacquerPaintPlaque`.
- A ring is a band 10 wide with flat ends: `theme.colors.sunk` all the way, on it the part that is reached, a hairline
  of brass along both edges, and `lacquerLozengePath(at, Size.square(17))` where the reading ends or now is. A pie's
  shares are `inlaid` shapes.
- A place that still waits for something has a dashed edge, 6 on and 4 off.

## Words

- Large figure: `theme.textTheme.display`. In a ring `theme.textTheme.figure`.
- Label, above the figure and like it in the middle: `theme.textTheme.secondary` in `theme.colors.textMuted`.
- A scale: the same, 8 below the drawing. The chosen one's word is `theme.colors.text`.
- Figures have `FontFeature.tabularFigures()`.

## Foreign here

- A rounded corner, a round dot, a curve smoothed between its points.
- A glow, a shadow, a gradient: only knobs and progress are polished.
- `theme.colors.metal` as a surface: it is a line, a cap or a lozenge.
- A dashed grid, an upright one, an axis up the side.
- A fan, a zigzag, a stepped corner: ornament belongs to the parts.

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
import 'package:lacquer_ui/lacquer_parts.dart';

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
    final theme = LacquerTheme.of(context), type = theme.textTheme;
    final small = type.secondary.copyWith(
      color: theme.colors.textMuted,
      fontFeatures: const [FontFeature.tabularFigures()],
    );
    return Semantics(
      label: semanticLabel,
      excludeSemantics: true,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(label, textAlign: TextAlign.center, style: small),
          Text(figure, textAlign: TextAlign.center, style: type.display),
          const SizedBox(height: LacquerSpacing.medium),
          Transform.flip(
            flipX: Directionality.of(context) == TextDirection.rtl,
            child: CustomPaint(
              size: const Size.fromHeight(44),
              painter: _DayPainter(this, theme),
            ),
          ),
          const SizedBox(height: LacquerSpacing.small),
          ScaleWords({
            for (var h = 6; h <= 22; h += 2) (h - 6) / 16: '$h',
          }, style: small),
        ],
      ),
    );
  }
}

class _DayPainter extends CustomPainter {
  const _DayPainter(this.day, this.theme);

  final DayStrip day;
  final LacquerThemeData theme;

  @override
  void paint(Canvas canvas, Size size) {
    final c = theme.colors, line = theme.stroke, box = Offset.zero & size;
    double x(double hour) => size.width * (hour - 6) / 16;
    Rect span((double, double) s) =>
        Rect.fromLTRB(x(s.$1), line + 1, x(s.$2), size.height - line - 1);
    canvas
      ..drawRect(box, Paint()..color = c.sunk)
      ..drawRect(box.deflate(line / 2), _pen(c.lineStrong, line));
    for (final hours in day.taken) {
      inlaid(canvas, theme, c.accent, box: span(hours));
    }
    const shape = LacquerTrimShape.pins;
    lacquerPaintPlaque(canvas, span(day.chosen), theme, 1, shape: shape);
    final top = Offset(x(day.now), -6), foot = Offset(top.dx, size.height + 4);
    strung(canvas, [top, foot], c.background, 3);
    strung(canvas, [top, foot], c.metal, line);
    lozenge(canvas, theme, top);
  }

  @override
  bool shouldRepaint(_DayPainter old) => old.day != day || old.theme != theme;
}
```
