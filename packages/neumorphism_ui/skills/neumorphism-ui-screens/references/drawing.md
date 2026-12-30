# Drawing your own in Neumorphism

Paint a widget only when nothing else shows what the screen needs. Take the first of these that does:

1. **A part of neumorphism_ui.** These already show data: `NeumorphicLineChart`, `NeumorphicAreaChart`, `NeumorphicBarChart`, `NeumorphicPieChart`, `NeumorphicScatterChart`, `NeumorphicHeatmap`, `NeumorphicSparkline`, `NeumorphicGauge`, `NeumorphicMeter`, `NeumorphicLinearProgressIndicator`, `NeumorphicCircularProgressIndicator`, `NeumorphicStepProgress`, `NeumorphicStatTile`, `NeumorphicCounter`, `NeumorphicSoundBars`, `NeumorphicTimeline`, `NeumorphicCalendar`, `NeumorphicSlider`, `NeumorphicRangeSlider`, `NeumorphicRulerPicker`, `NeumorphicKnob`.
2. **An arrangement** of parts, words, lines and icons.
3. **A picture or an icon** for what exists in the world: a person, a car, a fish, a house. A package for a subject of
   its own: a map, a barcode.
4. **A painting** for a shape that the app's own figures make: a tide, the plan of a garden, the taken hours of a day. It
   has to look as if it came with neumorphism_ui, and this page says how.

## What it stands on

A bed pressed into the wall: `NeumorphicWell(child: …)`, 14 round the drawing. It brings corners, light and shade. A
strip or a track is a small one: `NeumorphicWell(small: true, padding: const EdgeInsets.all(4), child: …)`. A dial or a
ring stands straight on the wall, or on a card. Words up the side are in the bed, words along the foot below it.

## Colours

- Main shape: `theme.colors.accentMark`. Where one of many is now, or chosen, it alone takes it, and the others are
  `Color.lerp(theme.colors.barStart, theme.colors.barEnd, .5)!`.
- A second kind: `Color.lerp(theme.colors.accentMark, theme.colors.text, .5)!`, its line dashed 7 and 4. A third:
  `theme.colors.textSecondary`, dashed 2 and 4.
- Empty part: a hollow, in the wall's own colour. Nought is the hollow alone.
- Chosen: it stands twice as high. Now: `theme.colors.accentMark`, a line with a bead, or a knob on the curve.
- Good: `theme.colors.accentMark`, for there is no green. Late or low: `theme.colors.text`. Bad: `theme.colors.danger`.
- Grid: `theme.colors.crease`. Ticks: `theme.colors.quiet`, the long ones `theme.colors.text`.
- Words: `theme.colors.text` for figures, `theme.colors.textTertiary` for the rest, `theme.colors.accentText` for now.

## Line, ends, corners, fill

Ink is flat; only its edge takes light and shade, as strong as the theme has them. These three draw all of it:

```dart
/// A hollow, of any closed [shape].
void pressed(
  Canvas canvas,
  NeumorphicThemeData theme,
  Path shape, {
  double deep = 1.5,
}) => neumorphicPaintPressed(
  canvas,
  shape,
  theme.colors,
  light: (Offset(-deep, -deep), 2.2 * deep),
  lightColor: theme.colors.innerHighlight,
  dark: (Offset(deep, deep), 2.2 * deep),
  elevation: NeumorphicReliefDepth(strength: theme.chartRelief),
);

/// A mark that stands up, of any closed [shape].
void raised(
  Canvas canvas,
  NeumorphicThemeData theme,
  Path shape,
  Color ink, {
  bool chosen = false,
}) {
  final by = chosen ? 2.5 : 1.25;
  neumorphicPaintRaised(
    canvas,
    shape,
    theme.colors,
    light: (Offset(-by, -by), 2.8 * by),
    lightColor: theme.colors.highlight,
    dark: (Offset(by, by), 2.8 * by),
    elevation: NeumorphicReliefDepth(strength: theme.chartRelief),
  );
  canvas.drawPath(shape, neumorphicFillPaint(ink));
}

/// A line through [points], and the area under it down to [foot].
void curve(
  Canvas canvas,
  List<Offset> points,
  Color ink, {
  double width = 2,
  double? foot,
}) {
  final along = [...points]..sort((a, b) => a.dx.compareTo(b.dx));
  final line = neumorphicMonotonePath(along);
  if (foot != null) {
    final under = Path.from(line)
      ..lineTo(along.last.dx, foot)
      ..lineTo(along.first.dx, foot)
      ..close();
    canvas.drawPath(under, neumorphicFillPaint(ink.withValues(alpha: .14)));
  }
  canvas.drawPath(line, neumorphicStrokePaint(ink, width));
}
```

