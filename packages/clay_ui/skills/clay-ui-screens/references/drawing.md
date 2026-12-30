# Drawing your own in Claymorphism

Paint a widget only when nothing else shows what the screen needs. Take the first of these that does:

1. **A part of clay_ui.** These already show data: `ClayLineChart`, `ClayAreaChart`, `ClayBarChart`, `ClayPieChart`, `ClayScatter`, `ClayHeatmap`, `ClaySparkline`, `ClayGauge`, `ClayMeter`, `ClayProgressBar`, `ClaySpinner`, `ClayStepProgress`, `ClayStat`, `ClayCounter`, `ClaySoundBars`, `ClayTimeline`, `ClayCalendar`, `ClaySlider`, `ClayRangeSlider`, `ClayRulerPicker`, `ClayDialPicker`.
2. **An arrangement** of parts, words, lines and icons.
3. **A picture or an icon** for what exists in the world: a person, a car, a fish, a house. A package for a subject of
   its own: a map, a barcode.
4. **A painting** for a shape that the app's own figures make: a tide, the plan of a garden, the taken hours of a day. It
   has to look as if it came with clay_ui, and this page says how.

## What it stands on

The bare ground, no card. Clay stands up from it, and what can be filled is a hollow in it. A strip is a
`ClayWell(child: …)`, its pieces 4 in from the edge.

## Colours

- Main shape: `theme.colors.accent`. Where one of many is chosen, it alone takes it, the others are neutral clay:
  `theme.colors.risen`.
- A second kind: `claySeriesColor(theme.colors, 1)`, a third `claySeriesColor(theme.colors, 2)`. A thing's own pastel:
  `theme.colors.tint(…)`.
- Less to more: from `Color.lerp(theme.colors.clay, theme.colors.accent, .12)!` to `theme.colors.accent`.
- Empty part: a hollow, `theme.colors.well`, in a track under 20 high
  `Color.lerp(theme.colors.well, theme.colors.track, .45)!`.
- Now: a peg in `theme.colors.accent`, taller than the strip.
- Good: `theme.colors.success`. Late or low: `claySeriesColor(theme.colors, 4)`. Bad: `theme.colors.danger`.
- Grid and ground line: `const ClayGroove()`, behind the painting.
- Words: `theme.colors.text` for figures, `theme.colors.textSecondary` for the rest, `theme.colors.accentText` for now.

## Line, ends, corners, fill

A mark is a body, lit inside its upper edge, shaded inside its lower one. These draw it:

```dart
/// A box with clay's corners.
Path box(Rect rect, double radius) {
  final path = Path();
  clayAddShape(path, rect, radius);
  return path;
}

/// A piece of clay, [side] thick: any closed [shape]. In a groove it has no
/// shadow.
void raised(
  Canvas canvas,
  ClayThemeData theme,
  Path shape,
  Color color, {
  double? side,
  bool shadow = true,
}) {
  final c = theme.colors, depth = theme.shapeScheme.depth ?? 1;
  final thick = side ?? shape.getBounds().shortestSide;
  if (shadow) {
    clayPaintDrop(
      canvas,
      shape,
      colors: c,
      color: color,
      side: thick,
      depth: depth,
    );
  }
  clayPaintVolume(
    canvas,
    shape,
    colors: c,
    color: color,
    side: thick,
    depth: depth,
  );
}

/// A coil of clay through [points], left to right, and the pale slab under it
/// down to [foot].
void coil(
  Canvas canvas,
  ClayThemeData theme,
  List<Offset> points,
  Color color, {
  double width = 4,
  double? foot,
}) {
  final c = theme.colors, night = c.brightness == Brightness.dark;
  final line = Path()..addPolygon(points, false);
  if (foot != null) {
    final a = points.first, b = points.last;
    final r = math.min(12.0, (foot - math.max(a.dy, b.dy)) / 2);
    final slab = Path.from(line)
      ..lineTo(b.dx, foot - r)
      ..quadraticBezierTo(b.dx, foot, b.dx - r, foot)
      ..lineTo(a.dx + r, foot)
      ..quadraticBezierTo(a.dx, foot, a.dx, foot - r)
      ..close();
    final pale = night
        ? Color.lerp(c.risen, color, .16)!
        : Color.lerp(color, c.clay, .6)!;
    raised(canvas, theme, slab, pale, side: 48, shadow: false);
  }
  void lay(double down, double wide, Color ink, [MaskFilter? soft]) =>
      canvas.drawPath(
        line.shift(Offset(0, down * width)),
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeCap = StrokeCap.round
          ..strokeJoin = StrokeJoin.round
          ..strokeWidth = wide * width
          ..maskFilter = soft
          ..color = ink,
      );
  final shade = c.shadeOf(color), lit = Color.lerp(color, c.light, .55)!;
  final soft = MaskFilter.blur(BlurStyle.normal, .7 * width);
  lay(.7, 1.25, shade.withValues(alpha: .32), soft);
  lay(0, 1, color);
  lay(-.22, .34, lit.withValues(alpha: .6));
  lay(.24, .3, shade.withValues(alpha: night ? .5 : .32));
}
```

