# Drawing your own in Material 3 Expressive

Paint a widget only when nothing else shows what the screen needs. Take the first of these that does:

1. **A part of material_expressive_ui.** These already show data: `ExpressiveLineChart`, `ExpressiveAreaChart`, `ExpressiveBarChart`, `ExpressivePieChart`, `ExpressiveScatterChart`, `ExpressiveHeatmap`, `ExpressiveSparkline`, `ExpressiveGauge`, `ExpressiveMeter`, `ExpressiveLinearProgressIndicator`, `ExpressiveCircularProgressIndicator`, `ExpressiveStepProgress`, `ExpressiveStat`, `ExpressiveCounter`, `ExpressiveSoundBars`, `ExpressiveTimeline`, `ExpressiveCalendar`, `ExpressiveSlider`, `ExpressiveRangeSlider`, `ExpressiveRulerPicker`, `ExpressiveDialPicker`.
2. **An arrangement** of parts, words, lines and icons.
3. **A picture or an icon** for what exists in the world: a person, a car, a fish, a house. A package for a subject of
   its own: a map, a barcode.
4. **A painting** for a shape that the app's own figures make: a tide, the plan of a garden, the taken hours of a day. It
   has to look as if it came with material_expressive_ui, and this page says how.

## What it stands on

The bare page, or the `ExpressiveCard` that the content lies in, with 16 of padding. No plate, no frame.

## Colours

- Main shape: `theme.colors.primary`, as a curve `theme.chartColors.series ?? theme.colors.primary`, the area under it
  `theme.colors.primaryContainer`. Bars and stretches rest in a lighter tone, `atRest` below, so that one can be chosen.
- A second kind: `theme.colors.tertiary`, a third `theme.colors.secondary`, more in
  `expressivePartColors(theme.colors)`.
- Empty part: `theme.colors.secondaryContainer` in a track, `theme.colors.surfaceContainerHighest` in an arc or a cell.
- Chosen, or today: the full `theme.colors.primary`. Now: a handle in it, with bare page on both sides.
- Good: `theme.colors.primary`. Late or low: `theme.colors.tertiary`. Bad: `theme.colors.error`.
- Base line: `theme.colors.outlineVariant`. Grid: `theme.colors.surfaceContainerHighest`. No axis up the side.
- Words: `theme.colors.onSurface` for figures and the chosen one, `theme.colors.onSurfaceVariant` for the rest.

## Line, ends, corners, fill

These draw all of it:

```dart
/// A mark at rest: [color] over the page, at the least strength from 60 % that
/// still stands 3 to 1 off it.
Color atRest(ExpressiveThemeData theme, Color color) {
  final page = theme.colors.surface;
  double light(Color c) => c.computeLuminance() + .05;
  for (var part = .6; part < 1; part += .05) {
    final tone = Color.lerp(page, color, part)!;
    final apart = light(tone) / light(page);
    if (math.max(apart, 1 / apart) >= 3) return tone;
  }
  return color;
}

/// A flat area: a [box], or any closed [shape]. A [gap] clears the drawing
/// round it: then paint between canvas.saveLayer and canvas.restore.
void filled(
  Canvas canvas,
  Color color, {
  Rect? box,
  Path? shape,
  double corner = 16,
  double gap = 0,
}) {
  final round = math.min(corner, (box?.shortestSide ?? 0) / 2);
  final path =
      shape ??
      (Path()..addRRect(RRect.fromRectAndRadius(box!, Radius.circular(round))));
  if (gap > 0) {
    final clear = Paint()..blendMode = BlendMode.clear;
    canvas.drawPath(path, clear);
    clear.style = PaintingStyle.stroke;
    canvas.drawPath(path, clear..strokeWidth = 2 * gap);
  }
  canvas.drawPath(path, Paint()..color = color);
}

/// A line with round ends: a curve 4 wide, the base line and the grid 1. The
/// second kind of a curve is [dashed].
void stroked(
  Canvas canvas,
  Color color,
  List<Offset> points, {
  double width = 4,
  bool dashed = false,
}) {
  final path = Path()..addPolygon(points, false);
  final pen = Paint()
    ..style = PaintingStyle.stroke
    ..strokeCap = StrokeCap.round
    ..strokeJoin = StrokeJoin.round
    ..strokeWidth = width
    ..color = color;
  if (!dashed) return canvas.drawPath(path, pen);
  for (final run in path.computeMetrics()) {
    for (var at = 0.0; at < run.length; at += 14) {
      canvas.drawPath(run.extractPath(at, at + 4), pen);
    }
  }
}
```

