# Drawing your own in Cyberpunk

Paint a widget only when nothing else shows what the screen needs. Take the first of these that does:

1. **A part of cyberdeck_ui.** These already show data: `CyberdeckLineChart`, `CyberdeckAreaChart`, `CyberdeckBarChart`, `CyberdeckDonutChart`, `CyberdeckScatter`, `CyberdeckHeatmap`, `CyberdeckSparkline`, `CyberdeckGauge`, `CyberdeckMeter`, `CyberdeckProgressBar`, `CyberdeckSpinner`, `CyberdeckStepProgress`, `CyberdeckStat`, `CyberdeckCounter`, `CyberdeckSoundBars`, `CyberdeckTimeline`, `CyberdeckCalendar`, `CyberdeckSlider`, `CyberdeckRangeSlider`, `CyberdeckRulerPicker`, `CyberdeckDialPicker`.
2. **An arrangement** of parts, words, lines and icons.
3. **A picture or an icon** for what exists in the world: a person, a car, a fish, a house. A package for a subject of
   its own: a map, a barcode.
4. **A painting** for a shape that the app's own figures make: a tide, the plan of a garden, the taken hours of a day. It
   has to look as if it came with cyberdeck_ui, and this page says how.

## What it stands on

A strip and a ring are directly on the page, or in the `CyberdeckCard` they belong to. A drawing with axes or cells has a
`panel` with its texts inside.

## Colours

- Main shape: `theme.colors.fill`, its outline `theme.colors.fillEdge`. A curve and `bars` are only
  `theme.colors.fillEdge`: yellow in dark mode, almost black in light mode.
- A second kind: `theme.colors.lineText`. A third: `theme.colors.mark`. No outlines.
- A value for each cell: `Color.lerp(theme.colors.well, theme.colors.fillEdge, …)` from .23 to 1, its
  outline `theme.colors.fillEdge`.
- What is empty: low bars in `theme.colors.rule`. An empty cell or piece of a ring: `theme.colors.well`, its outline
  `theme.colors.rule`.
- Chosen: a `block` in the main colours, the others `theme.colors.textFaint`. Touched, where all are yellow:
  `theme.colors.focus`.
- Now: a line in `theme.colors.mark`.
- Good: `theme.colors.success`. Late or low: `theme.colors.warning`. Bad: `theme.colors.danger`.
- Grid: `theme.colors.rule`. Axes: `theme.colors.edge`.
- Text: `theme.colors.text` for numbers, `theme.colors.textMuted` for the rest.

## Line, ends, corners, fill

Everything is flat with straight cuts. A single thing is a `block`, an amount or a length of time is a row of `bars`:

```dart
/// The panel around a chart with axes and its texts.
Widget panel(CyberdeckThemeData theme, Widget chart) => Container(
  padding: const EdgeInsets.all(CyberdeckSpacing.regular),
  decoration: ShapeDecoration(
    color: theme.colors.surface,
    shape: cyberdeckBorder(theme, RawCorner.medium).copyWith(
      side: BorderSide(color: theme.colors.rule, width: theme.stroke),
    ),
  ),
  child: chart,
);

/// A flat area in any closed [shape], with an [edge] that is [width] wide inside it.
void block(
  Canvas canvas,
  Path shape,
  Color color, {
  Color? edge,
  double width = 1.5,
}) {
  canvas
    ..save()
    ..clipPath(shape)
    ..drawPaint(Paint()..color = color);
  if (edge != null) line(canvas, shape, edge, width: 2 * width);
  canvas.restore();
}

/// Upright bars 6 wide, 2 apart, in any closed [shape].
void bars(Canvas canvas, Path shape, Color color) {
  final box = shape.getBounds(), ink = Paint()..color = color;
  canvas
    ..save()
    ..clipPath(shape);
  for (var x = (box.left / 8).floor() * 8 - 4.0; x < box.right; x += 8) {
    final bar = Rect.fromLTWH(x, box.top, 6, box.height).intersect(box);
    if (bar.width >= 2) canvas.drawRect(bar, ink);
  }
  canvas.restore();
}

/// A curve; an axis is 1.5 wide; a grid is [dashed] and 1 wide.
void line(
  Canvas canvas,
  Path path,
  Color color, {
  double width = 2,
  bool dashed = false,
}) {
  final pen = Paint()
    ..style = PaintingStyle.stroke
    ..strokeWidth = width
    ..color = color;
  if (!dashed) return canvas.drawPath(path, pen);
  for (final part in path.computeMetrics()) {
    for (var at = 0.0; at < part.length; at += 10) {
      canvas.drawPath(part.extractPath(at, at + 6), pen);
    }
  }
}

/// An empty strip: low bars between two ends, with a ruler of [parts] steps below.
void track(Canvas canvas, CyberdeckThemeData theme, Size strip, int parts) {
  final c = theme.colors, wide = strip.width, foot = strip.height;
  final low = Rect.fromLTRB(4, foot * .65, wide - 4, foot);
  bars(canvas, Path()..addRect(low), c.rule);
  if (!theme.effects.rulerTicks) return;
  final base = Rect.fromLTWH(0, foot + 2, wide, 1);
  canvas.drawRect(base, Paint()..color = c.rule);
  final ink = Paint()..color = c.edge.withValues(alpha: .65);
  for (var i = 0; i <= parts; i++) {
    final x = (wide - 1.5) * i / parts, end = i % parts == 0;
    canvas.drawRect(Rect.fromLTWH(x, base.top, 1.5, end ? 4.5 : 3.5), ink);
    if (end) canvas.drawRect(Rect.fromLTWH(x, 0, 1.5, foot), ink);
  }
}
```

