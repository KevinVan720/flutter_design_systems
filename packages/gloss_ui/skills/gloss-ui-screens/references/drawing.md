# Drawing your own in Gloss

Paint a widget only when nothing else shows what the screen needs. Take the first of these that does:

1. **A part of gloss_ui.** These already show data: `GlossLineChart`, `GlossAreaChart`, `GlossBarChart`, `GlossPieChart`, `GlossScatter`, `GlossHeatmap`, `GlossSparkline`, `GlossGauge`, `GlossMeter`, `GlossProgressBar`, `GlossSpinner`, `GlossStepProgress`, `GlossStat`, `GlossCounter`, `GlossSoundBars`, `GlossTimeline`, `GlossCalendar`, `GlossSlider`, `GlossRangeSlider`, `GlossRulerPicker`, `GlossDialPicker`.
2. **An arrangement** of parts, words, lines and icons.
3. **A picture or an icon** for what exists in the world: a person, a car, a fish, a house. A package for a subject of
   its own: a map, a barcode.
4. **A painting** for a shape that the app's own figures make: a tide, the plan of a garden, the taken hours of a day. It
   has to look as if it came with gloss_ui, and this page says how.

## What it stands on

A curve, bars or a plan lie with their scale in a tray pressed into the porcelain,
`GlossSpacing.regular - GlossMetrics.borderPadding` in from its rim: the example's `GlossSurface`, shallower by
`.copyWith(lift: -.55)`. A strip is such a well itself, its pieces 4 in. A ring stands on the bare page.

## Colours

- Main shape: jade gel, `glossGelOf(theme.colors.jade)`. Where one of many is chosen, it keeps its light and the others
  cloud over: `glossGelOf(Color.lerp(theme.colors.jade, theme.colors.well, .65)!)`.
- A second kind: `glossGelOf(glossGelAt(theme.colors, null, 1))`, a third with `2`.
- Less to more: gels from `Color.lerp(theme.colors.well, theme.colors.jade, .14)!` to `theme.colors.jade`.
- Empty part: a hollow, `GlossSurfaceDecoration.well(theme.colors)`.
- Now: a bar of gel, `GlossSurfaceDecoration.gel(theme.colors, radius: 3)`, 6 wide, taller than the strip.
- Good: `glossGelOf(glossToneColor(theme.colors, GlossBannerTone.success))`. Late or low:
  `glossGelOf(glossToneColor(theme.colors, GlossBannerTone.warning))`. Bad: `GlossSurfaceDecoration.ruby(theme.colors)`.
- Grid and ground line: engraved, `theme.colors.hairline` and, 1 below it, `theme.colors.lip` at .6 of its strength.
- Words: `theme.colors.text` for figures, `theme.colors.textSecondary` for the rest, never green.

## Line, ends, corners, fill

A box is `paintGlossSurface(…, …, …)`: canvas, box, face. These draw the rest:

```dart
Paint pen(double width, Color ink, [double soft = 0]) => Paint()
  ..style = PaintingStyle.stroke
  ..strokeCap = StrokeCap.round
  ..strokeJoin = StrokeJoin.round
  ..strokeWidth = width
  ..color = ink
  ..maskFilter = soft == 0 ? null : MaskFilter.blur(BlurStyle.normal, soft);

/// A gel, a pearl or a well as [face], in any closed [shape].
void glaze(
  Canvas canvas,
  GlossThemeData theme,
  Path shape,
  GlossSurfaceDecoration face,
) {
  final c = theme.colors, sunk = face.lift < 0;
  canvas
    ..save()
    ..clipPath(shape);
  paintGlossSurface(
    canvas,
    shape.getBounds(),
    face.copyWith(radius: 0, lift: 0),
    brightness: c.brightness,
    glaze: theme.glaze,
  );
  if (sunk) {
    canvas.drawPath(shape.shift(const Offset(0, 1.5)), pen(3, face.shade, 1.5));
  }
  canvas
    ..restore()
    ..drawPath(shape, pen(1, sunk ? c.hairline : face.edge));
}

/// A thread of [gel] along [line], left to right, and its light down to [foot].
void thread(
  Canvas canvas,
  GlossThemeData theme,
  Path line,
  Color gel, {
  double? foot,
}) {
  final box = line.getBounds();
  Color thin(double alpha) => gel.withValues(alpha: alpha);
  if (foot != null) {
    final light = GlossSurfaceDecoration(
      top: thin(.42),
      middle: thin(.21),
      bottom: thin(.04),
      foreground: gel,
    );
    final area = Path.from(line)
      ..lineTo(box.right, foot)
      ..lineTo(box.left, foot)
      ..close();
    glaze(canvas, theme, area, light);
  }
  canvas
    ..drawPath(line.shift(const Offset(0, 2)), pen(5, thin(.18), 3))
    ..drawPath(line, pen(3, gel))
    ..drawPath(
      line.shift(const Offset(0, -.8)),
      pen(.9, theme.colors.lip.withValues(alpha: .55)),
    );
}

/// An arc of [ring]: its groove, or the [gel] in it.
void arc(
  Canvas canvas,
  GlossThemeData theme,
  Rect ring,
  double from,
  double sweep, [
  GlossSurfaceDecoration? gel,
]) {
  final c = theme.colors;
  void lay(Rect on, Paint ink) => canvas.drawArc(on, from, sweep, false, ink);
  if (gel == null) {
    lay(ring, pen(15, c.hairline));
    lay(ring, pen(13, Color.alphaBlend(c.wellShade, c.well)));
    return lay(ring.shift(const Offset(0, 1.5)), pen(11, c.well, 1.5));
  }
  final outer = ring.inflate(5), half = 10 / outer.width;
  final tones = RadialGradient(
    colors: [Color.alphaBlend(gel.glow, gel.bottom), gel.middle, gel.top],
    stops: [1 - 2 * half, 1 - half, 1],
  );
  lay(
    ring.shift(const Offset(0, 1)),
    pen(10, c.shadow.withValues(alpha: .3), 1.5),
  );
  lay(ring, pen(11, gel.edge));
  lay(ring, pen(9, gel.middle)..shader = tones.createShader(outer));
  lay(ring.inflate(2), pen(2.2, c.lip.withValues(alpha: .5 * gel.lens)));
}
```

