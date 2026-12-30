# Drawing your own in Keycap

Paint a widget only when nothing else shows what the screen needs. Take the first of these that does:

1. **A part of keycap_ui.** These already show data: `KeycapLineChart`, `KeycapAreaChart`, `KeycapBarChart`, `KeycapDonutChart`, `KeycapScatterChart`, `KeycapHeatmap`, `KeycapSparkline`, `KeycapGauge`, `KeycapMeter`, `KeycapProgressBar`, `KeycapSpinner`, `KeycapStepProgress`, `KeycapStat`, `KeycapCounter`, `KeycapSoundBars`, `KeycapTimeline`, `KeycapCalendar`, `KeycapSlider`, `KeycapRangeSlider`, `KeycapRulerPicker`, `KeycapDialPicker`.
2. **An arrangement** of parts, words, lines and icons.
3. **A picture or an icon** for what exists in the world: a person, a car, a fish, a house. A package for a subject of
   its own: a map, a barcode.
4. **A painting** for a shape that the app's own figures make: a tide, the plan of a garden, the taken hours of a day. It
   has to look as if it came with keycap_ui, and this page says how.

## What it stands on

A plot lies in a well cut into the case:
`KeycapWell(padding: const EdgeInsets.fromLTRB(12, 12, 12, 8), child: …)`. A strip is a small well of its own, 44 high,
its words on the case above and below:
`KeycapWell(radius: BorderRadius.circular(theme.radius(RawCorner.small)), padding: const EdgeInsets.all(4), child: …)`.

The marks are small keys. On the bare case they would be buttons.

## Colours

A mark has a key's four tones, a line one ink.

- Main shape: `theme.colors.accent`, as a line `theme.colors.accentText`. Where one of many is chosen, or is today, it
  alone takes the accent and the others the second kind.
- A second kind: `keycapSeriesCap(theme.colors, 1, null)`, as a line `keycapSeriesInks(theme.colors)[1]`. A third has
  `2`. Any colour as a key: `keycapSeriesCap(theme.colors, 0, color)`.
- Empty part: the bare well. An empty cell, or the slot of a ring: `theme.colors.wellShade`, flat.
- Chosen: lit from under. Now: a slim key in `theme.colors.accent`.
- Good: `theme.colors.success`. Bad: `theme.colors.dangerText`. Late or low: `theme.colors.text` and a word.
- Grid: `theme.colors.text.withValues(alpha: .12)`, its lowest line the floor. The line at the point read out: `.24`.
- Words: `theme.colors.text` for figures, `theme.colors.textMuted` for the rest.

## Line, ends, corners, fill

These draw all of it:

```dart
/// A key seen from above: a [box], or any closed [shape]. The chosen one is
/// part way down and [lit].
void moulded(
  Canvas canvas,
  KeycapThemeData theme,
  KeycapCapColors cap, {
  Rect? box,
  Path? shape,
  bool lit = false,
}) {
  final bounds = box ?? shape!.getBounds(), side = bounds.shortestSide;
  final walls = side < 12
      ? (side: 1.0, back: .5, front: 2.5)
      : keycapWalls(theme, math.min(36, side));
  final corner = Radius.circular(keycapSmallCorner(theme, side, 1 / 3));
  var foot =
      shape ?? (Path()..addRRect(RRect.fromRectAndRadius(bounds, corner)));
  Path within(Path path, double x, double y) =>
      Path.combine(PathOperation.intersect, path, foot.shift(Offset(x, y)));
  final down = lit ? walls.front * .3 : 0.0;
  foot = within(foot, 0, down);
  final rise = within(foot, 0, down - walls.front);
  var face = within(rise, 0, walls.back);
  face = within(within(face, walls.side, 0), -walls.side, 0);
  final dish = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.center,
    colors: [Color.lerp(cap.top, theme.colors.shadow, .1)!, cap.top],
  ).createShader(face.getBounds());
  if (lit) {
    final light = Paint()..color = keycapSeriesGlow(cap);
    light.maskFilter = const MaskFilter.blur(BlurStyle.normal, 7);
    canvas.drawPath(foot, light);
  }
  canvas
    ..drawPath(foot, Paint()..color = cap.front)
    ..drawPath(rise, Paint()..color = cap.wall)
    ..drawPath(face, Paint()..shader = dish);
  if (bounds.longestSide > 20) {
    canvas.drawPath(foot, _pen(theme.colors.edge, 1));
  }
}

/// A line in [ink]: a curve 2 wide, the grid 1, with a flat wash down to
/// [floor].
void printed(
  Canvas canvas,
  Color ink,
  List<Offset> points, {
  double width = 2,
  double? floor,
}) {
  if (floor != null) {
    final feet = [points.last, points.first].map((p) => Offset(p.dx, floor));
    final wash = Path()..addPolygon([...points, ...feet], true);
    canvas.drawPath(wash, Paint()..color = ink.withValues(alpha: .16));
  }
  canvas.drawPath(Path()..addPolygon(points, false), _pen(ink, width));
}

Paint _pen(Color color, double width) => Paint()
  ..style = PaintingStyle.stroke
  ..strokeCap = StrokeCap.round
  ..strokeJoin = StrokeJoin.round
  ..strokeWidth = width
  ..color = color;
```

