# Drawing your own in Adobe Spectrum

Paint a widget only when nothing else shows what the screen needs. Take the first of these that does:

1. **A part of spectrum_ui.** These already show data: `SpectrumLineChart`, `SpectrumAreaChart`, `SpectrumBarChart`, `SpectrumDonutChart`, `SpectrumScatterChart`, `SpectrumHeatmap`, `SpectrumSparkline`, `SpectrumGauge`, `SpectrumMeter`, `SpectrumProgressBar`, `SpectrumProgressCircle`, `SpectrumStepProgress`, `SpectrumStat`, `SpectrumCounter`, `SpectrumSoundBars`, `SpectrumTimeline`, `SpectrumCalendar`, `SpectrumSlider`, `SpectrumRangeSlider`, `SpectrumRulerPicker`, `SpectrumDialPicker`.
2. **An arrangement** of parts, words, lines and icons.
3. **A picture or an icon** for what exists in the world: a person, a car, a fish, a house. A package for a subject of
   its own: a map, a barcode.
4. **A painting** for a shape that the app's own figures make: a tide, the plan of a garden, the taken hours of a day. It
   has to look as if it came with spectrum_ui, and this page says how.

## What it stands on

`SpectrumCard(variant: SpectrumCardVariant.secondary, size: SpectrumSize.l, child: …)`: a quiet panel with 20 of room
inside and its own soft shadow. The bare page is right too. The plot gets no ground and no frame.

## Colours

- Main shape: `theme.colors.palette[SpectrumHue.indigo][1100]`, the first colour of every chart. A theme can change it:
  `theme.chartStyle?.backgroundColor?.resolve(const {})`.
- A second kind: `theme.colors.palette[SpectrumHue.magenta][900]`. A third:
  `theme.colors.palette[SpectrumHue.orange][700]`.
- One amount on a track, a ring or an arc: `SpectrumTone.informative.mark(theme.colors)`.
- Empty part: a track, a ring or an arc is `theme.colors.gray[300]`. On a base line nothing is painted.
- Chosen: it keeps its colour, and all others of its kind go down to `.withValues(alpha: .2)`. A chosen cell has an edge
  of 2 in `theme.colors.heading` instead.
- Now: a line in `theme.colors.gray[800]`. A hand the finger moves: `theme.colors.accent[900]`.
- Good: `SpectrumTone.positive.mark(theme.colors)`. Late or low: `SpectrumTone.notice.mark(theme.colors)`. Bad:
  `SpectrumTone.negative.mark(theme.colors)`.
- Grid and base: `theme.colors.gray[300]`. Marks of a scale: `theme.colors.gray[400]`, the main ones
  `theme.colors.subdued`.
- Words: `theme.colors.heading` for the large figure, `theme.colors.subdued` for the rest.

## Line, ends, corners, fill

Flat fills and thin lines. These three draw all of it:

```dart
/// A flat area: a [box], square at the foot when it is [standing] on the base,
/// or any closed [shape]. [under] a line that is alone, it runs out downwards.
void filled(
  Canvas canvas,
  Color color, {
  Rect? box,
  Path? shape,
  bool standing = false,
  bool under = false,
}) {
  const free = Radius.circular(4);
  final foot = standing ? Radius.zero : free;
  final area =
      shape ??
      (Path()..addRRect(
        RRect.fromRectAndCorners(
          box!,
          topLeft: free,
          topRight: free,
          bottomLeft: foot,
          bottomRight: foot,
        ),
      ));
  final paint = Paint()..color = color;
  if (under) {
    paint.shader = LinearGradient(
      begin: Alignment.topCenter,
      end: Alignment.bottomCenter,
      colors: [color.withValues(alpha: .2), color.withValues(alpha: 0)],
    ).createShader(area.getBounds());
  }
  canvas.drawPath(area, paint);
}

/// A line from point to point. Wide: grid, base, mark and now 1, curve 1.5,
/// and 2 in a drawing from 400 wide.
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

/// A ring inside [box], or the part of it [from] here [to] there, in turns
/// from the top. Its ends are round, those of a [share] flat.
void ringed(
  Canvas canvas,
  Rect box,
  Color color,
  double width, {
  double from = 0,
  double to = 1,
  bool share = false,
}) => canvas.drawArc(
  box.deflate(width / 2),
  (from - .25) * 2 * math.pi,
  (to - from) * 2 * math.pi,
  false,
  Paint()
    ..style = PaintingStyle.stroke
    ..strokeCap = share ? StrokeCap.butt : StrokeCap.round
    ..strokeWidth = width
    ..color = color,
);
```

