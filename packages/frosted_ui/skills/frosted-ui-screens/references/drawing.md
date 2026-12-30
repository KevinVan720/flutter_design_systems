# Drawing your own in Frosted

Paint a widget only when nothing else shows what the screen needs. Take the first of these that does:

1. **A part of frosted_ui.** These already show data: `FrostedLineChart`, `FrostedAreaChart`, `FrostedBarChart`, `FrostedPieChart`, `FrostedScatter`, `FrostedHeatmap`, `FrostedSparkline`, `FrostedGauge`, `FrostedMeter`, `FrostedLinearProgressIndicator`, `FrostedCircularProgressIndicator`, `FrostedStepProgress`, `FrostedStat`, `FrostedCounter.number`, `FrostedSoundBars`, `FrostedTimeline`, `FrostedCalendar`, `FrostedSlider`, `FrostedRangeSlider`, `FrostedRulerPicker`, `FrostedDialPicker`.
2. **An arrangement** of parts, words, lines and icons.
3. **A picture or an icon** for what exists in the world: a person, a car, a fish, a house. A package for a subject of
   its own: a map, a barcode.
4. **A painting** for a shape that the app's own figures make: a tide, the plan of a garden, the taken hours of a day. It
   has to look as if it came with frosted_ui, and this page says how.

## What it stands on

A pane of glass, `FrostedCard`. The drawing brings its own, as `FrostedStat` does, and stands in no other card.

## Colours

A hue is light of two pastels, `a` and `b`.

- Main shape: `theme.hues.iris`, the look's own. More kinds: `theme.hue(0)`, `theme.hue(1)` and on, one for each. What
  is neither, as time that is taken: `theme.hues.slate`.
- The light runs along a piece that lies, `theme.hues.iris.band`, and across a dot, `theme.hues.iris.dot`. In a cell
  `b` is at the top and `a` at the foot. A curve runs through a spectrum, `theme.charts.line`.
- Empty part: an empty well, `theme.glass.track`.
- Chosen: the main hue in full light. Where all have a hue, the others drop to strength .35.
- How much: five strengths, .3 to 1.
- Now: `theme.colorScheme.paceTick` across a tube, `theme.charts.pace` and a dot in a chart.
- Good: `theme.hues.mint`. Late or low: `theme.hues.apricot`. Bad: `theme.hues.coral`. Each with a word.
- Grid: `theme.charts.grid`; the axis is one of its lines.
- Words: each style brings its colour. A word for now takes `theme.colorScheme.textPrimary`.

## Line, ends, corners, fill

A value is light in a tube of glass: a well in a hairline, light in it, a sheen on that. Import
`package:frosted_ui/frosted_parts.dart` in place of the main library: its pens and paths are the charts' own.

```dart
/// Glass of any closed [shape]: an empty well or, given one, a [light] in it,
/// dimmed to [strength].
void glass(
  Canvas canvas,
  FrostedThemeData theme,
  Path shape, [
  Gradient? light,
  double strength = 1,
]) {
  final box = shape.getBounds(), sheen = theme.sheens.tubeSheen;
  if (light == null) {
    canvas
      ..drawPath(shape, frostedRulePaint(theme.sheens.tubeRing, 2))
      ..drawPath(shape, Paint()..color = theme.glass.track);
    return;
  }
  final shine = LinearGradient(
    begin: Alignment.topCenter,
    end: const Alignment(0, .2),
    colors: [sheen, sheen.withValues(alpha: 0)],
  );
  final pen = Paint()..color = sheen.withValues(alpha: strength);
  for (final part in [light, shine]) {
    canvas.drawPath(shape, pen..shader = part.createShader(box));
  }
}

/// A tube bent to an arc of [circle]: empty, or lit in a [hue].
void bent(
  Canvas canvas,
  FrostedThemeData theme,
  Rect circle,
  double from,
  double sweep, [
  FrostedHue? hue,
]) {
  void arc(double out, Paint pen) =>
      canvas.drawArc(circle.inflate(out), from, sweep, false, pen);
  if (hue == null) {
    arc(0, frostedRulePaint(theme.sheens.tubeRing, 14));
    arc(0, frostedRulePaint(theme.glass.track, 12));
    return;
  }
  final light = LinearGradient(
    begin: Alignment.bottomLeft,
    end: Alignment.topRight,
    colors: [hue.b, hue.a],
  );
  arc(0, frostedRulePaint(hue.a, 12)..shader = light.createShader(circle));
  arc(3, frostedRulePaint(theme.sheens.tubeSheen, 4));
}

/// A line through [points] and its light down to [foot]. Its dot is at the
/// point [now], on dashes, else at its end.
void curve(
  Canvas canvas,
  FrostedThemeData theme,
  List<Offset> points,
  double foot, [
  int? now,
]) {
  final line = frostedMonotonePath(points), charts = theme.charts;
  final box = line.getBounds(), at = points[now ?? points.length - 1];
  final under = Path.from(line)
    ..lineTo(box.right, foot)
    ..lineTo(box.left, foot);
  if (now != null) {
    final rule = frostedPolyline([Offset(at.dx, 0), Offset(at.dx, foot)]);
    final pen = frostedRulePaint(charts.pace, 1.5);
    canvas.drawPath(frostedDashes(rule, const [3, 4]), pen);
  }
  canvas
    ..drawPath(under, frostedAreaPaint(box.top, foot, charts))
    ..drawPath(
      line,
      frostedLinePaint(frostedSpectrum(box.topLeft, box.topRight, charts.line)),
    );
  frostedPaintEndDot(canvas, at, charts);
}

/// Now, across a tube from [top] down: a line in a ring.
void tick(Canvas canvas, FrostedThemeData theme, Offset top, double high) {
  final line = frostedPolyline([top, top.translate(0, high)]);
  canvas
    ..drawPath(line, frostedRulePaint(theme.colorScheme.paceTickRing, 4.5))
    ..drawPath(line, frostedRulePaint(theme.colorScheme.paceTick, 1.5));
}
```