- A thread is 3 wide. Between measured points it bends softly: `cubicTo` with both handles half way across, each level
  with its point.
- A point is a gel bead of radius 4.5, chosen or now 7.5.
- A bar is a capsule of gel, .62 of its step and 28 at most, in a capsule of `theme.colors.well` as high as the plot,
  rimmed in `theme.colors.wellShade`.
- Cells lie 3 apart, their corners `glossCorner(theme, RawCorner.small)`, a quarter of their side at most. Turn a plan's
  corners with `quadraticBezierTo`.
- An arc is 10 wide in a groove 14 wide, both round at the ends, 270 degrees, open below. Now on it is a pearl bead 28
  across: `GlossSurfaceDecoration.pearl(theme.colors)`.
- Right to left, flip the canvas, rings too.

## Words

- Large figure: `theme.textTheme.display` in `RawStatValue(fit: true, child: …)`, in an arc `theme.textTheme.headline`.
- Label: `theme.textTheme.secondary`, above the figure, in an arc below it.
- A scale: `theme.textTheme.caption` in `theme.colors.textSecondary`, 4 to 8 below the drawing, its figures tabular.

## Foreign here

- A mark in flat colour.
- A bar, an arc or a piece that lies in no hollow.
- A light from the side, a shadow that falls far.
- Another gel for decoration.
- A sharp corner, a dashed line.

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

import 'package:gloss_ui/gloss_parts.dart';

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
    final theme = GlossTheme.of(context), type = theme.textTheme;
    final tick = type.caption.copyWith(
      color: theme.colors.textSecondary,
      fontFeatures: const [FontFeature.tabularFigures()],
    );
    return Semantics(
      label: semanticLabel,
      excludeSemantics: true,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        spacing: GlossSpacing.small,
        children: [
          Text(label, style: type.secondary),
          RawStatValue(fit: true, child: Text(figure, style: type.display)),
          GlossSurface(
            decoration: GlossSurfaceDecoration.well(
              theme.colors,
              radius: glossCorner(theme, RawCorner.medium),
            ),
            child: Padding(
              padding: const EdgeInsets.all(GlossSpacing.tight),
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
            padding: const EdgeInsets.symmetric(horizontal: GlossSpacing.tight),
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
  final GlossThemeData theme;

  @override
  void paint(Canvas canvas, Size size) {
    final c = theme.colors, corner = glossCorner(theme, RawCorner.small);
    double x(double hour) => size.width * (hour - 6) / 16;
    void lay(double from, double to, double out, GlossSurfaceDecoration face) =>
        paintGlossSurface(
          canvas,
          Rect.fromLTRB(from, -out, to, size.height + out),
          face,
          brightness: c.brightness,
          glaze: theme.glaze,
        );

    final clouded = Color.lerp(c.jade, c.well, .65)!;
    for (final (from, to) in day.taken) {
      lay(x(from), x(to), 0, glossGelOf(clouded, radius: corner));
    }
    final (from, to) = day.chosen;
    lay(x(from), x(to), 0, glossGelOf(c.jade, radius: corner));
    final now = GlossSurfaceDecoration.gel(c, radius: 3);
    lay(x(day.now) - 3, x(day.now) + 3, 10, now);
  }

  @override
  bool shouldRepaint(_DayPainter old) => old.day != day || old.theme != theme;
}
```
