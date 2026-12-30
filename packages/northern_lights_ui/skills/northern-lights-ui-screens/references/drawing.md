# Drawing your own in Northern Lights

Paint a widget only when nothing else shows what the screen needs. Take the first of these that does:

1. **A part of northern_lights_ui.** These already show data: `AuroraLineChart`, `AuroraAreaChart`, `AuroraBarChart`, `AuroraDonutChart`, `AuroraScatterChart`, `AuroraHeatmap`, `AuroraSparkline`, `AuroraGauge`, `AuroraMeter`, `AuroraProgressBar`, `AuroraSpinner`, `AuroraStepProgress`, `AuroraStat`, `AuroraCounter`, `AuroraSoundBars`, `AuroraTimeline`, `AuroraCalendar`, `AuroraSlider`, `AuroraRangeSlider`, `AuroraRulerPicker`, `AuroraDialPicker`.
2. **An arrangement** of parts, words, lines and icons.
3. **A picture or an icon** for what exists in the world: a person, a car, a fish, a house. A package for a subject of
   its own: a map, a barcode.
4. **A painting** for a shape that the app's own figures make: a tide, the plan of a garden, the taken hours of a day. It
   has to look as if it came with northern_lights_ui, and this page says how.

## What it stands on

An `AuroraCard`, which is a grey panel, or the page itself; never a card in a card.

## Colours

Greys without a tint. Colour is only light, on what is chosen or at the end of a value.

- Main shape: a column `theme.colors.bar`, a line `theme.colors.ink`, a ring `theme.colors.value`.
- More kinds: greys from `Color.lerp(theme.colors.bar, theme.colors.ink, .6)`, the first, to .1. How much: 0 to .72.
- What is empty: `theme.colors.tray` behind pieces; `theme.colors.track` behind one value and in a ring.
- Chosen: a `piece` in `theme.colors.lit` with an edge of .16, and `lit` above it. Without light it is
  `theme.colors.ink`.
- Now: `theme.colors.ink`, a line 2 wide across a band or ring, a knob on a curve.
- Good: `theme.colors.success`. Late or low: `theme.colors.warning`. Bad: `theme.colors.danger`. Flat, never lit.
- Grid and axis: `theme.colors.rule`, 1 wide, across only.
- Text: `theme.colors.ink` for a number, `theme.colors.inkMuted` for the rest.

## Line, ends, corners, fill

```dart
/// A piece of any closed [shape]: a column's grey and hairline, or its own.
void piece(
  Canvas canvas,
  AuroraThemeData theme,
  Path shape, [
  Color? grey,
  double edge = .09,
]) => canvas
  ..save()
  ..clipPath(shape)
  ..drawPath(shape, Paint()..color = grey ?? theme.colors.bar)
  ..drawPath(shape, pen(theme.colors.ink.withValues(alpha: edge), 2))
  ..restore();

Paint pen(Color color, double width) => Paint()
  ..style = PaintingStyle.stroke
  ..strokeCap = StrokeCap.round
  ..strokeJoin = StrokeJoin.round
  ..strokeWidth = width
  ..color = color;

/// A line through [points] and its grey down to [foot]. The point [now] has a
/// knob, and light that hangs from the line.
void curve(
  Canvas canvas,
  AuroraThemeData theme,
  List<Offset> points,
  double foot, [
  int? now,
]) {
  final c = theme.colors, line = Path()..addPolygon(points, false);
  final under = Path.from(line)
    ..lineTo(points.last.dx, foot)
    ..lineTo(points.first.dx, foot);
  final fade = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [c.ink.withValues(alpha: .16), c.ink.withValues(alpha: .03)],
  ).createShader(under.getBounds());
  canvas.drawPath(under, Paint()..shader = fade);
  if (now == null) {
    canvas.drawPath(line, pen(c.ink, 1.75));
    return;
  }
  final at = points[now], step = math.min(78, foot - at.dy) / 24;
  final near = Rect.fromLTRB(at.dx - 66, 0, at.dx + 66, foot);
  final power = (c.isDark ? .8 : .62) * (theme.effects.light ?? 1);
  final hues = [...theme.lights.colors.reversed]..removeAt(3);
  final glow = LinearGradient(
    colors: [
      for (final (i, hue) in hues.indexed)
        hue.withValues(alpha: power * math.pow(math.sin(math.pi * i / 6), 2)),
    ],
  ).createShader(near);
  canvas
    ..saveLayer(near, Paint())
    ..clipPath(under)
    ..drawRect(near, Paint()..shader = glow);
  for (var i = 1; i < 25; i++) {
    canvas.drawPath(
      under.shift(Offset(0, i * step)),
      Paint()
        ..blendMode = BlendMode.dstOut
        ..color = c.ink.withValues(alpha: math.max(.12, i / 12 - 1)),
    );
  }
  canvas
    ..restore()
    ..drawPath(line, pen(c.ink, 1.75))
    ..drawCircle(at, 6.5, Paint()..color = c.panel)
    ..drawCircle(at, 4.5, Paint()..color = c.ink);
}

/// The light of what is chosen, for a [Stack] above the painting: it rises
/// from the lower end of any closed [shape].
Widget lit(AuroraThemeData theme, Path shape) {
  final box = shape.getBounds(), high = (box.height * .8).clamp(26.0, 72.0);
  return Positioned.fromRect(
    rect: box,
    child: ClipPath(
      clipper: _Cut(shape.shift(-box.topLeft)),
      child: AuroraSurface(
        face: AuroraFace(
          fill: theme.colors.lit,
          bare: true,
          hairline: 0,
          radius: 0,
          reach: 0,
          flare: AuroraFlare(width: 1, height: high),
        ),
      ),
    ),
  );
}

class _Cut extends CustomClipper<Path> {
  const _Cut(this.shape);

  final Path shape;

  @override
  Path getClip(Size size) => shape;

  @override
  bool shouldReclip(_Cut old) => old.shape != shape;
}
```

