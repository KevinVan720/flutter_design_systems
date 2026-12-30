# Drawing your own in Comic

Paint a widget only when nothing else shows what the screen needs. Take the first of these that does:

1. **A part of comic_ui.** These already show data: `ComicLineChart`, `ComicAreaChart`, `ComicBarChart`, `ComicPieChart`, `ComicScatter`, `ComicHeatmap`, `ComicSparkline`, `ComicGauge`, `ComicMeter`, `ComicLinearProgressIndicator`, `ComicCircularProgressIndicator`, `ComicStepProgress`, `ComicStat`, `ComicCounter`, `ComicSoundBars`, `ComicTimeline`, `ComicCalendar`, `ComicSlider`, `ComicRangeSlider`, `ComicRulerPicker`, `ComicDialPicker`.
2. **An arrangement** of parts, words, lines and icons.
3. **A picture or an icon** for what exists in the world: a person, a car, a fish, a house. A package for a subject of
   its own: a map, a barcode.
4. **A painting** for a shape that the app's own figures make: a tide, the plan of a garden, the taken hours of a day. It
   has to look as if it came with comic_ui, and this page says how.

## What it stands on

The `ComicPanel` of its subject, or the bare page: a drawing brings no ground. A strip is a box of `theme.colors.card`
in the ink line, 54 high.

## Colours

- Main shape: `theme.colors.series.first`. A second kind: `theme.colors.drama`. A third: `theme.colors.shade`.
- In a strip what is done is flat `theme.colors.caption`. Other kinds are dots on the box: `theme.colors.shade`, small,
  then large, then `theme.colors.drama`.
- What fills up, a meter or an arc: `theme.colors.shadeTint` under dots of `theme.colors.shade`.
- Empty part: `theme.colors.card` in a strip, `theme.colors.track` in a meter or an arc.
- Chosen, or the reader's own: `theme.colors.primary`, flat. Now: `theme.colors.caption`, flat.
- Good: `theme.colors.tones.success`. Late or low: `theme.colors.tones.warning`. Bad: `theme.colors.tones.danger`.
- Ink line: `theme.colors.darkModeLine`. Grid: `theme.colors.divider`. Base line: `theme.colors.text`.
- Words: `theme.colors.text` for figures, `theme.colors.textSecondary` for the rest.

## Line, ends, corners, fill

Flat colour or dots, in an ink line. These three draw it:

```dart
/// A [box], or any closed [shape], in the ink line: [flat] colour, [dots] of
/// [size], or both. A bar is [cast]: it stands on the hard shadow. [under] a
/// curve it is dots alone.
void printed(
  Canvas canvas,
  ComicThemeData theme,
  double dpr, {
  Rect? box,
  Path? shape,
  Color? flat,
  Color? dots,
  double size = 1.6,
  bool cast = false,
  bool under = false,
}) {
  final path = shape ?? (Path()..addRect(box!)), c = theme.colors;
  if (cast) {
    final step = theme.print.step(3 * theme.depth, TextDirection.ltr);
    final plate = theme.print.plate ?? c.outline;
    canvas.drawPath(path.shift(step), comicFillPaint(plate));
  }
  if (flat != null) canvas.drawPath(path, comicFillPaint(flat));
  if (dots != null) {
    theme.screen.paintPath(
      canvas,
      path,
      dots,
      dpr: dpr,
      pitch: under ? 5 : 7,
      radius: under ? 1.05 : size,
    );
  }
  if (under) return;
  final rim = theme.borderWidth(), ink = cast ? c.outline : c.darkModeLine;
  final edge = box == null ? path : (Path()..addRect(box.deflate(rim / 2)));
  theme.pen.paintPath(canvas, edge, ink, rim);
}

/// An arc 16 thick, for [printed], round at its ends; [cut], it ends straight.
/// Angles in radians, 0 at three o'clock.
Path band(
  Offset centre,
  double radius,
  double from,
  double sweep, {
  bool cut = false,
}) {
  Rect at(double r) => Rect.fromCircle(center: centre, radius: r);
  Offset on(double angle, double r) =>
      centre + Offset.fromDirection(angle, radius + r);
  const cap = Radius.circular(8);
  final to = from + sweep,
      path = Path()..arcTo(at(radius + 8), from, sweep, true);
  if (!cut) path.arcToPoint(on(to, -8), radius: cap);
  return path
    ..arcTo(at(radius - 8), to, -sweep, false)
    ..arcToPoint(on(from, 8), radius: cap)
    ..close();
}

/// A line through [points]: grid 1, needle 1.5, base line 2, curve 2.5. A
/// curve too pale for the paper lies on ink.
void line(
  Canvas canvas,
  ComicThemeData theme,
  List<Offset> points,
  Color color,
  double width,
) {
  final path = comicPolyPath(points, close: false), c = theme.colors;
  double apart(Color other) => RawPalette.contrastRatio(color, other);
  final pale = width == 2.5 && apart(c.card) < apart(c.text);
  for (final (ink, wide) in [if (pale) (c.text, 5.0), (color, width)]) {
    final pen = comicStrokePaint(ink, wide);
    if (pale) pen.strokeJoin = StrokeJoin.round;
    if (pale) pen.strokeCap = StrokeCap.round;
    canvas.drawPath(path, pen);
  }
}
```