- Corners are 4: a bar has them at its free end, a cell all round. A bar takes .6 of its step, a cell is 28 high.
- What touches stays 2 apart, and the ground shows between.
- An area without a line on it is its colour at `.withValues(alpha: .8)`.
- A track is `6 * theme.textTheme.scale.factor` high, twice that with several parts in it. It has round ends, and so has
  one amount on it.
- An arc is open below for a quarter turn, 8 thick under 120 wide, 12 under 200, then 16. The amount lies on the empty
  part. A ring of shares is 20 thick at 180 across.
- A place on an arc is marked by a cut of 2 right through it, as the limits of a gauge are: a line in
  `theme.colors.layer1` on the card, else in `theme.colors.base`.
- A picked point on a line: a ring of radius 3, 2 wide, in the line's colour, `theme.colors.base` inside. Behind it
  now's line runs from the top to the base.
- Marks are 10 high, the main ones 20. A hand is 3 wide and 32 high.

## Words

- Large figure below its label: `SpectrumStat(label: …, value: …)`. By hand `theme.textTheme.heading.l`, and 3 above it
  the label, `theme.textTheme.ui.s`.
- In a ring: `theme.textTheme.title.l`, in `theme.colors.body`.
- A scale: `theme.textTheme.ui.xs`, 8 off the drawing, with `FontFeature.tabularFigures()`.

## Foreign here

- An outline round a bar, a share or an arc.
- A gradient on a shape, a shadow, a glow. Hatching or dashes.
- A line at every hour or day: the grid stands at values only.
- A base line darker than the grid, or small strokes on it.
- A new colour for the chosen one.
- A curve made smooth.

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
import 'package:spectrum_ui/spectrum_ui.dart';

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
    final theme = SpectrumTheme.of(context);
    final tick = theme.textTheme.ui.xs.copyWith(
      color: theme.colors.subdued,
      fontFeatures: const [FontFeature.tabularFigures()],
    );
    return Semantics(
      label: semanticLabel,
      excludeSemantics: true,
      child: SpectrumCard(
        variant: SpectrumCardVariant.secondary,
        size: SpectrumSize.l,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            SpectrumStat(label: label, value: figure),
            const SizedBox(height: 12),
            Transform.flip(
              flipX: Directionality.of(context) == TextDirection.rtl,
              child: CustomPaint(
                size: const Size.fromHeight(28),
                painter: _DayPainter(this, theme.colors),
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
  const _DayPainter(this.day, this.c);

  final DayStrip day;
  final SpectrumColors c;

  @override
  void paint(Canvas canvas, Size size) {
    final foot = size.height;
    double x(double hour) => size.width * (hour - 6) / 16;
    void block((double, double) s, Color color) {
      final box = Rect.fromLTRB(x(s.$1) + 1, 0, x(s.$2) - 1, foot);
      filled(canvas, color, box: box, standing: true);
    }

    void line(Offset from, Offset to, Color color) =>
        drawn(canvas, [from, to], color, 1);
    final main = c.palette[SpectrumHue.indigo][1100];
    for (final hours in day.taken) {
      block(hours, main.withValues(alpha: .2));
    }
    block(day.chosen, main);
    line(Offset(0, foot), Offset(size.width, foot), c.gray[300]);
    line(Offset(x(day.now), -4), Offset(x(day.now), foot), c.gray[800]);
  }

  @override
  bool shouldRepaint(_DayPainter old) => old.day != day || old.c != c;
}
```
