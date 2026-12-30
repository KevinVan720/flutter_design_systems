# Drawing your own in Studio

Paint a widget only when nothing else shows what the screen needs. Take the first of these that does:

1. **A part of studio_ui.** These already show data: `StudioLineChart`, `StudioAreaChart`, `StudioBarChart`, `StudioPieChart`, `StudioScatterChart`, `StudioHeatmap`, `StudioSparkline`, `StudioGauge`, `StudioMeter`, `StudioProgressBar`, `StudioSpinner`, `StudioStepProgress`, `StudioStat`, `StudioCounter`, `StudioSoundBars`, `StudioTimeline`, `StudioCalendar`, `StudioFader`, `StudioRangeFader`, `StudioRulerPicker`, `StudioKnob`.
2. **An arrangement** of parts, words, lines and icons.
3. **A picture or an icon** for what exists in the world: a person, a car, a fish, a house. A package for a subject of
   its own: a map, a barcode.
4. **A painting** for a shape that the app's own figures make: a tide, the plan of a garden, the taken hours of a day. It
   has to look as if it came with studio_ui, and this page says how.

## What it stands on

Readout glass: a `StudioDisplay` with `readout: true`, on the page or in a `StudioPanel`. The figure and the scale stand
on it too, the label on the metal above.

## Colours

- Main shape: `theme.colors.readoutLit`, the lamps' light.
- A second kind: `theme.colors.onReadout`. A third: `theme.colors.readoutDim`.
- Empty part: lamps that are off, `Color.lerp(theme.colors.readout, theme.colors.readoutLit, .1)!`.
- Chosen: `theme.colors.onReadout`; beside a second kind, its own light, the rest dimmed:
  `Color.lerp(…, theme.colors.readout, .72)!`.
- Now: a needle in `theme.colors.onReadout`.
- Good, late, low: no colour, a word.
- Bad: `theme.colors.litReadout ? theme.colors.dangerLegend : theme.colors.danger`.
- Grid, and nought: `theme.colors.onReadout.withValues(alpha: .1)`, upright `.06`.
- Words: `theme.colors.onReadoutMuted`, figures `theme.colors.onReadout`.

## Line, ends, corners, fill

```dart
import 'dart:math' as math;

/// Lamps in a row that fill [box]; [upright], the stack of a bar.
List<Path> lamps(Rect box, {bool upright = false}) {
  final long = upright ? box.height : box.width;
  final (lamp, gap) = upright ? (4.0, 1.5) : (5.0, 2.0);
  final count = math.max(1, ((long + gap) / (lamp + gap)).round());
  final step = (long + gap) / count;
  return [
    for (var i = 0; i < count; i++)
      Path()..addRRect(
        RRect.fromRectAndRadius(
          upright
              ? Rect.fromLTRB(
                  box.left,
                  box.bottom - (i + 1) * step + gap,
                  box.right,
                  box.bottom - i * step,
                )
              : Rect.fromLTWH(
                  box.left + i * step,
                  box.top,
                  step - gap,
                  box.height,
                ),
          const Radius.circular(1),
        ),
      ),
  ];
}

/// The lamps of an arc on [circle], [round] of them to a full turn.
List<Path> lampRing(
  Rect circle,
  double from,
  double sweep, {
  double thick = 8,
  int round = 24,
}) {
  final count = math.max(1, (sweep.abs() / (2 * math.pi) * round).round());
  final step = sweep / count;
  return [
    for (var i = 0; i < count; i++)
      Path()
        ..addArc(circle, from + (i + .12) * step, .76 * step)
        ..arcTo(
          circle.deflate(thick),
          from + (i + .88) * step,
          -.76 * step,
          false,
        )
        ..close(),
  ];
}

/// A [lamp], or any closed shape, lit in [color], or off.
void light(Canvas canvas, StudioThemeData theme, Path lamp, [Color? color]) {
  final c = theme.colors;
  if (color != null && !c.litReadout) {
    canvas.drawPath(lamp, _glow(color, .4));
  }
  final fill = color ?? Color.lerp(c.readout, c.readoutLit, .1)!;
  canvas.drawPath(lamp, Paint()..color = fill);
}

/// A trace of light along [line].
void trace(Canvas canvas, StudioThemeData theme, Path line, Color color) {
  Paint pen(Paint paint, double width) => paint
    ..style = PaintingStyle.stroke
    ..strokeCap = StrokeCap.round
    ..strokeJoin = StrokeJoin.round
    ..strokeWidth = width;
  if (!theme.colors.litReadout) {
    canvas.drawPath(line, pen(_glow(color, .28), 5));
  }
  canvas.drawPath(line, pen(Paint()..color = color, 2));
}

/// What lies under a trace, or in any closed [shape].
void wash(Canvas canvas, Path shape, Color color) =>
    canvas.drawPath(shape, Paint()..color = color.withValues(alpha: .16));

/// A line of the grid, 1 wide.
void rule(Canvas canvas, StudioThemeData theme, Offset from, Offset to) {
  final ink = Paint()..color = theme.colors.onReadout.withValues(alpha: .1);
  canvas.drawLine(from, to, ink..strokeWidth = 1);
}

/// The needle that marks now, from its [hub] to its [tip].
void needle(Canvas canvas, StudioThemeData theme, Offset hub, Offset tip) {
  final ink = Paint()
    ..color = theme.colors.onReadout
    ..strokeCap = StrokeCap.round
    ..strokeWidth = 1.5;
  canvas
    ..drawLine(hub, tip, ink)
    ..drawCircle(hub, 3.5, ink);
}

Paint _glow(Color color, double alpha) => Paint()
  ..color = color.withValues(alpha: alpha)
  ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 3);
```

