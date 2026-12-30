# Drawing your own in Brutalism

Paint a widget only when nothing else shows what the screen needs. Take the first of these that does:

1. **A part of brutal_ui.** These already show data: `BrutalLineChart`, `BrutalAreaChart`, `BrutalBarChart`, `BrutalPieChart`, `BrutalScatter`, `BrutalHeatmap`, `BrutalSparkline`, `BrutalGauge`, `BrutalMeter`, `BrutalProgressBar`, `BrutalSpinner`, `BrutalStepProgress`, `BrutalStat`, `BrutalCounter`, `BrutalSoundBars`, `BrutalTimeline`, `BrutalCalendar`, `BrutalSlider`, `BrutalRangeSlider`, `BrutalRulerPicker`, `BrutalDialPicker`.
2. **An arrangement** of parts, words, lines and icons.
3. **A picture or an icon** for what exists in the world: a person, a car, a fish, a house. A package for a subject of
   its own: a map, a barcode.
4. **A painting** for a shape that the app's own figures make: a tide, the plan of a garden, the taken hours of a day. It
   has to look as if it came with brutal_ui, and this page says how.

## What it stands on

The bare page: no panel holds a chart, and nothing is painted behind it. A strip or a track is a `BrutalSurface`, a box
in the rule: 28 high with pieces in it, 16 with one. The painting lies on it.

## Colours

- Main shape: `theme.colors.blue`, in a rule of `theme.ruleColor`.
- A second kind: `theme.colors.pink`. A third: `theme.colors.violet`.
- Empty part: `theme.colors.surface` in the rule. A figure that is missing: `theme.colors.paper`, crossed out in
  `theme.colors.textMuted`.
- How much, cell by cell: five steps of `Color.lerp(theme.colors.surface, theme.colors.blue, …)`, from .2 to 1.
- Chosen: ink, `theme.colors.foreground`.
- Now: `theme.colors.signal`, in the rule.
- Good: `theme.colors.blue`. Late or low: `theme.colors.signal`. Bad: `theme.colors.danger`.
- Grid: `Color.lerp(theme.colors.paper, theme.colors.textMuted, .35)`. Axis: `theme.ruleColor`.
- Words: `theme.colors.foreground` for figures, `theme.colors.textMuted` for the rest.

## Line, ends, corners, fill

All is flat colour in one heavy rule. These three draw it:

```dart
/// A flat block of [color] in the rule: a [box], or any closed [shape].
/// [raised] it stands on the hard shadow. [under] a curve it has no rule.
void block(
  Canvas canvas,
  BrutalThemeData theme,
  Color color, {
  Rect? box,
  Path? shape,
  bool raised = false,
  bool under = false,
}) {
  final path = shape ?? (Path()..addRect(box!)), rule = theme.borderWidth;
  if (raised) {
    final shadow = theme.shadow, dark = theme.shadowColor;
    final cast = path.shift(shadow.offset);
    final heavy = rule > 0 ? rule : BrutalMetrics.borderWidth;
    if (shadow.fill == BrutalShadowFill.solid) {
      canvas.drawPath(cast, Paint()..color = dark);
    } else if (shadow.fill == BrutalShadowFill.outline) {
      canvas.drawPath(cast, _pen(dark, heavy));
    }
    canvas
      ..save()
      ..clipPath(cast);
    final area = cast.getBounds();
    brutalPaintPattern(canvas, area, shadow, dark, ruleWidth: heavy);
    canvas.restore();
  }
  canvas.drawPath(path, Paint()..color = color);
  if (under || rule == 0) return;
  final edge = box == null ? path : (Path()..addRect(box.deflate(rule / 2)));
  canvas.drawPath(edge, _pen(theme.ruleColor, rule));
}

/// A piece of a ring, for [block]. Angles in radians, 0 at three o'clock; the
/// whole ring sweeps 6.283.
Path band(Offset centre, double radius, double from, double sweep) {
  Rect at(double r) => Rect.fromCircle(center: centre, radius: r);
  return Path()
    ..arcTo(at(radius + 10), from, sweep, true)
    ..arcTo(at(radius - 10), from + sweep, -sweep, false)
    ..close();
}

/// A line through [points]. Grid 1 and [dashed], axis and mark
/// theme.borderWidth, curve 3.
void line(
  Canvas canvas,
  List<Offset> points,
  Color color,
  double width, {
  bool dashed = false,
}) {
  final path = Path()..addPolygon(points, false), pen = _pen(color, width);
  if (!dashed) return canvas.drawPath(path, pen);
  for (final run in path.computeMetrics()) {
    for (var at = 0.0; at < run.length; at += 8) {
      canvas.drawPath(run.extractPath(at, at + 4), pen);
    }
  }
}

Paint _pen(Color color, double width) => Paint()
  ..style = PaintingStyle.stroke
  ..strokeWidth = width
  ..color = color;
```

