# Drawing your own in Civic

Paint a widget only when nothing else shows what the screen needs. Take the first of these that does:

1. **A part of civic_ui.** These already show data: `CivicLineChart`, `CivicAreaChart`, `CivicBarChart`, `CivicPieChart`, `CivicScatter`, `CivicHeatmap`, `CivicSparkline`, `CivicGauge`, `CivicMeter`, `CivicProgressBar`, `CivicSpinner`, `CivicStepIndicator`, `CivicKeyFigure`, `CivicCounter`, `CivicSoundBars`, `CivicTimeline`, `CivicCalendar`, `CivicSlider`, `CivicRangeSlider`, `CivicRulerPicker`, `CivicDialPicker`.
2. **An arrangement** of parts, words, lines and icons.
3. **A picture or an icon** for what exists in the world: a person, a car, a fish, a house. A package for a subject of
   its own: a map, a barcode.
4. **A painting** for a shape that the app's own figures make: a tide, the plan of a garden, the taken hours of a day. It
   has to look as if it came with civic_ui, and this page says how.

## What it stands on

`CivicCard(child: …)`: a plain sheet without an edge or a shadow. A `Column` in it with `CrossAxisAlignment.stretch`
fills its width. The bare page is right too. The drawing itself brings no ground and no frame.

## Colours

- Main shape: `theme.action`.
- A second kind: `theme.textPrimary` with `CivicHatch.diagonal`. A third: `theme.success` with `CivicHatch.horizontal`.
- Empty part: `theme.secondaryFill` under a hairline in `theme.rule`. Above a base line, nothing.
- How much, cell by cell: `Color.lerp(theme.secondaryFill, theme.action, …)`, from .15 to 1.
- Chosen: the shape keeps `theme.action`, the others are `theme.action.withValues(alpha: .3)`. A chosen cell has an edge
  of 4 inside it, in `theme.textPrimary`.
- Now, or a limit: `theme.textPrimary`.
- Good: `theme.success`. Late or low: `theme.textPrimary`. Bad: `theme.danger`.
- Grid: `theme.rule`. Base line: `theme.textPrimary`.
- Words: `theme.textPrimary` for figures, `theme.textSecondary` for the rest.

## Line, ends, corners, fill

All is flat, and square at its ends. These five draw it:

```dart
/// A [box], or any closed [shape], flat in [color]. A second kind is hatched.
void filled(
  Canvas canvas,
  CivicThemeData theme,
  Color color, {
  Rect? box,
  Path? shape,
  CivicHatch hatch = CivicHatch.none,
}) {
  final area = shape ?? (Path()..addRect(box!));
  civicFillHatched(canvas, area, color, hatch, theme.background);
}

/// An empty strip or ring in [shape]. What stands in it is painted by [pieces].
void track(
  Canvas canvas,
  CivicThemeData theme,
  Path shape,
  VoidCallback pieces,
) {
  filled(canvas, theme, theme.secondaryFill, shape: shape);
  canvas
    ..save()
    ..clipPath(shape);
  pieces();
  canvas
    ..restore()
    ..drawPath(shape, _pen(theme.rule, 1));
}

/// A line through [points], 3 wide; a second [kind] is dashed. With a [foot]
/// the ground under it is tinted down to there.
void line(
  Canvas canvas,
  CivicThemeData theme,
  List<Offset> points, {
  int kind = 0,
  double? foot,
}) {
  final look = CivicSeriesLook.of(theme, kind);
  if (foot != null) {
    final last = Offset(points.last.dx, foot);
    final ground = [...points, last, Offset(points.first.dx, foot)];
    final tint = look.color.withValues(alpha: theme.isDark ? .28 : .16);
    filled(canvas, theme, tint, shape: Path()..addPolygon(ground, true));
  }
  final path = Path()..addPolygon(points, false);
  civicStrokeDashed(canvas, path, _pen(look.color, 3), look.dash);
}

/// A straight mark in ink: a base line, now, a limit.
void mark(
  Canvas canvas,
  CivicThemeData theme,
  Offset from,
  Offset to, [
  double width = 2,
]) => canvas.drawLine(from, to, _pen(theme.textPrimary, width));

/// A piece of a ring 14 thick, for [track] and [filled]. Angles in radians, 0
/// at three o'clock; the whole ring sweeps 6.283.
Path band(Offset centre, double radius, double from, double sweep) {
  Rect at(double r) => Rect.fromCircle(center: centre, radius: r);
  return Path()
    ..arcTo(at(radius + 7), from, sweep, true)
    ..arcTo(at(radius - 7), from + sweep, -sweep, false)
    ..close();
}

Paint _pen(Color color, double width) => Paint()
  ..style = PaintingStyle.stroke
  ..strokeJoin = StrokeJoin.round
  ..strokeWidth = width
  ..color = color;
```