- A line: 1.75 wide, straight from point to point.
- A column: .86 of its step, at most 32 wide; corners .32 of its width, at most 8, at its lower end too; lit from its top,
  `fromTop: true` on the `AuroraFlare` in `lit`.
- A tray of pieces: 20 high, corners 9; the pieces 3 inside it, 2 apart, corners 6. Cells: 3 apart, corners 5.
- A ring for one value is `AuroraGauge`: 7 thick, round ends, lit at its end. A day's ring is as thick.
  Of several shares: .115 of its size thick, the shares 2.5 apart, corners 4.5.

## Words

- Large number: `theme.textTheme.headline`, 3 below its label in `theme.textTheme.secondary`; in a ring the label is
  below.
- A scale: `theme.textTheme.caption`, 8 below the drawing; values at its start.

## Foreign here

- A hue as a fill, or a tinted grey.
- Two lit pieces in one drawing.
- A line bent smooth between its points.
- Gradients, glows or shadows beyond these functions.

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
import 'package:northern_lights_ui/northern_lights_ui.dart';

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
    final theme = AuroraTheme.of(context), type = theme.textTheme;
    return Semantics(
      label: semanticLabel,
      excludeSemantics: true,
      child: AuroraCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(label, style: type.secondary),
            const SizedBox(height: 3),
            FittedBox(
              fit: BoxFit.scaleDown,
              alignment: AlignmentDirectional.centerStart,
              child: Text(figure, style: type.headline),
            ),
            const SizedBox(height: 12),
            Transform.flip(
              flipX: Directionality.of(context) == TextDirection.rtl,
              child: SizedBox(
                height: 28,
                child: LayoutBuilder(
                  builder: (context, box) => Stack(
                    children: [
                      CustomPaint(
                        size: box.biggest,
                        painter: _DayPainter(this, theme),
                      ),
                      lit(theme, _span(chosen, box.maxWidth)),
                    ],
                  ),
                ),
              ),
            ),
            const SizedBox(height: 8),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 3),
              child: ScaleWords({
                for (var h = 6; h <= 22; h += 2) (h - 6) / 16: '$h',
              }, style: type.caption),
            ),
          ],
        ),
      ),
    );
  }
}

double _x(double hour, double width) => 3 + (width - 6) * (hour - 6) / 16;

Path _span((double, double) hours, double width) {
  final from = _x(hours.$1, width) + 1, to = _x(hours.$2, width) - 1;
  return Path()
    ..addRRect(RRect.fromLTRBR(from, 7, to, 21, const Radius.circular(6)));
}

class _DayPainter extends CustomPainter {
  const _DayPainter(this.day, this.theme);

  final DayStrip day;
  final AuroraThemeData theme;

  @override
  void paint(Canvas canvas, Size size) {
    final c = theme.colors, x = _x(day.now, size.width);
    final tray = RRect.fromLTRBR(
      0,
      4,
      size.width,
      24,
      const Radius.circular(9),
    );
    piece(canvas, theme, Path()..addRRect(tray), c.tray, .07);
    final grey = Color.lerp(c.bar, c.ink, .35);
    for (final hours in day.taken) {
      piece(canvas, theme, _span(hours, size.width), grey, 0);
    }
    final face = theme.effects.light == 0 ? c.ink : c.lit;
    piece(canvas, theme, _span(day.chosen, size.width), face, .16);
    canvas.drawLine(Offset(x, 1), Offset(x, 27), pen(c.ink, 2));
  }

  @override
  bool shouldRepaint(_DayPainter old) => old.day != day || old.theme != theme;
}
```
