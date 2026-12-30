# Drawing your own in One UI

Paint a widget only when nothing else shows what the screen needs. Take the first of these that does:

1. **A part of one_design_ui.** These already show data: `OneLineChart`, `OneAreaChart`, `OneBarChart`, `OneDonutChart`, `OneScatterChart`, `OneHeatmap`, `OneSparkline`, `OneGauge`, `OneMeter`, `OneProgressBar`, `OneSpinner`, `OneStepProgress`, `OneStat`, `OneCounter`, `OneSoundBars`, `OneTimeline`, `OneCalendar`, `OneSlider`, `OneRangeSlider`, `OneRulerPicker`, `OneDialPicker`.
2. **An arrangement** of parts, words, lines and icons.
3. **A picture or an icon** for what exists in the world: a person, a car, a fish, a house. A package for a subject of
   its own: a map, a barcode.
4. **A painting** for a shape that the app's own figures make: a tide, the plan of a garden, the taken hours of a day. It
   has to look as if it came with one_design_ui, and this page says how.

## What it stands on

A flat `OneCard`. The drawing adds no panel, frame or background of its own.

## Colours

- Main shape: `theme.feel.accent ?? theme.colors.accent`.
- A second kind: `theme.colors.warning`, the nearest to the charts' own orange. A third: `theme.colors.success`.
- What is empty: `theme.colors.track`. On that, what is there but not chosen: `theme.colors.off`.
- Chosen: a section of a strip or a ring keeps its colour, and the others get a third of theirs. All bars keep
  theirs: the value of the chosen one is 7 above it on a small dark label, `OneSurface(face: OneFace(fill:
  theme.colors.toast, radius: 9), child: …)`, in `theme.colors.onToast`.
- How much, cell by cell: `Color.lerp(OneGround.of(context).fillColor(theme.colors), theme.colors.accent, …)`, from .1
  to 1. A cell without a value is only a thin outline in `theme.colors.rule`.
- Now: a line in `theme.colors.ink`. On a curve it is a `knob` on a thin line in `theme.colors.inkMuted`.
- Good: `theme.colors.success`. Late or low: `theme.colors.warning`. Bad: `theme.colors.danger`.
- Grid: `theme.colors.rule`.
- Text: `theme.colors.ink` for numbers, `theme.colors.inkMuted` for the rest.

## Line, ends, corners, fill

Everything is flat and thin. These four functions draw it:

```dart
/// A flat area without an outline: a [box] with round ends, or any closed
/// [shape]. [under] a curve it fades out toward the bottom.
void filled(
  Canvas canvas,
  OneThemeData theme,
  Color color, {
  Rect? box,
  Path? shape,
  bool under = false,
}) {
  final rect = box ?? shape!.getBounds(), paint = Paint()..color = color;
  if (under) {
    final most = theme.colors.isDark ? .32 : .2;
    paint.shader = LinearGradient(
      begin: Alignment.topCenter,
      end: Alignment.bottomCenter,
      colors: [
        color.withValues(alpha: most),
        color.withValues(alpha: 0),
      ],
    ).createShader(rect);
  }
  canvas.drawPath(shape ?? (Path()..addRRect(_pill(theme, rect))), paint);
}

/// A strip with [pieces], each from one point to another in its colour. They
/// have straight ends with a gap of 2; the strip's own ends are round.
void pieced(
  Canvas canvas,
  OneThemeData theme,
  Rect strip,
  List<(double, double, Color)> pieces,
) {
  canvas
    ..saveLayer(strip, Paint())
    ..clipRRect(_pill(theme, strip))
    ..drawRect(strip, Paint()..color = theme.colors.track);
  for (final (from, to, color) in pieces) {
    final piece = Rect.fromLTRB(from, strip.top, to, strip.bottom);
    canvas
      ..drawRect(piece.inflate(2), Paint()..blendMode = BlendMode.clear)
      ..drawRect(piece, Paint()..color = color);
  }
  canvas.restore();
}

RRect _pill(OneThemeData theme, Rect rect) => RRect.fromRectAndRadius(
  rect,
  Radius.circular(theme.feel.corners == 0 ? 0 : rect.shortestSide / 2),
);

/// A line along [path], through points Path()..addPolygon(points, false).
/// Widths: a grid and a thin line 1, now 2, a curve 2.5, a ring and an arc 14.
void lined(Canvas canvas, Path path, Color color, {double width = 2.5}) =>
    canvas.drawPath(
      path,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round
        ..strokeWidth = width
        ..color = color,
    );

/// The point that matters on a curve, with the colour [ground] around it.
void knob(
  Canvas canvas,
  OneColors colors,
  Offset at,
  Color ink,
  Color ground,
) => canvas
  ..drawCircle(at, 8, Paint()..color = ground)
  ..drawCircle(at, 6.5, Paint()..color = ink)
  ..drawCircle(at, 3.5, Paint()..color = colors.knob);
```

