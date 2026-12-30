# Drawing your own in WeUI

Paint a widget only when nothing else shows what the screen needs. Take the first of these that does:

1. **A part of we_design_ui.** These already show data: `WeLineChart`, `WeAreaChart`, `WeBarChart`, `WeDonutChart`, `WeScatterChart`, `WeHeatmap`, `WeSparkline`, `WeGauge`, `WeMeter`, `WeProgressBar`, `WeSpinner`, `WeStepProgress`, `WeStat`, `WeCounter`, `WeSoundBars`, `WeTimeline`, `WeCalendar`, `WeSlider`, `WeRangeSlider`, `WeRulerPicker`, `WeDialPicker`.
2. **An arrangement** of parts, words, lines and icons.
3. **A picture or an icon** for what exists in the world: a person, a car, a fish, a house. A package for a subject of
   its own: a map, a barcode.
4. **A painting** for a shape that the app's own figures make: a tide, the plan of a garden, the taken hours of a day. It
   has to look as if it came with we_design_ui, and this page says how.

## What it stands on

The white of a `WeCard`, which runs from edge to edge on a phone. The drawing adds no panel, frame or ground of its own.

## Colours

- Main shape: `mainOf(theme.colors)`, below. It is `theme.colors.accent`, but in the dark `theme.colors.lightGreen`, the
  nearest to the quieter green of the charts.
- A second kind: `theme.colors.indigo`. Then `theme.colors.warning`, `theme.colors.purple`, `theme.colors.blue`,
  `theme.colors.yellow`.
- Empty part: `theme.colors.line`. On it, what is there but not chosen: `theme.colors.inkFaint`.
- Chosen: a piece of a strip or a ring keeps its colour, and the others go down to a third of theirs. Bars all keep
  theirs, and the whole band behind the chosen one is `theme.colors.fill`.
- How much, cell by cell: the main colour at an alpha from .1 to 1. A cell without a figure is only a line of .5 in
  `theme.colors.line`.
- Now: a line in `theme.colors.ink`. On a curve it is a `knob` on a guide in `theme.colors.inkFaint`.
- Good: `theme.colors.accent`. Late or low: `theme.colors.warning`. Bad, and what goes past a limit:
  `theme.colors.danger`.
- Grid: `theme.colors.line`.
- Words: `theme.colors.ink` for figures, `theme.colors.inkMuted` for the rest.

## Line, ends, corners, fill

Everything is flat, thin and nearly square. These draw it:

```dart
/// The main colour. WeUI's own green is a quieter one in the dark.
Color mainOf(WeColors colors) =>
    colors.isDark && colors.accent == WeColors.dark.accent
    ? colors.lightGreen
    : colors.accent;

/// A flat area without an edge: a [box] with corners of 2, or any closed
/// [shape]. A [bar] is square at its foot and round by 4 at its top. [under] a
/// curve it is a thin tint.
void filled(
  Canvas canvas,
  Color color, {
  Rect? box,
  Path? shape,
  bool bar = false,
  bool under = false,
}) {
  final top = Radius.circular(bar ? 4 : 2), foot = bar ? Radius.zero : top;
  final path = shape ?? Path();
  if (box != null) {
    path.addRRect(BorderRadius.vertical(top: top, bottom: foot).toRRect(box));
  }
  final ink = under ? color.withValues(alpha: .1) : color;
  canvas.drawPath(path, Paint()..color = ink);
}

/// A strip with [pieces], each from one place to another in its colour. They
/// are cut straight, 1 of bare ground beside each; the strip has corners of 2.
void pieced(
  Canvas canvas,
  WeColors colors,
  Rect strip,
  List<(double, double, Color)> pieces,
) {
  canvas
    ..saveLayer(strip, Paint())
    ..clipRRect(RRect.fromRectAndRadius(strip, const Radius.circular(2)))
    ..drawRect(strip, Paint()..color = colors.line);
  for (final (from, to, color) in pieces) {
    final piece = Rect.fromLTRB(from, strip.top, to, strip.bottom);
    canvas
      ..drawRect(piece.inflate(1), Paint()..blendMode = BlendMode.clear)
      ..drawRect(piece, Paint()..color = color);
  }
  canvas.restore();
}

/// A line along [path], through points Path()..addPolygon(points, false).
/// Wide: grid and guide .5; now, curve and closed ring 2.
void lined(Canvas canvas, Path path, Color color, {double width = 2}) =>
    canvas.drawPath(
      path,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round
        ..strokeWidth = width
        ..color = color,
    );

/// The point that counts on a curve, with the [ground] round it.
void knob(Canvas canvas, Offset at, Color color, Color ground) => canvas
  ..drawCircle(at, 6, Paint()..color = ground)
  ..drawCircle(at, 4, Paint()..color = color);
```

- Bars are 16 wide at most, 2 apart where several stand side by side. Nought is a stub 3 high.
- A strip is 8 thick.
- An arc is a twentieth of its width thick, 4 at least, with round ends, on a whole one in `theme.colors.line`. It is
  open at the foot, 270°. A dot of radius 1.5 inside it, in `theme.colors.inkFaint`, says where low or high begins.
- A closed ring, for a timer or the hours of a day, is 2 wide and begins at the top. Now is a dot of radius 4 where its
  colour ends.
- Cells are 26 high, 2 apart. The one of now has a line of 2 in `theme.colors.ink` round it.
- Lines go straight from point to point. The third is dashed, 6 long and 5 apart.
- The ground's colour: `theme.colors.card` in a card, `theme.colors.page` on the bare page.

## Words

- Large figure, in a ring as well: `theme.textTheme.figure`.
- Label, above the figure, in a ring below it: `theme.textTheme.secondary`, muted by itself.
- A scale: `theme.textTheme.caption`, muted by itself, 8 below the drawing. Figures of the height stand at its start, 10
  off.
- Figures that stand in a row or change have `FontFeature.tabularFigures()`.

## Foreign here

- A pill, a corner of more than 4.
- A gradient, a shadow, a shine.
- An axis, a grid in both directions.
- A line round a shape: only a cell has one.
- One grey on another: both are see-through, and add up.
- A curve rounded off between its points.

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
import 'package:we_design_ui/we_design_ui.dart';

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
    final theme = WeTheme.of(context), type = theme.textTheme;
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
          Text(figure, style: type.figure),
          const SizedBox(height: 16),
          Transform.flip(
            flipX: Directionality.of(context) == TextDirection.rtl,
            child: CustomPaint(
              size: const Size.fromHeight(16), // 8, and 8 down to the words
              painter: _DayPainter(this, theme.colors),
            ),
          ),
          ScaleWords({
            for (var h = 6; h <= 22; h += 2) (h - 6) / 16: '$h',
          }, style: tick),
        ],
      ),
    );
  }
}

class _DayPainter extends CustomPainter {
  const _DayPainter(this.day, this.colors);

  final DayStrip day;
  final WeColors colors;

  @override
  void paint(Canvas canvas, Size size) {
    double x(double hour) => size.width * (hour - 6) / 16;
    pieced(canvas, colors, Rect.fromLTWH(0, 0, size.width, 8), [
      for (final (from, to) in day.taken) (x(from), x(to), colors.inkFaint),
      (x(day.chosen.$1), x(day.chosen.$2), mainOf(colors)),
    ]);
    final now = Path()
      ..moveTo(x(day.now), -3)
      ..lineTo(x(day.now), 11);
    lined(canvas, now, colors.ink);
  }

  @override
  bool shouldRepaint(_DayPainter old) => old.day != day || old.colors != colors;
}
```