- Ends and joins are round. Grid 1, tick 1.6, long tick 2.6, curve 2.
- A point is a `raised` knob of radius 3.5, the chosen one 5.
- Bars are round at both ends, .62 of their step wide and 24 at most. Each stands in a `pressed` hollow as tall as the
  plot, 4 wider all round.
- An arc for one value lies in a dial, one round `pressed` hollow 5 deep. It is a fifteenth of the dial wide, .41 from
  the centre, round at both ends: `neumorphicDialArc(canvas, at, radius, -135, 135, pen)`. Now is a tick across it, 2.6 wide
  and 15 long, in `theme.colors.text`. The figure stands on `neumorphicPaintDome(…)`, .62 of the dial wide.
- A ring of parts is .15 of its size wide, the parts `raised`, cut straight and 3 apart, all in one `pressed` ring 3
  wider on both sides. From the fourth on, a part is an outline of 1.5.
- A box in a bed has the bed's corner less the gap: `NeumorphicShapes.nested(…, 4)`. A plan's corners:
  `neumorphicRoundedPath(…)`.
- More is a larger mark: four steps from .44 to .85 of a cell's side.
- What is still to come is an outline of 1.5 along `neumorphicDashed(path, 3, 3)`, in `theme.colors.accentMark`.
- From right to left mirror the places, not the canvas: the light turns by itself. A ring still runs clockwise.

## Words

- Large figure: `theme.textTheme.figure`, in `RawStatValue(fit: true, child: …)`, which shrinks it into its room. On a
  dial, or several side by side: `theme.textTheme.value`.
- Label, above the figure: `theme.textTheme.micro`, quiet by itself.
- A scale: `theme.textTheme.micro.tabular`, 8 below the bed, or inside it at the start.
- A bar's value: `theme.textTheme.micro` in `theme.colors.text`, 5 above the bar.

## Foreign here

- An outline round a bed, a bar or a point.
- A bar shaded like a tube.
- A coloured shadow: the shade is the wall's own.
- More said by a deeper tint.
- An upright grid, or an axis line up the side.
- Words on ink, or in capitals.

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
import 'package:neumorphism_ui/neumorphism_parts.dart';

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
    final theme = context.neumorphicTheme, type = theme.textTheme;
    return Semantics(
      label: semanticLabel,
      excludeSemantics: true,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(label, style: type.micro),
          RawStatValue(fit: true, child: Text(figure, style: type.figure)),
          const SizedBox(height: 16),
          NeumorphicWell(
            small: true,
            padding: const EdgeInsets.all(4),
            child: CustomPaint(
              size: const Size.fromHeight(36),
              painter: _DayPainter(this, theme, Directionality.of(context)),
            ),
          ),
          const SizedBox(height: 8),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 4),
            child: ScaleWords({
              for (var h = 6; h <= 22; h += 2) (h - 6) / 16: '$h',
            }, style: type.micro.tabular),
          ),
        ],
      ),
    );
  }
}

class _DayPainter extends CustomPainter {
  const _DayPainter(this.day, this.theme, this.reading);

  final DayStrip day;
  final NeumorphicThemeData theme;
  final TextDirection reading;

  @override
  void paint(Canvas canvas, Size size) {
    final c = theme.colors, corners = theme.shapes;
    double x(double hour) {
      final at = size.width * (hour - 6) / 16;
      return reading == TextDirection.rtl ? size.width - at : at;
    }

    Path span((double, double) s) =>
        NeumorphicShapes.nested(
          corners.corner(corners.control),
          4,
        ).getOuterPath(
          Rect.fromPoints(Offset(x(s.$1), 0), Offset(x(s.$2), size.height)),
        );
    for (final hours in day.taken) {
      raised(canvas, theme, span(hours), Color.lerp(c.barStart, c.barEnd, .5)!);
    }
    raised(canvas, theme, span(day.chosen), c.accentMark, chosen: true);
    final bead = Offset(x(day.now), -8);
    curve(canvas, [bead, Offset(bead.dx, size.height + 4)], c.accentMark);
    neumorphicPaintLed(canvas, bead, 6, c);
  }

  @override
  bool shouldRepaint(_DayPainter old) =>
      old.day != day || old.theme != theme || old.reading != reading;
}
```