- Bars are 8 wide at most, and 3 apart in a group. Zero is still 4 high, in `theme.colors.track`.
- A strip is `theme.feel.track ?? 14` high, like the slider.
- A ring or an arc is 14 wide with round ends, above a whole one in `theme.colors.track`. An arc is open at the bottom,
  270°. Now is where the accent colour ends; to mark it, a circle of 20 in `theme.colors.thumb` is there, with an outline of
  2 in the accent colour. Where low or high begins, there is a gap of 3 in both.
- Cells are 24 high, 4 apart, with corners of 7. The one of now is 3 larger on each side, with an outline of 2 in
  `theme.colors.ink`.
- Lines go straight from point to point. A second one is dashed, 8 long and 6.5 apart.
- The colour behind it: `OneGround.of(context).cardColor(theme.colors)`, directly on the page `theme.colors.page`.

## Words

- Large number: `theme.textTheme.display`. In a ring `theme.textTheme.headline`, with its label below.
- Label, above the number: `theme.textTheme.secondary`, which is grey by itself.
- A scale: `theme.textTheme.caption` in `theme.colors.inkMuted`, 8 below the drawing. Numbers for the height are at its
  end, 10 from it.
- Numbers in a row, and numbers that change, have `FontFeature.tabularFigures()`.

## Foreign here

- A wide bar, a bar with square ends.
- Round ends on the sections of a strip.
- An axis, a grid in both directions, a dotted grid.
- An outline around a shape: only a cell has one.
- A shadow or a gradient. Only the area below a curve fades out.
- A smooth curve: lines go straight from point to point.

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
import 'package:one_design_ui/one_design_ui.dart';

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
    final theme = OneTheme.of(context), type = theme.textTheme;
    final tick = type.caption.copyWith(
      color: theme.colors.inkMuted,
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
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: AlignmentDirectional.centerStart,
            child: Text(figure, style: type.display),
          ),
          const SizedBox(height: 12),
          Transform.flip(
            flipX: Directionality.of(context) == TextDirection.rtl,
            child: CustomPaint(
              // 8 of it are the space down to the text.
              size: Size.fromHeight((theme.feel.track ?? 14) + 8),
              painter: _DayPainter(this, theme),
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
  const _DayPainter(this.day, this.theme);

  final DayStrip day;
  final OneThemeData theme;

  @override
  void paint(Canvas canvas, Size size) {
    final c = theme.colors;
    final strip = Rect.fromLTRB(0, 0, size.width, size.height - 8);
    double x(double hour) => size.width * (hour - 6) / 16;
    pieced(canvas, theme, strip, [
      for (final (from, to) in day.taken) (x(from), x(to), c.off),
      (x(day.chosen.$1), x(day.chosen.$2), theme.feel.accent ?? c.accent),
    ]);
    final now = Path()
      ..moveTo(x(day.now), -3)
      ..lineTo(x(day.now), strip.bottom + 3);
    lined(canvas, now, c.ink, width: 2);
  }

  @override
  bool shouldRepaint(_DayPainter old) => old.day != day || old.theme != theme;
}
```