- A tube is a capsule: 16 high below a figure, 40 by itself, 8 or 12 for one share. Pieces in it end square, 1 apart.
- Bars stand in such tubes, as high as the plot, .62 of their step and at most 28 wide. There a hue is one ink,
  `theme.hues.iris.foreground`, in the dark `theme.hues.iris.a`, with the sheen down its middle.
- A cell has corners of `FrostedCorners.r6` and stands 4 from the next.
- An arc is 12 thick with round ends: 270° from the lower left, empty first, then lit from its start. On a dial a white
  knob, 22 across, marks the value. A ring of shares is flat: .28 of its radius thick, each share its hue's `a`, cut 2
  apart.
- Grid: `frostedPaintGrid(canvas, [y], right, theme.charts.grid)`, lines 1 wide, whole, across only.

## Words

- Large figure: `theme.textTheme.displaySmall`, 8 below its label in `theme.textTheme.labelMedium`.
- In an arc: `theme.textTheme.stat`, its label below it.
- A scale: `theme.textTheme.bodySmall`, 8 below the drawing; values stand at its end.

## Foreign here

- A bar, a band or an arc without its well.
- Square ends on a tube, a curve that breaks at its points.
- An outline round a light, a shadow below it, a pattern in it.
- An axis stronger than the grid.
- A needle on an arc.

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
import 'package:frosted_ui/frosted_parts.dart';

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
    final theme = context.frostedTheme, type = theme.textTheme;
    return Semantics(
      label: semanticLabel,
      excludeSemantics: true,
      child: FrostedCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: FrostedSpacing.s8,
          children: [
            Text(label, style: type.labelMedium),
            RawStatValue(
              fit: true,
              child: Text(figure, style: type.displaySmall.tabular),
            ),
            Transform.flip(
              flipX: Directionality.of(context) == TextDirection.rtl,
              child: CustomPaint(
                size: const Size.fromHeight(26),
                painter: _DayPainter(this, theme),
              ),
            ),
            ScaleWords({
              for (var h = 6; h <= 22; h += 2) (h - 6) / 16: '$h',
            }, style: type.bodySmall.tabular),
          ],
        ),
      ),
    );
  }
}

class _DayPainter extends CustomPainter {
  const _DayPainter(this.day, this.theme);

  final DayStrip day;
  final FrostedThemeData theme;

  @override
  void paint(Canvas canvas, Size size) {
    double x(double hour) => size.width * (hour - 6) / 16;
    void lit((double, double) s, FrostedHue hue) {
      final span = Rect.fromLTRB(x(s.$1) + .5, 5, x(s.$2) - .5, 21);
      glass(canvas, theme, Path()..addRect(span), hue.band);
    }

    const end = Radius.circular(8);
    final tube = Path()..addRRect(RRect.fromLTRBR(0, 5, size.width, 21, end));
    glass(canvas, theme, tube);
    canvas
      ..save()
      ..clipPath(tube);
    for (final hours in day.taken) {
      lit(hours, theme.hues.slate);
    }
    lit(day.chosen, theme.hues.iris);
    canvas.restore();
    tick(canvas, theme, Offset(x(day.now), 0), 26);
  }

  @override
  bool shouldRepaint(_DayPainter old) => old.day != day || old.theme != theme;
}
```