- Bars are .72 of their step less 4, 60 wide at most. Cells, and keys laid end to end, are 2 apart. Nought is a dent 3
  high in `theme.colors.edge`.
- A point on a line is a key in the line's ink, 8 wide and 10 high, the one read out 12 and 14 and lit. A point alone is
  12 square, of the second kind 12 round.
- Now is a slim key 8 wide that stands out 2 at both ends, on a ring a round one of radius 10.
- A ring is a slot 16 wide. A part of it is two strokes with straight ends, 16 wide in `theme.colors.accent.front` and
  11 in `theme.colors.accent.top`, .06 radians from the next.
- A reading on an arc is a row of 21 upright keys, 12 square, those not reached flat in `theme.colors.wellShade`.
- A printed scale: ticks 2 wide and 18 long in `theme.colors.text`, between them 1 and 10 in `theme.colors.textMuted`.

## Words

- Large figure: `theme.textTheme.display` with `FontFeature.tabularFigures()`, a unit given apart
  `theme.textTheme.heading`, muted. In a ring `theme.textTheme.heading`, its unit too.
- Label, above the figure: `theme.textTheme.legend` in capitals, `keycapCaps(Text(…))`. In a ring, below the figure:
  `theme.textTheme.secondary`.
- A scale: `theme.textTheme.figure`, 4 below the well, or inside at its foot.

## Foreign here

- A flat block, but for an empty place and the wash under a curve.
- An outline round the chosen one.
- A wash that fades, a dashed line, an axis up the side.
- Dots on a line, a needle or a hairline for now.
- Words on a key.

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
import 'package:keycap_ui/keycap_parts.dart';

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
    final theme = KeycapTheme.of(context), type = theme.textTheme;
    return Semantics(
      label: semanticLabel,
      excludeSemantics: true,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          keycapCaps(Text(label, style: type.legend)),
          const SizedBox(height: KeycapSpacing.tight),
          Text(
            figure,
            style: type.display.copyWith(
              fontFeatures: const [FontFeature.tabularFigures()],
            ),
          ),
          const SizedBox(height: KeycapSpacing.small),
          KeycapWell(
            radius: BorderRadius.circular(theme.radius(RawCorner.small)),
            padding: const EdgeInsets.all(KeycapSpacing.tight),
            child: Transform.flip(
              flipX: Directionality.of(context) == TextDirection.rtl,
              child: CustomPaint(
                size: const Size.fromHeight(36),
                painter: _DayPainter(this, theme),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(KeycapSpacing.tight),
            child: ScaleWords({
              for (var h = 6; h <= 22; h += 2) (h - 6) / 16: '$h',
            }, style: type.figure),
          ),
        ],
      ),
    );
  }
}

class _DayPainter extends CustomPainter {
  const _DayPainter(this.day, this.theme);

  final DayStrip day;
  final KeycapThemeData theme;

  @override
  void paint(Canvas canvas, Size size) {
    final c = theme.colors, plain = keycapSeriesCap(c, 1, null);
    double x(double hour) => size.width * (hour - 6) / 16;
    Rect span((double, double) s) =>
        Rect.fromLTRB(x(s.$1), 0, x(s.$2) - 2, size.height);
    for (final hours in day.taken) {
      moulded(canvas, theme, plain, box: span(hours));
    }
    moulded(canvas, theme, c.accent, box: span(day.chosen), lit: true);
    final now = Rect.fromLTWH(x(day.now) - 4, -2, 8, size.height + 4);
    moulded(canvas, theme, c.accent, box: now);
  }

  @override
  bool shouldRepaint(_DayPainter old) => old.day != day || old.theme != theme;
}
```
