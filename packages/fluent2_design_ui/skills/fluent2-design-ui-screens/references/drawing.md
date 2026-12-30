# Drawing your own in Fluent

Paint a widget only when nothing else shows what the screen needs. Take the first of these that does:

1. **A part of fluent2_design_ui.** These already show data: `Fluent2LineChart`, `Fluent2AreaChart`, `Fluent2BarChart`, `Fluent2PieChart`, `Fluent2Scatter`, `Fluent2Heatmap`, `Fluent2Sparkline`, `Fluent2Gauge`, `Fluent2Spinner`, `Fluent2ProgressBar`, `Fluent2StepProgress`, `Fluent2Stat`, `Fluent2Counter`, `Fluent2SoundBars`, `Fluent2Timeline`, `Fluent2Calendar`, `Fluent2Slider`, `Fluent2RangeSlider`, `Fluent2RulerPicker`, `Fluent2DialPicker`.
2. **An arrangement** of parts, words, lines and icons.
3. **A picture or an icon** for what exists in the world: a person, a car, a fish, a house. A package for a subject of
   its own: a map, a barcode.
4. **A painting** for a shape that the app's own figures make: a tide, the plan of a garden, the taken hours of a day. It
   has to look as if it came with fluent2_design_ui, and this page says how.

## What it stands on

The white of a `Fluent2Card` or a `Fluent2ListSection`, which the page brings. No chart has a ground, a frame or a
shadow of its own. That white, `theme.surface`, also shows between two shapes and round a dot.

## Colours

- Main shape: `Fluent2ChartHue.brand.of(theme)`, the app's blue. More or less of it: from
  `Color.lerp(theme.surface, Fluent2ChartHue.brand.of(theme), .12)` up to the full blue.
- Kinds side by side leave the blue out. They are `Fluent2ChartHue.cornflower.of(theme)`,
  `Fluent2ChartHue.pumpkin.of(theme)` and on, in the order of `Fluent2ChartHue.categorical`; what is left over is
  `Fluent2ChartHue.neutral.of(theme)`.
- Empty part, on a track or a ring: `fluent2ProgressTrack(theme)`. A cell without a value:
  `theme.colors.neutralBackground3` with an edge of 1 in `theme.colors.neutralStroke2`.
- Chosen: it keeps its strength, and the others fall to .4 of theirs. Where shades already speak, it has an outline of 2
  in `theme.textPrimary` instead.
- Now: a line in `theme.textPrimary`; across a curve one in `theme.edge`.
- Good: `fluent2ProgressFill(theme, Fluent2ProgressColor.success)`. Late or low:
  `fluent2ProgressFill(theme, Fluent2ProgressColor.warning)`. Bad:
  `fluent2ProgressFill(theme, Fluent2ProgressColor.error)`.
- Grid and axis: `fluent2Step(theme, theme.colors.neutralStroke2)`.
- Words: `theme.textPrimary` for figures, `theme.textSecondary` for names, `theme.textTertiary` for a scale.

## Line, ends, corners, fill

All is flat, and a little soft at its corners. These three draw it:

```dart
/// A line from point to point: a curve is 2 wide, the grid and a mark 1. A ring
/// is one too, 12 wide, with straight [ends].
void drawn(
  Canvas canvas,
  List<Offset> points,
  Color color, {
  double width = 2,
  StrokeCap ends = StrokeCap.round,
}) => canvas.drawPath(
  Path()..addPolygon(points, false),
  Paint()
    ..style = PaintingStyle.stroke
    ..strokeCap = ends
    ..strokeJoin = StrokeJoin.round
    ..strokeWidth = width
    ..color = color,
);

/// An area: a [box] with the theme's small corners, or any closed [shape].
/// [strength] is .4 beside a chosen one and .16 below a curve.
void filled(
  Canvas canvas,
  Fluent2ThemeData theme,
  Color color, {
  Rect? box,
  Path? shape,
  double strength = 1,
}) {
  final corner = Radius.circular(theme.radiusSmall);
  canvas.drawPath(
    shape ?? (Path()..addRRect(RRect.fromRectAndRadius(box!, corner))),
    Paint()..color = color.withValues(alpha: color.a * strength),
  );
}

/// The place that counts on a curve or a ring: a dot ringed in the card's
/// white.
void dotted(Canvas canvas, Fluent2ThemeData theme, Offset at, Color color) =>
    canvas
      ..drawCircle(at, 6, Paint()..color = theme.surface)
      ..drawCircle(at, 4, Paint()..color = color);
```

