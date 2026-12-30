# Drawing your own in Hologram

Paint a widget only when nothing else shows what the screen needs. Take the first of these that does:

1. **A part of hologram_ui.** These already show data: `HologramLineChart`, `HologramAreaChart`, `HologramBarChart`, `HologramDonutChart`, `HologramScatterChart`, `HologramHeatmap`, `HologramSparkline`, `HologramGauge`, `HologramMeter`, `HologramProgress`, `HologramSpinner`, `HologramStepProgress`, `HologramStat`, `HologramCounter`, `HologramSoundBars`, `HologramTimeline`, `HologramCalendar`, `HologramSlider`, `HologramRangeSlider`, `HologramRulerPicker`, `HologramDialPicker`.
2. **An arrangement** of parts, words, lines and icons.
3. **A picture or an icon** for what exists in the world: a person, a car, a fish, a house. A package for a subject of
   its own: a map, a barcode.
4. **A painting** for a shape that the app's own figures make: a tide, the plan of a garden, the taken hours of a day. It
   has to look as if it came with hologram_ui, and this page says how.

## What it stands on

The bare page: `HologramApp` lights the room behind it. A drawing that needs a ground of its own is the `child:` of a
`HologramCard`.

## Colours

- Main shape: `theme.colors.light`. Where one of many is chosen, or is today, the others are the same light at .38.
- A second kind: the light turned round the circle,
  `hologramOklch(theme.isDark ? .84 : .47, .1, HologramColors.defaultHue + 115)`, or from your own hue. A third: 115 the
  other way.
- Empty part: an unlit pane. Chosen: a fully lit one. Now: a hot beam.
- Good: `theme.colors.success`. Late or low: `theme.colors.warning`. Bad: `theme.colors.danger`.
- Grid: `theme.colors.rule` at half strength. Axis: a beam 1 wide, lit .6.
- Words: `theme.colors.ink` for figures, `theme.colors.inkMuted` for the rest.

## Line, ends, corners, fill

An area is a pane, brightest at its foot. A line is a beam that glows. Both follow `theme.effects`:

```dart
/// A pane of light in any closed [shape]. [lit]: 1 the chosen one, .38 the
/// others, 0 an empty track. [under] a curve it has no edge.
void pane(
  Canvas canvas,
  HologramThemeData theme,
  Color color,
  Path shape, {
  double lit = 1,
  bool under = false,
}) {
  final effects = theme.effects, dark = theme.isDark, empty = lit == 0;
  final (night, day, share) = under
      ? (.16, .8, .72)
      : (empty ? (.06, .35, .24) : (.45 * lit, .96 * lit, .95));
  final film = dark
      ? night * effects.density * (1 - .35 * math.min(effects.raster, 1))
      : day;
  final row = (dark ? .65 : .18) * effects.raster * film;
  void wash(Rect box, Color tint, List<double> alphas) => canvas.drawPath(
    shape,
    Paint()
      ..shader = LinearGradient(
        begin: Alignment.bottomCenter,
        end: Alignment.topCenter,
        colors: [for (final a in alphas) tint.withValues(alpha: a)],
        tileMode: TileMode.repeated,
      ).createShader(box),
  );
  wash(
    shape.getBounds(),
    dark || share == .95 && theme.colors.inkInLightMode
        ? color
        : _film(color, share),
    [film, (dark ? .6 : .78) * film],
  );
  wash(Rect.fromLTWH(0, 0, 1, effects.pitch), dark ? color : _film(color, 1), [
    0,
    0,
    row,
    row,
    0,
  ]);
  if (under) return;
  beam(canvas, theme, color, shape, width: 1, lit: empty ? .4 : lit);
}

/// A line of light along [path]. [hot], it burns.
void beam(
  Canvas canvas,
  HologramThemeData theme,
  Color color,
  Path path, {
  double width = 1.75,
  double lit = 1,
  bool hot = false,
}) {
  final glow = lit * math.min(theme.effects.bloom, 1.5);
  for (final (tint, alpha, wider) in [
    if (theme.isDark) ...[
      (color, .07 * glow, 5.5 * glow),
      (color, .2 * glow, 2.2),
    ] else ...[
      (_film(color, .42), .55 * glow, (hot ? 7 : 5.5) * glow),
      (_film(color, .6), .85 * lit, hot ? 3.4 : 2.4),
    ],
    (color, lit, 0),
    if (hot && theme.isDark) (_film(color, .5), .85, -.55 * width),
  ]) {
    canvas.drawPath(
      path,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round
        ..strokeWidth = width + wider
        ..color = tint.withValues(alpha: alpha),
    );
  }
}

/// [share] of [color], in white: what fills in light mode.
Color _film(Color color, double share) {
  double mix(double v) => 1 - share * math.max(0, .45 - .75 * v);
  return color.withValues(
    red: mix(color.r),
    green: mix(color.g),
    blue: mix(color.b),
  );
}
```

- A curve is 1.75 wide, straight from point to point. Now is 2.5 and hot, 3 past both sides of a band. The grid is 1.
- Corners are 3 round. Bars are 30 wide at most, panes side by side 3 apart. Nought is a stub 2 high.
- A point is a disc of radius 2.6 in the line's colour, the chosen one a pane on a circle of 4.
- A ring is a band 10 thick between two arcs, cut straight at its ends: an unlit pane all the way, a lit one on it as
  far as reached. Now or a limit is a beam 1.5 wide across it, 3 past both rims. Shares of a whole are 18 thick, 2
  apart.
- What is still to come is dashed: 3.5 on, 3.5 off, 1.5 wide, in `theme.colors.inkMuted`.

## Words

- Large figure: `theme.textTheme.figure`. In a ring: `theme.textTheme.title`, its name below.
- Label, 4 above the figure: `theme.textTheme.secondary`.
- A scale: `theme.textTheme.caption`, 8 off the drawing, with `FontFeature.tabularFigures()`.

## Foreign here

- A blur, a shadow, a second glow.
- A flat block of colour, or light from above.
- A curve smoothed between its points.
- A second axis, a dashed grid, a crosshair.
- Words that glow.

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
import 'package:hologram_ui/hologram_ui.dart';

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
    final theme = HologramTheme.of(context), type = theme.textTheme;
    final tick = type.caption.copyWith(
      fontFeatures: const [FontFeature.tabularFigures()],
    );
    return Semantics(
      label: semanticLabel,
      excludeSemantics: true,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(label, style: type.secondary),
          const SizedBox(height: 4),
          Text(figure, style: type.figure),
          const SizedBox(height: 10),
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
    );
  }
}

class _DayPainter extends CustomPainter {
  const _DayPainter(this.day, this.theme);

  final DayStrip day;
  final HologramThemeData theme;

  @override
  void paint(Canvas canvas, Size size) {
    final light = theme.colors.light, foot = size.height;
    double x(double hour) => size.width * (hour - 6) / 16;
    void hours((double, double) span, double lit) {
      final box = Rect.fromLTRB(x(span.$1), 0, x(span.$2), foot);
      final round = RRect.fromRectAndRadius(box, const Radius.circular(3));
      pane(canvas, theme, light, Path()..addRRect(round), lit: lit);
    }

    hours((6, 22), 0);
    for (final span in day.taken) {
      hours(span, .38);
    }
    hours(day.chosen, 1);
    final ends = [Offset(x(day.now), -3), Offset(x(day.now), foot + 3)];
    final now = Path()..addPolygon(ends, false);
    beam(canvas, theme, light, now, width: 2.5, hot: true);
  }

  @override
  bool shouldRepaint(_DayPainter old) => old.day != day || old.theme != theme;
}
```
