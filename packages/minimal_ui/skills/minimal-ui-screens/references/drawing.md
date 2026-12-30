# Drawing your own in Minimal

Paint a widget only when nothing else shows what the screen needs. Take the first of these that does:

1. **A part of minimal_ui.** These already show data: `MinimalLineChart`, `MinimalAreaChart`, `MinimalBarChart`, `MinimalPieChart`, `MinimalScatterChart`, `MinimalHeatmap.grid`, `MinimalSparkline`, `MinimalGauge`, `MinimalMeter`, `MinimalLinearProgressIndicator`, `MinimalCircularProgressIndicator`, `MinimalStepProgress`, `MinimalStat`, `MinimalCounter`, `MinimalSoundBars`, `MinimalTimeline`, `MinimalCalendar`, `MinimalSlider`, `MinimalRangeSlider`, `MinimalRulerPicker`, `MinimalDialPicker`.
2. **An arrangement** of parts, words, lines and icons.
3. **A picture or an icon** for what exists in the world: a person, a car, a fish, a house. A package for a subject of
   its own: a map, a barcode.
4. **A painting** for a shape that the app's own figures make: a tide, the plan of a garden, the taken hours of a day. It
   has to look as if it came with minimal_ui, and this page says how.

## What it stands on

The page: no card, no panel, no frame around the plot. Its base is one thin line. Only an amount of a whole has a track, a
slim bar in the grey of that line.

## Colours

- Main shape: `minimalChartPalette(theme).first`, the text's colour, softer in dark mode. No accent
  colour: `theme.colors.primary` is for what can be pressed or dragged.
- A second and a third kind: `minimalChartPalette(theme)[1]` and `minimalChartPalette(theme)[2]`, greys too.
- Chosen: `theme.colors.foreground`, and all others beside it `theme.colors.textTertiary`. Where nothing is chosen, the
  highest one stands out like that.
- Empty part: `theme.colors.border`. An empty cell in dark mode: `theme.colors.borderStrong`.
- Now: a needle in `theme.colors.foreground`. On a cell it is a border 1.5 wide, inside the edge.
- Good: `theme.colors.success`. Late or low: `theme.colors.warning`. Bad: `theme.colors.destructive`. As text they are
  `theme.colors.successText`, `theme.colors.warningText` and `theme.colors.destructiveText`.
- Grid and base: `theme.colors.border`. Marks of a scale: `theme.colors.borderStrong`, the numbered ones
  `theme.colors.mutedForeground`. A guide: `theme.colors.textTertiary`.
- Text: `theme.colors.foreground` for numbers, `theme.colors.mutedForeground` for the rest.

## Line, ends, corners, fill

Flat areas and thin lines. These three draw all of it:

```dart
/// A flat area: a [box] with the theme's corners, square at the bottom when it
/// is [standing] on the base, or any closed [shape]. [under] a curve: a tint.
void filled(
  Canvas canvas,
  MinimalThemeData theme,
  Color color, {
  Rect? box,
  Path? shape,
  bool standing = false,
  bool under = false,
}) {
  final top = Radius.circular(theme.smallRadius / 2);
  final foot = standing ? Radius.zero : top;
  final area =
      shape ??
      (Path()..addRRect(
        RRect.fromRectAndCorners(
          box!,
          topLeft: top,
          topRight: top,
          bottomLeft: foot,
          bottomRight: foot,
        ),
      ));
  final ink = under ? color.withValues(alpha: .1) : color;
  canvas.drawPath(area, Paint()..color = ink);
}

/// A line from point to point. Wide: curve 1.6, needle 2, mark 1, all others
/// theme.hairline, which is 0 in a theme without lines.
void drawn(Canvas canvas, List<Offset> points, Color color, double width) {
  if (width <= 0) return;
  canvas.drawPath(
    Path()..addPolygon(points, false),
    Paint()
      ..style = PaintingStyle.stroke
      ..strokeCap = points.length > 2 ? StrokeCap.round : StrokeCap.butt
      ..strokeJoin = StrokeJoin.round
      ..strokeWidth = width
      ..color = color,
  );
}

/// A ring inside [box], or the part of it [from] here [to] there, in turns
/// from the top. Its ends are flat.
void ringed(
  Canvas canvas,
  Rect box,
  Color color,
  double width, {
  double from = 0,
  double to = 1,
}) => canvas.drawArc(
  box.deflate(width / 2),
  (from - .25) * 2 * math.pi,
  (to - from) * 2 * math.pi,
  false,
  Paint()
    ..style = PaintingStyle.stroke
    ..strokeWidth = width
    ..color = color,
);
```