- A curve is straight between its points. Below it is a `block` in its colour at alpha .22 without an outline. A point is a
  `paintCyberdeckDiamond` of 3.2, the touched one of 5.
- Axes: at the bottom and at the start. Their free ends and the far corner turn in by 8.
- Columns are .62 of their step wide, 40 at most, 2 apart in a group; zero is 2 high. Cells are 3 apart.
- The line for now is `theme.stroke * 1.5` wide, the diamond at its top 4.
- A ring is 24 `block`s 12 thick, .035 rad apart, coloured up to the value. Their outlines, and that of a cell, are 1 wide.
- A thin ring is 2 wide in `theme.colors.edge`, 4 in `theme.colors.fillEdge` up to the value, and now is a hollow diamond
  of 11 there.
- Shares of a whole are flat pieces 2 apart, with a hole of .56 of the radius.

## Words

- Large number: `theme.textTheme.figure`, with its unit, also in a ring.
- Label, 8 above it: `theme.textTheme.caption`; in a ring, below it: `theme.textTheme.label`. `cyberdeckText` writes both
  in capitals.
- A scale: `theme.textTheme.mono` at 11, 8 below a ruler, 6 from a chart.

## Foreign here

- Round dots, ends or corners, and smooth curves.
- Gradients, shadows, glows.
- A grid of solid lines, or only one axis.
- Something chosen that has only a slightly different colour.
- Diagonal stripes, lines as on an old screen, codes.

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
import 'package:cyberdeck_ui/cyberdeck_parts.dart';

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
    final theme = CyberdeckTheme.of(context), type = theme.textTheme;
    return Semantics(
      label: semanticLabel,
      excludeSemantics: true,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        spacing: CyberdeckSpacing.small,
        children: [
          cyberdeckText(
            context,
            Text(label),
            caps: true,
            style: cyberdeckLabelStyle(context, type.caption),
          ),
          Text(figure, style: type.figure),
          Transform.flip(
            flipX: Directionality.of(context) == TextDirection.rtl,
            child: CustomPaint(
              size: const Size.fromHeight(40),
              painter: _DayPainter(this, theme),
            ),
          ),
          ScaleWords({
            for (var h = 6; h <= 22; h += 2) (h - 6) / 16: '$h',
          }, style: type.mono.apply(fontSizeFactor: 11 / 13.5)),
        ],
      ),
    );
  }
}

class _DayPainter extends CustomPainter {
  const _DayPainter(this.day, this.theme);

  final DayStrip day;
  final CyberdeckThemeData theme;

  @override
  void paint(Canvas canvas, Size size) {
    final c = theme.colors, foot = size.height - 7;
    double x(double hour) => size.width * (hour - 6) / 16;
    Path hours((double, double) span) =>
        Path()..addRect(Rect.fromLTRB(x(span.$1), 0, x(span.$2), foot));
    track(canvas, theme, Size(size.width, foot), 8);
    for (final span in day.taken) {
      bars(canvas, hours(span), c.textFaint);
    }
    block(canvas, hours(day.chosen), c.fill, edge: c.fillEdge);
    final now = Offset(x(day.now), 0);
    final ink = Paint()
      ..color = c.mark
      ..strokeWidth = theme.stroke * 1.5;
    canvas.drawLine(now, now.translate(0, foot), ink);
    paintCyberdeckDiamond(canvas, now, 4, ink);
  }

  @override
  bool shouldRepaint(_DayPainter old) => old.day != day || old.theme != theme;
}
```
