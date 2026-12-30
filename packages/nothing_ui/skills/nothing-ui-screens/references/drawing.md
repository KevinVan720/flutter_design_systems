# Drawing your own in Nothing OS

Paint a widget only when nothing else shows what the screen needs. Take the first of these that does:

1. **A part of nothing_ui.** These already show data: `NothingLineChart`, `NothingAreaChart`, `NothingBarChart`, `NothingDonutChart`, `NothingScatterChart`, `NothingHeatmap`, `NothingSparkline`, `NothingGauge`, `NothingMeter`, `NothingProgressBar`, `NothingSpinner`, `NothingStepProgress`, `NothingStat`, `NothingCounter`, `NothingSoundBars`, `NothingTimeline`, `NothingCalendar`, `NothingSlider`, `NothingRangeSlider`, `NothingRulerPicker`, `NothingDialPicker`.
2. **An arrangement** of parts, words, lines and icons.
3. **A picture or an icon** for what exists in the world: a person, a car, a fish, a house. A package for a subject of
   its own: a map, a barcode.
4. **A painting** for a shape that the app's own figures make: a tide, the plan of a garden, the taken hours of a day. It
   has to look as if it came with nothing_ui, and this page says how.

## What it stands on

`NothingCard(child: …)`: one step off the page, 16 of room inside, no edge, no shadow. The bare page is right too. A
track is no box: its empty places are dots.

## Colours

- Main shape: `theme.colors.ink`.
- A second and a third kind: greys on the way to `theme.colors.inkFaint`, never a hue. The i-th of three is
  `Color.lerp(theme.colors.ink, theme.colors.inkFaint, i / 2)!`.
- Empty part: `theme.colors.dotOff`. In a flat bar
  `theme.colors.ink.withValues(alpha: theme.colors.isDark ? .12 : .18)`.
- Chosen: `theme.colors.accent`, once in a drawing. A chosen bar keeps its ink, and the others go down to
  `.withValues(alpha: .36)`.
- Now: `theme.colors.accent` too. Where the chosen one has it, a dot 4 wide in `theme.colors.danger` below its place, as
  below today in the calendar. A guide in `theme.colors.tick` leads there.
- Good: `theme.colors.ink`. Late or low: `theme.colors.warning`. Bad, or past a limit: `theme.colors.danger`.
- Grid: `theme.colors.line`. Marks of a scale: `theme.colors.tick`, the main ones `theme.colors.ink`.
- Words: `theme.colors.ink` for figures, `theme.colors.inkMuted` for the rest.

## Line, ends, corners, fill

An amount is dots, a course is a line with fine dots below it, a ring is strokes:

```dart
/// Dots in [area], [across] in a row, each in the colour that [of] gives for
/// its middle. Null leaves it out: so they fill a ring, a plan, any path.
void dots(Canvas canvas, Rect area, int across, Color? Function(Offset at) of) {
  final step = area.width / across, paint = Paint();
  final rows = math.max(1, (area.height / step).round());
  for (var i = 0; i < across * rows; i++) {
    final at = area.topLeft + Offset(i % across + .5, i ~/ across + .5) * step;
    if (of(at) case final color?) {
      canvas.drawCircle(at, step / 4, paint..color = color);
    }
  }
}

/// Fine dots in any closed [shape], such as what lies under a curve.
void shaded(Canvas canvas, Path shape, Color color) {
  final box = shape.getBounds();
  final paint = Paint()..color = color.withValues(alpha: .4);
  canvas
    ..save()
    ..clipPath(shape);
  for (var y = box.top + 6; y < box.bottom; y += 6) {
    for (var x = box.left + 3; x < box.right; x += 6) {
      canvas.drawCircle(Offset(x, y), 1, paint);
    }
  }
  canvas.restore();
}

/// A line from point to point. Wide: curve 2, grid, guide and mark 1.
void drawn(Canvas canvas, List<Offset> points, Color color, double width) =>
    canvas.drawPath(
      Path()..addPolygon(points, false),
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round
        ..strokeWidth = width
        ..color = color,
    );
```

- Dots are 4 to 8 wide, half of their step. A bar is one column of them, in an area 16 wide from the base to the top of
  the scale.
- A dot is whole, and as strong as its share: half full is `Color.lerp(theme.colors.dotOff, theme.colors.ink, .5)!`.
- A ring or an arc is no band but strokes, `drawn` from the rim inwards: 60 to a turn, .06 of its width long, 3 wide.
  They are `theme.colors.ink` as far as the value, then `theme.colors.dotOff`. An arc is open below for a quarter turn.
  Now is a disc in `theme.colors.accent` inside them, its radius .05 of the width, .7 of the way from the middle to the
  rim.
- A point on a curve is a disc of radius 6 on one of 8 in `theme.colors.card`, its guide as high as the plot.
- Shares of a whole are flat blocks, 40 high, 2 apart, with corners of 2, at both ends `theme.corners.group`.

## Words

- Large figure: `theme.textTheme.figure`, set in dots, once in a card, its unit too. In a ring
  `theme.textTheme.headline`.
- Label, 16 above the figure: `theme.textTheme.body`.
- A scale: `theme.textTheme.caption`, 8 off the drawing, muted by itself, with `FontFeature.tabularFigures()`.

## Foreign here

- An axis: the base is a line of the grid. Columns of dots have no grid at all.
- A gradient, a shadow, an outline round a shape.
- A colour to tell two kinds apart, or a second thing in the accent.
- A dot cut off at the end of a bar.
- A curve made smooth: lines go straight from value to value.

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
import 'package:nothing_ui/nothing_ui.dart';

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
    final theme = NothingTheme.of(context), type = theme.textTheme;
    final tick = type.caption.copyWith(
      fontFeatures: const [FontFeature.tabularFigures()],
    );
    return Semantics(
      label: semanticLabel,
      excludeSemantics: true,
      child: NothingCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(label, style: type.body),
            const SizedBox(height: 16),
            FittedBox(
              fit: BoxFit.scaleDown,
              alignment: AlignmentDirectional.centerStart,
              child: Text(figure, style: type.figure),
            ),
            const SizedBox(height: 16),
            Transform.flip(
              flipX: Directionality.of(context) == TextDirection.rtl,
              child: CustomPaint(
                size: const Size.fromHeight(40),
                painter: _DayPainter(this, theme),
              ),
            ),
            const SizedBox(height: 8),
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
  const _DayPainter(this.day, this.theme);

  final DayStrip day;
  final NothingThemeData theme;

  @override
  void paint(Canvas canvas, Size size) {
    final c = theme.colors;
    double x(double hour) => size.width * (hour - 6) / 16;
    // As many dots to an hour as are 4 to 8 wide.
    final across = 16 * (size.width / 160).round().clamp(1, 99);
    final half = size.width / across / 2;
    dots(canvas, Offset.zero & size, across, (at) {
      double share((double, double) s) {
        final from = math.max(x(s.$1), at.dx - half);
        return math.max(0, math.min(x(s.$2), at.dx + half) - from) / half / 2;
      }

      final mine = share(day.chosen);
      final others = day.taken.fold(0.0, (sum, s) => sum + share(s));
      final full = mine > others ? c.accent : c.ink;
      return Color.lerp(c.dotOff, full, math.max(mine, others));
    });
    final now = Offset(x(day.now), size.height + 4);
    drawn(canvas, [Offset(now.dx, -4), now], c.tick, 1);
    canvas.drawCircle(now, 2, Paint()..color = c.danger);
  }

  @override
  bool shouldRepaint(_DayPainter old) => old.day != day || old.theme != theme;
}
```