- Corners are square, joins sharp, ends cut off. Pieces that touch share one rule.
- The hard shadow means press. In a drawing only bars, a ring and a grid of cells have it; a strip, a track and an area
  are flat.
- Bars take seven tenths of their step. Nought is a stub 2 high.
- A ring or an arc is 20 thick: a raised `band` of `theme.colors.surface`, and on it one of `theme.colors.blue` from the
  start to the reading. A gauge is 270° of it, open at the foot, with its figure in the middle.
- A line has the colour of its kind and goes straight from point to point: a curve needs a point every few pixels. Over
  an area it is `theme.ruleColor`.
- A point is a square of 10. The one that counts is 16, `theme.colors.signal`, raised, with a rule down to the axis. On
  a ring it sits upright on the band.
- Now on a strip is a block 10 wide, 4 out above and below.
- The axis runs along the foot and up the side where the scale begins.

## Words

- Large figure: `theme.textTheme.headline`, its unit `theme.textTheme.title` in `theme.colors.textMuted`.
- Label, above the figure: `theme.textTheme.caption`, in capitals by `theme.letters(…)`.
- A scale: `theme.textTheme.caption` in `theme.colors.textMuted`, 8 off the drawing.
- Figures have `FontFeature.tabularFigures()`.

## Foreign here

- A round corner, a round end, a round dot.
- A block of colour without its rule, or two that touch without one between them.
- A gradient, a soft shadow, a see-through colour.
- A thin line: only the grid is thinner than the rule.
- A line that bends between its points.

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
import 'package:brutal_ui/brutal_ui.dart';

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
    final theme = BrutalTheme.of(context), type = theme.textTheme;
    final c = theme.colors;
    const tabular = [FontFeature.tabularFigures()];
    return Semantics(
      label: semanticLabel,
      excludeSemantics: true,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        spacing: BrutalSpacing.small,
        children: [
          Text(theme.letters(label), style: type.caption),
          Text(figure, style: type.headline.copyWith(fontFeatures: tabular)),
          Transform.flip(
            flipX: Directionality.of(context) == TextDirection.rtl,
            child: CustomPaint(
              foregroundPainter: _DayPainter(this, theme),
              child: SizedBox(
                height: 28,
                child: BrutalSurface(
                  decoration: BrutalSurfaceDecoration(
                    fill: c.surface,
                    border: theme.ruleColor,
                    foreground: c.foreground,
                  ),
                ),
              ),
            ),
          ),
          ScaleWords(
            {for (var h = 6; h <= 22; h += 2) (h - 6) / 16: '$h'},
            style: type.caption.copyWith(
              color: c.textMuted,
              fontFeatures: tabular,
            ),
          ),
        ],
      ),
    );
  }
}

class _DayPainter extends CustomPainter {
  const _DayPainter(this.day, this.theme);

  final DayStrip day;
  final BrutalThemeData theme;

  @override
  void paint(Canvas canvas, Size size) {
    final c = theme.colors;
    double x(double hour) => size.width * (hour - 6) / 16;
    Rect span((double, double) s) =>
        Rect.fromLTRB(x(s.$1), 0, x(s.$2), size.height);
    for (final hours in day.taken) {
      block(canvas, theme, c.blue, box: span(hours));
    }
    block(canvas, theme, c.foreground, box: span(day.chosen));
    final now = Rect.fromLTRB(-5, -4, 5, size.height + 4);
    block(canvas, theme, c.signal, box: now.translate(x(day.now), 0));
  }

  @override
  bool shouldRepaint(_DayPainter old) => old.day != day || old.theme != theme;
}
```