- Lamps are 5 wide and 2 apart, a bar's 4 high and 1.5 apart, their corners 1. One whose middle is in the span is lit.
- A ring is a `lampRing`: a gauge's 8 thick, 24 to the turn; a pie's three tenths of its radius thick, 60. On an open
  arc now is a needle from the middle to 4 short of the lamps, the figure below its hub. On a closed ring it only crosses
  them.
- A curve is a `trace`, a `wash` under it, its points dots of radius 2.5, a chosen one 4.

## Words

- Large figure: `theme.textTheme.readout` in `theme.colors.onReadout`, its shadows
  `theme.readoutGlow(theme.colors.onReadout)`.
- Label: `StudioLegend`, which sets it in capitals.
- A scale: `theme.textTheme.caption` in `theme.colors.onReadoutMuted`, with `FontFeature.tabularFigures()`, 8 below
  the drawing.

## Foreign here

- A measured level or a share in one smooth piece: it is lamps, lit or off.
- An axis heavier than the grid.
- A gradient in a wash.
- Red for what is only low, green for what is good.
- Words on lamps.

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
import 'package:studio_ui/studio_parts.dart';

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
    final theme = context.studioTheme, c = theme.colors, type = theme.textTheme;
    return Semantics(
      label: semanticLabel,
      excludeSemantics: true,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          StudioLegend(Text(label)),
          const SizedBox(height: StudioSpacing.small),
          StudioDisplay(
            readout: true,
            padding: const EdgeInsets.all(StudioSpacing.medium),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  figure,
                  style: type.readout.copyWith(
                    color: c.onReadout,
                    shadows: theme.readoutGlow(c.onReadout),
                  ),
                ),
                const SizedBox(height: StudioSpacing.regular),
                Transform.flip(
                  flipX: Directionality.of(context) == TextDirection.rtl,
                  child: CustomPaint(
                    size: const Size.fromHeight(24),
                    painter: _DayPainter(this, theme),
                  ),
                ),
                const SizedBox(height: StudioSpacing.small),
                ScaleWords(
                  {for (var h = 6; h <= 22; h += 2) (h - 6) / 16: '$h'},
                  style: type.caption.copyWith(
                    color: c.onReadoutMuted,
                    fontFeatures: const [FontFeature.tabularFigures()],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _DayPainter extends CustomPainter {
  _DayPainter(this.day, this.theme);

  final DayStrip day;
  final StudioThemeData theme;

  @override
  void paint(Canvas canvas, Size size) {
    final c = theme.colors, row = lamps(Offset.zero & size);
    for (final lamp in row) {
      final hour = 6 + 16 * lamp.getBounds().center.dx / size.width;
      bool on((double, double) run) =>
          (hour - (run.$1 + run.$2) / 2).abs() <
          math.max(run.$2 - run.$1, 16 / row.length) / 2;
      final color = on(day.chosen)
          ? c.onReadout
          : day.taken.any(on)
          ? c.readoutLit
          : null;
      light(canvas, theme, lamp, color);
    }
    final x = size.width * (day.now - 6) / 16;
    needle(canvas, theme, Offset(x, -7), Offset(x, size.height + 4));
  }

  @override
  bool shouldRepaint(_DayPainter old) => old.day != day || old.theme != theme;
}
```