- A curve has `dotted` at its last point, or at the chosen one, there with a line of 1 in `theme.edge` from the top down
  to nought. The area below a curve ends at nought too.
- The grid is three lines across: the top, the half and nought.
- Bars have `theme.radiusSmall` at all four corners, are .6 of their step wide and at most 24. Nought is a stub 2 high.
- Between cells, and between the parts of a track or a ring, are 2 of white.
- A track is a pill, 8 to 12 high, its parts cut straight. Now on it: a line 2 wide, 4 longer at both ends, with 2 of
  white on each side.
- A ring starts at the top, or is open at its foot for a quarter. It is 12 wide, one of several parts 24. The empty part
  is drawn first, all the way. Now on it: `dotted`.

## Words

- Large figure below its label: `Fluent2Stat(label: …, value: …, framed: false)`. In a ring
  `theme.title3.figuresIn(theme)`, below it `theme.body1.c(theme.textSecondary)`.
- A scale: `theme.caption1.figuresIn(theme).c(theme.textTertiary)`, `theme.spacing.s` below the drawing.
- A bar's value stands `theme.spacing.xs` above it: `theme.caption1.c(theme.textSecondary)`. The chosen one's value and
  name are `theme.caption1Strong.c(theme.textPrimary)`.
- A legend's word: `theme.caption1.c(theme.textSecondary)`, after a round dot of 8.

## Foreign here

- A dashed line, a grid that runs upwards.
- A gradient, a shadow, a hatching. An outline round a coloured shape that is not the chosen one.
- A bar that is round at its top only.
- Large round corners: only a track is a pill.
- Strong words on anything but a figure and the chosen one.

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
import 'dart:ui' show ClipOp;

import 'package:fluent2_design_ui/fluent2_design_parts.dart';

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
    final theme = Fluent2Theme.of(context);
    return Semantics(
      label: semanticLabel,
      excludeSemantics: true,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        spacing: theme.spacing.s,
        children: [
          Fluent2Stat(label: Text(label), value: Text(figure), framed: false),
          Transform.flip(
            flipX: Directionality.of(context) == TextDirection.rtl,
            child: CustomPaint(
              size: const Size.fromHeight(20),
              painter: _DayPainter(this, theme),
            ),
          ),
          ScaleWords({
            for (var h = 6; h <= 22; h += 2) (h - 6) / 16: '$h',
          }, style: theme.caption1.figuresIn(theme).c(theme.textTertiary)),
        ],
      ),
    );
  }
}

class _DayPainter extends CustomPainter {
  const _DayPainter(this.day, this.theme);

  final DayStrip day;
  final Fluent2ThemeData theme;

  @override
  void paint(Canvas canvas, Size size) {
    double x(double hour) => size.width * (hour - 6) / 16;
    final blue = Fluent2ChartHue.brand.of(theme), now = x(day.now);
    final track = Rect.fromLTRB(0, 4, size.width, 16);
    final pill = Path()
      ..addRRect(RRect.fromRectAndRadius(track, const Radius.circular(6)));
    final gap = Rect.fromLTRB(now - 3, 4, now + 3, 16);
    canvas
      ..save()
      ..clipPath(pill)
      ..clipRect(gap, clipOp: ClipOp.difference);
    void part(double from, double to, Color color, [double strength = 1]) {
      if (to <= from) return;
      final box = Rect.fromLTRB(x(from) + 1, 4, x(to) - 1, 16);
      filled(
        canvas,
        theme,
        color,
        shape: Path()..addRect(box),
        strength: strength,
      );
    }

    var free = 5.0; // an hour past both ends, where the pill cuts
    for (final hours in [
      ...day.taken,
      day.chosen,
    ]..sort((a, b) => a.$1.compareTo(b.$1))) {
      part(free, hours.$1, fluent2ProgressTrack(theme));
      part(hours.$1, hours.$2, blue, hours == day.chosen ? 1 : .4);
      free = hours.$2;
    }
    part(free, 23, fluent2ProgressTrack(theme));
    canvas.restore();
    drawn(canvas, [Offset(now, 1), Offset(now, 19)], theme.textPrimary);
  }

  @override
  bool shouldRepaint(_DayPainter old) => old.day != day || old.theme != theme;
}
```