- A bar is .6 of its step wide, 12 at most. Zero has none.
- A strip is 8 high, its pieces 2 apart. One amount alone is 6 high, its shape
  `theme.shapes.pill.getOuterPath(…)`.
- Marks hang from the strip: 7 long, the numbered ones 14. The needle is 18 long.
- Cells are square, 2 apart, in four steps from the empty colour to `theme.colors.foreground`.
- A curve has no points. The picked one is a ring of radius 4, 2 wide, in the curve's colour, `theme.colors.card`
  inside, with a guide as high as the plot. Where a curve stands now it ends in a disc of radius 2.2.
- A ring of shares is 22 wide at 168 across, its pieces 2 apart.
- A ring or an arc for one amount is a hairline in `theme.colors.borderStrong`. The part reached lies on it, 3 wide, in
  `theme.colors.foreground`. An arc is open at the bottom for a quarter turn. Now is a disc of radius 8 on it, in
  `theme.colors.background`, its border 1 wide in `theme.colors.foreground`.

## Words

- Large number: `theme.text.giant`, once on a page. In a ring `theme.text.figure`, on a dial `theme.text.h2`.
- Label, above the number: `theme.text.label`, in capitals by `upperCaseFor(…, Localizations.maybeLocaleOf(context))`.
- A scale: `theme.countFigure.c(theme.colors.mutedForeground)`, 6 off the drawing. The chosen one's text is
  `theme.countFigure.medium.c(theme.colors.foreground)`.

## Foreign here

- The accent on a shape, or a hue where a grey tells two kinds apart.
- A gradient, a shadow, a pattern, a panel behind.
- A line up the side: the grid has horizontal lines only.
- A curve made smooth, or a dot on every point.
- A bar wider than 12, a strip higher than 8.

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
import 'package:minimal_ui/minimal_parts.dart';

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
    final theme = context.minimalTheme;
    final heading = upperCaseFor(label, Localizations.maybeLocaleOf(context));
    final tick = theme.countFigure.c(theme.colors.mutedForeground);
    return Semantics(
      label: semanticLabel,
      excludeSemantics: true,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(heading, style: theme.text.label),
          const SizedBox(height: MinimalSpacing.s4),
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: AlignmentDirectional.centerStart,
            child: Text(figure, style: theme.text.giant),
          ),
          const SizedBox(height: MinimalSpacing.s16),
          Transform.flip(
            flipX: Directionality.of(context) == TextDirection.rtl,
            child: CustomPaint(
              size: const Size.fromHeight(26),
              painter: _DayPainter(this, theme),
            ),
          ),
          const SizedBox(height: 6),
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
  final MinimalThemeData theme;

  @override
  void paint(Canvas canvas, Size size) {
    final c = theme.colors;
    double x(double hour) => size.width * (hour - 6) / 16;
    filled(canvas, theme, c.border, box: Rect.fromLTRB(0, 0, size.width, 8));
    void piece((double, double) s, Color color) {
      final box = Rect.fromLTRB(x(s.$1), 0, x(s.$2), 8);
      filled(canvas, theme, color, box: box);
    }

    for (final hours in day.taken) {
      piece(hours, c.textTertiary);
    }
    piece(day.chosen, c.foreground);
    for (var h = 6; h <= 22; h++) {
      final top = Offset(x(h.toDouble()), 12), long = h.isEven;
      final color = long ? c.mutedForeground : c.borderStrong;
      final foot = top + Offset(0, long ? 14 : 7);
      drawn(canvas, [top, foot], color, 1);
    }
    final now = Offset(x(day.now), -5);
    drawn(canvas, [now, now + const Offset(0, 18)], c.foreground, 2);
  }

  @override
  bool shouldRepaint(_DayPainter old) => old.day != day || old.theme != theme;
}
```