- Bars are 48 wide at most and 8 apart, 2 if there are more than 12. Nought is a pill 4 high and half as wide, in
  `theme.colors.outline`.
- Cells are 4 apart, their corner a quarter of the side, 8 at most, their tone one of four steps to the full colour.
  The chosen one is outlined, 2 wide, in `theme.colors.onSurface`.
- A track is 16, 24 or 40 high, its ends rounded by 8, 8 or 12, its parts by 2 and 4 apart. Its handle is 4 wide and
  44, 44 or 52 high, with a gap of 6.
- A point on a curve is a disc of radius 6 with a gap of 2, the second kind's a diamond. None where they come closer
  than 20.
- An arc or a ring is a stroke 12 wide with round ends (`StrokeCap.round`), its empty part as wide, 4 of bare page
  between the ends. A ring of parts is a quarter of its radius wide. Now on it is the handle, out 8 at both sides.
- A plan has round corners, 16 in radius:
  `expressiveCubicsPath(ExpressiveRoundedPolygon.fromVertices(…, rounding: …).cubics)`.
- A goal is a row of dots, 1.5 in radius and 6 apart, in `theme.colors.outline`.

## Words

- Large figure: `theme.type.headlineMedium`, its unit too. In an arc `theme.type.headlineSmallEmphasized`.
- Label, above the figure: `theme.type.labelLarge`. In an arc, below the figure: `theme.type.bodyMedium`.
- A scale: `theme.type.labelSmall`, 8 below. The chosen one's word is `theme.type.labelSmallEmphasized`.
- Figures have `FontFeature.tabularFigures()`.

## Foreign here

- A square bar, a curve thinner than 4 or with square ends.
- An outline round a bar or a part: bare page parts them, and a stronger tone marks the chosen one.
- A gradient, a shadow, a glow. The area under a curve is one flat tone.
- A needle thinner than the handle.
- Words on a bar.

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
import 'package:material_expressive_ui/material_expressive_parts.dart';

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
    final theme = context.expressiveTheme, c = theme.colors, type = theme.type;
    const tabular = [FontFeature.tabularFigures()];
    return Semantics(
      label: semanticLabel,
      excludeSemantics: true,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            label,
            style: type.labelLarge.copyWith(color: c.onSurfaceVariant),
          ),
          const SizedBox(height: ExpressiveSpacing.s4),
          Text(
            figure,
            style: type.headlineMedium.copyWith(
              color: c.onSurface,
              fontFeatures: tabular,
            ),
          ),
          const SizedBox(height: ExpressiveSpacing.s8),
          Transform.flip(
            flipX: Directionality.of(context) == TextDirection.rtl,
            child: CustomPaint(
              size: const Size.fromHeight(52),
              painter: _DayPainter(this, theme),
            ),
          ),
          const SizedBox(height: ExpressiveSpacing.s8),
          ScaleWords(
            {for (var h = 6; h <= 22; h += 2) (h - 6) / 16: '$h'},
            style: type.labelSmall.copyWith(
              color: c.onSurfaceVariant,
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
  final ExpressiveThemeData theme;

  @override
  void paint(Canvas canvas, Size size) {
    final c = theme.colors, rest = atRest(theme, c.primary);
    double x(double hour) => size.width * (hour - 6) / 16;
    Rect span((double, double) s) => Rect.fromLTRB(x(s.$1), 6, x(s.$2), 46);
    canvas.saveLayer(Offset.zero & size, Paint());
    filled(canvas, c.secondaryContainer, box: span((6, 22)), corner: 12);
    for (final hours in day.taken) {
      filled(canvas, rest, box: span(hours), corner: 2, gap: 4);
    }
    filled(canvas, c.primary, box: span(day.chosen), corner: 2, gap: 4);
    final now = Rect.fromLTRB(x(day.now) - 2, 0, x(day.now) + 2, 52);
    filled(canvas, c.primary, box: now, gap: 6);
    canvas.restore();
  }

  @override
  bool shouldRepaint(_DayPainter old) => old.day != day || old.theme != theme;
}
```