- Only a track has corners: `theme.shapeScheme.corners.border(RawCorner.extraSmall)`. It is 10 high, 20 with several
  pieces in it.
- Pieces that touch stay 2 apart: a box is 1 smaller on each side, another shape gets a line of 2 round it in
  `theme.background`.
- Bars take seven tenths of their step. Nought is a stub 2 high. The base line is painted before them.
- A ring or an arc is a `track` round a `band`, and on it the `band` that is reached. An arc is 270°, open at the foot,
  with its figure in the middle and the ends of its scale below.
- Now, or a limit, is a `mark` across a track or a band, 3 out on either side. On a curve it is 1 wide, from the top to
  the base line, and its point is
  `civicMark(canvas, at, 6, CivicMarkShape.circle, color, theme.background)`.
- A line goes straight from point to point, each a `civicMark` of radius 4. A curve is a point every few pixels,
  without marks.
- Grid lines are 1 wide and level.

## Words

- Large figure, with its label above: `CivicKeyFigure(label: …, value: …)`.
- In an arc: `context.civicText.headingL`, and below it the label, `context.civicText.body` in `theme.textSecondary`.
- A scale: `context.civicText.bodySmall`, 8 off the drawing. The value of a bar: the same in `theme.textPrimary`, 4
  above it.
- Figures have `FontFeature.tabularFigures()`.

## Foreign here

- A round end on a bar, a track or an arc.
- A shadow, a glow or a gradient.
- An edge round what is filled: only a track and a chosen cell have one.
- A grey base line.
- Two kinds told apart by their colour alone.
- Yellow: `theme.focus` only shows where the keyboard is.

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
import 'package:civic_ui/civic_parts.dart';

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
    final theme = CivicTheme.of(context);
    final tick = context.civicText.bodySmall.copyWith(
      fontFeatures: const [FontFeature.tabularFigures()],
    );
    return Semantics(
      label: semanticLabel,
      excludeSemantics: true,
      child: CivicCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          children: [
            CivicKeyFigure(label: Text(label), value: Text(figure)),
            const SizedBox(height: CivicSpacing.s16),
            Transform.flip(
              flipX: Directionality.of(context) == TextDirection.rtl,
              child: CustomPaint(
                size: const Size.fromHeight(20),
                painter: _DayPainter(this, theme),
              ),
            ),
            const SizedBox(height: CivicSpacing.s8),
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
  final CivicThemeData theme;

  @override
  void paint(Canvas canvas, Size size) {
    double x(double hour) => size.width * (hour - 6) / 16;
    Rect span((double, double) s) =>
        Rect.fromLTRB(x(s.$1) + 1, 0, x(s.$2) - 1, size.height);
    final corners = theme.shapeScheme.corners.border(RawCorner.extraSmall);
    track(canvas, theme, corners.getOuterPath(Offset.zero & size), () {
      final faded = theme.action.withValues(alpha: .3);
      for (final hours in day.taken) {
        filled(canvas, theme, faded, box: span(hours));
      }
      filled(canvas, theme, theme.action, box: span(day.chosen));
    });
    final now = x(day.now); // 3 out on either side
    mark(canvas, theme, Offset(now, -3), Offset(now, size.height + 3));
  }

  @override
  bool shouldRepaint(_DayPainter old) => old.day != day || old.theme != theme;
}
```