- Corners are square. Pieces that touch share one ink line.
- Bars take six tenths of their step, 44 at most. Nought is a stub 2 high. Their line and shadow are
  `theme.colors.outline`, black in the dark too.
- An arc is 270° of a `band`, open at the foot: all of it in `theme.colors.track`, then the part that is reached, `cut`.
  Its figure stands in the middle. Now on it is a disc of radius 11.
- A curve needs a point every few pixels.
- A point is a square of 6 in the line's colour. The chosen one is 10, on a needle in `theme.colors.textSecondary`.
- Now is a disc of radius 7 on a needle.
- How much, cell by cell: dots of 1, 1.6, 2.2 and 2.8, then flat. Cells stand 4 apart.

## Words

- Large figure: `theme.type.section`, through `comicDisplayFor(…)`; its unit `theme.type.item`.
- Label, above the figure: a `ComicCaption`. In an arc, below it: `theme.type.label` in `theme.colors.textSecondary`.
- A scale: `theme.type.small`, 8 off the drawing.
- Figures are `.tabular`.

## Foreign here

- A gradient, a soft shadow, a see-through colour: what is lighter is dots.
- A colour without its ink line, or two that touch without one between them.
- A round corner or a round end: only an arc's ends and discs are round.
- Balloons, bursts, action lines.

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
import 'package:comic_ui/comic_parts.dart';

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
    final theme = ComicTheme.of(context), type = theme.type;
    return Semantics(
      label: semanticLabel,
      excludeSemantics: true,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          ComicCaption(Text(label), free: true),
          const SizedBox(height: ComicSpace.close),
          Text(figure, style: comicDisplayFor(figure, type.section).tabular),
          const SizedBox(height: ComicSpace.gap),
          Transform.flip(
            flipX: Directionality.of(context) == TextDirection.rtl,
            child: CustomPaint(
              size: const Size.fromHeight(54),
              painter: _DayPainter(
                this,
                theme,
                MediaQuery.devicePixelRatioOf(context),
              ),
            ),
          ),
          const SizedBox(height: ComicSpace.close),
          ScaleWords({
            for (var h = 6; h <= 22; h += 2) (h - 6) / 16: '$h',
          }, style: type.small.tabular),
        ],
      ),
    );
  }
}

class _DayPainter extends CustomPainter {
  const _DayPainter(this.day, this.theme, this.dpr);

  final DayStrip day;
  final ComicThemeData theme;
  final double dpr;

  @override
  void paint(Canvas canvas, Size size) {
    final c = theme.colors;
    double x(double hour) => size.width * (hour - 6) / 16;
    Rect span((double, double) s) =>
        Rect.fromLTRB(x(s.$1), 0, x(s.$2), size.height);
    printed(canvas, theme, dpr, box: Offset.zero & size, flat: c.card);
    for (final hours in day.taken) {
      printed(canvas, theme, dpr, box: span(hours), dots: c.shade);
    }
    printed(canvas, theme, dpr, box: span(day.chosen), flat: c.primary);
    final top = Offset(x(day.now), 0), foot = Offset(top.dx, size.height);
    line(canvas, theme, [top, foot], c.darkModeLine, 1.5);
    final disc = Path()..addOval(Rect.fromCircle(center: top, radius: 7));
    printed(canvas, theme, dpr, shape: disc, flat: c.caption);
  }

  @override
  bool shouldRepaint(_DayPainter old) =>
      old.day != day || old.theme != theme || old.dpr != dpr;
}
```