- A coil is 4 wide, a small one 2.5. Give a curve a point every few pixels.
- A point that counts is a `raised` ball of radius 7 with a dot of .55 of it in `theme.colors.risen`.
- A hollow is `clayPaintWell(…, …, colors: theme.colors, side: …, color: …)`: canvas, shape, thickness, colour.
- Bars take nine tenths of their step, 56 at most, their corners `clayCornerBetween(theme, 12)`. Cells stand 3 apart,
  their corners a quarter of their side. Turn a plan's corners with `quadraticBezierTo`.
- An arc is 10 wide, without a shadow, in a hollow 14 wide, its empty part. It runs 270 degrees, open below, or all
  round from the top. Its outline:
  `ClaySliceShape(start: …, sweep: …, outerCorner: 5, innerCorner: 5)`, in radians, then `.path(centre, outer, inner)`. Now is a
  ball on it, 28 across, in `theme.colors.knob`.
- The parts of a whole stand 4 apart round a hole of .58: `claySliceShapes(…, outer: …, inner: …)` gives one for each
  value. Their colours: `claySliceColor(theme.colors, i)`.
- Right to left, flip the canvas, rings too: the light turns with it.

## Words

- Large figure: `theme.textTheme.display`, in `RawStatValue(fit: true, child: …)`, which shrinks it to fit.
- Label, above the figure: `theme.textTheme.label`.
- In a ring: `theme.textTheme.headline`, its label below in `theme.textTheme.secondary`.
- A scale: `theme.textTheme.caption`, 8 below the drawing, its figures tabular.

## Foreign here

- A line: round a piece, along an axis, dashed.
- A flat block of colour, a gradient, a streak of gloss.
- A grey shadow, or one that falls sideways.
- A square end or a sharp corner.
- Words on a piece, or in capitals.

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
import 'dart:math' as math;

import 'package:clay_ui/clay_parts.dart';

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
    final theme = ClayTheme.of(context), type = theme.textTheme;
    final tick = type.caption.copyWith(
      fontFeatures: const [FontFeature.tabularFigures()],
    );
    return Semantics(
      label: semanticLabel,
      excludeSemantics: true,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        spacing: ClaySpacing.small,
        children: [
          Text(label, style: type.label),
          RawStatValue(fit: true, child: Text(figure, style: type.display)),
          ClayWell(
            child: Padding(
              padding: const EdgeInsets.all(ClaySpacing.tight),
              child: Transform.flip(
                flipX: Directionality.of(context) == TextDirection.rtl,
                child: CustomPaint(
                  size: const Size.fromHeight(40),
                  painter: _DayPainter(this, theme),
                ),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: ClaySpacing.tight),
            child: ScaleWords({
              for (var h = 6; h <= 22; h += 2) (h - 6) / 16: '$h',
            }, style: tick),
          ),
        ],
      ),
    );
  }
}

class _DayPainter extends CustomPainter {
  const _DayPainter(this.day, this.theme);

  final DayStrip day;
  final ClayThemeData theme;

  @override
  void paint(Canvas canvas, Size size) {
    final c = theme.colors, corners = theme.shapeScheme.corners;
    double x(double hour) => size.width * (hour - 6) / 16;
    Path span((double, double) s) => box(
      Rect.fromLTRB(x(s.$1), 0, x(s.$2), size.height),
      corners.medium - 4,
    );

    for (final hours in day.taken) {
      raised(canvas, theme, span(hours), c.risen);
    }
    raised(canvas, theme, span(day.chosen), c.accent);
    final now = Rect.fromLTRB(x(day.now) - 3, -10, x(day.now) + 3, 44);
    raised(canvas, theme, box(now, 3), c.accent);
  }

  @override
  bool shouldRepaint(_DayPainter old) => old.day != day || old.theme != theme;
}
```
