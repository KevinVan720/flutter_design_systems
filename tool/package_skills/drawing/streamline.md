## What it stands on

A printed dial in a chrome rim, words and all: a `StreamlineCard` on `theme.colors.dial`, as below. In a card that is
there already, its enamel. Round: `StreamlineMedia(porthole: true, child: …)`, the dial painted in it.

## Colours

- Main shape: `streamlineSeriesInk(context, 0)`, teal.
- A second kind: `streamlineSeriesInk(context, 1)`, brass. A third: `streamlineSeriesInk(context, 2)`.
- Empty part, and nought: a `slot`.
- Chosen, and nothing else: `theme.colors.accent`, in the dark `theme.colors.litAccent`.
- Now: a needle in `theme.colors.accent`.
- Good: the teal. Late or low: the brass. Bad: `theme.colors.error`.
- Grid: `theme.colors.inkSoft.withValues(alpha: .28)`. Axis and marks: `theme.colors.inkSoft`.
- Words: `theme.colors.ink` for figures, `theme.colors.inkSoft` for the rest.

## Line, ends, corners, fill

Boxes, circles and straight lines are drawn as Streamline's own parts are: a `StreamlinePaint` in place of the
`CustomPaint`, and in its painter a `StreamlineCanvas`. On the web they need no program of their own then, each of which
holds the first page still for a tenth of a second or more. A dial's face, its marks and its hub:

```dart
import 'dart:math' as math;

void face(Canvas canvas, StreamlineThemeData theme, Offset middle, double r) {
  final c = theme.colors, dial = StreamlineCanvas(canvas);
  dial.circle(
    middle,
    r,
    gradient: RadialGradient(
      colors: [c.dial, Color.lerp(c.dial, c.ink, .1)!],
    ),
  );
  for (var i = 0; i <= 8; i++) {
    final way = Offset.fromDirection(math.pi * (5 / 6 + i / 6));
    dial.line(
      middle + way * (r * .9),
      middle + way * (r * .78),
      color: c.ink,
      width: r * .02,
      cap: StrokeCap.round,
    );
  }
  dial.circle(middle, r * .1, color: c.inkSoft);
}
```

Words and every other shape go on the `Canvas` itself, in the same painter.

Curves and areas are printed, in lines and dots. Strips, bars and rings are glass in slots:

```dart
import 'dart:ui' show PointMode;

/// A pen's line from point to point. Wide: a curve 2.2, the axis 1.4, the rest
/// 1.
void trace(Canvas canvas, List<Offset> points, Color color, double width) =>
    canvas.drawPath(Path()..addPolygon(points, false), _pen(color, width));

/// What is under a curve, or any closed [shape], in printer's dots.
void halftone(Canvas canvas, Path shape, Color color) {
  final box = shape.getBounds();
  canvas
    ..save()
    ..clipPath(shape);
  for (var row = 0; row * 2.5 <= box.height; row++) {
    canvas.drawPoints(PointMode.points, [
      for (var x = box.left + (row.isOdd ? 2.5 : 0); x <= box.right; x += 5)
        Offset(x, box.bottom - row * 2.5),
    ], _pen(color, 1 + 3.75 * row / box.height));
  }
  canvas.restore();
}

/// A slot cut in the dial: any closed [shape], empty.
void slot(Canvas canvas, StreamlineThemeData theme, Path shape) {
  final c = theme.colors;
  final floor = Color.lerp(c.dial, c.slot, c.isLight ? .06 : .45)!;
  final lip = c.highlight.withValues(alpha: c.isLight ? .6 : .12);
  canvas
    ..drawPath(shape.shift(const Offset(0, 1)), Paint()..color = lip)
    ..drawPath(shape, Paint()..color = Color.lerp(floor, c.well, .25)!)
    ..save()
    ..clipPath(shape)
    ..drawPath(shape.shift(const Offset(0, 1.4)), Paint()..color = floor)
    ..restore();
}

/// Glass in a slot: any closed [shape], lit along the middle of [around], the
/// slot's box. For a [ring] of that thickness it is the ring's circle.
void glass(
  Canvas canvas,
  StreamlineThemeData theme,
  Path shape,
  Color color, {
  Rect? around,
  double? ring,
}) {
  final edge = Color.lerp(color, theme.colors.well, .1)!;
  final heart = color.withValues(
    red: .7 * color.r + .3,
    green: .7 * color.g + .3,
    blue: .7 * color.b + .3,
  );
  final colors = [edge, color, heart, color, edge];
  const at = [0.0, .22, .5, .78, 1.0];
  final box = around ?? shape.getBounds(), lies = box.width > box.height;
  final light = ring != null
      ? RadialGradient(
          colors: colors,
          stops: [for (final t in at) 1 - (1 - t) * 2 * ring / box.width],
        )
      : LinearGradient(
          begin: lies ? Alignment.topCenter : Alignment.centerLeft,
          end: lies ? Alignment.bottomCenter : Alignment.centerRight,
          colors: colors,
          stops: at,
        );
  canvas.drawPath(shape, Paint()..shader = light.createShader(box));
}

/// The needle that marks now, hung from a pin at [top].
void needle(Canvas canvas, StreamlineThemeData theme, Offset top, Offset foot) {
  final c = theme.colors, way = foot - top, off = const Offset(1.6, 1.6);
  final half = Offset(way.dy, -way.dx) * (2 / way.distance);
  trace(canvas, [top + off, foot + off], c.well.withValues(alpha: .26), 2);
  trace(canvas, [top, foot], c.accent, 2);
  trace(canvas, [top - half, top + half], c.inkSoft, 6);
  trace(canvas, [top - half, top + half], c.highlight, 3);
}

Paint _pen(Color color, double width) => Paint()
  ..style = PaintingStyle.stroke
  ..strokeCap = StrokeCap.round
  ..strokeJoin = StrokeJoin.round
  ..strokeWidth = width
  ..color = color;
```

- A slot is 30 wide at most, its corners 6. The glass is 2 clear of its sides, its corners 4.
- A ring is a slot all round, 8 to 18 thick, a pie's a seventh of its width. Its glass has flat ends, now is a needle
  across it, the figure stands in the middle.
- Points 22 apart or more have a dot of radius 3.6 on one of 5.6 in `theme.colors.dial`.

## Words

- Large figure: `theme.textTheme.title`. Label above it: `theme.textTheme.small`, soft by itself.
- A scale: the same, 12 below the drawing.
- Figures have `FontFeature.tabularFigures()`.

## Foreign here

- An even tint: an area is dots, a block is lit glass.
- Chrome of your own: the card brings the rim.
- A square corner, a dash, an upright grid.
- Words on glass.

## One, whole

```dart
import 'package:streamline_ui/streamline_ui.dart';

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
    final theme = StreamlineTheme.of(context), type = theme.textTheme;
    final teal = streamlineSeriesInk(context, 0);
    const figures = [FontFeature.tabularFigures()];
    return Semantics(
      label: semanticLabel,
      excludeSemantics: true,
      child: StreamlineCard(
        style: StreamlineStyle(
          backgroundColor: WidgetStatePropertyAll(theme.colors.dial),
          borderRadius: WidgetStatePropertyAll(
            BorderRadius.circular(theme.shapes.field),
          ),
        ),
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(label, style: type.small),
            Text(figure, style: type.title.copyWith(fontFeatures: figures)),
            const SizedBox(height: 16),
            Transform.flip(
              flipX: Directionality.of(context) == TextDirection.rtl,
              child: CustomPaint(
                size: const Size.fromHeight(30),
                painter: _DayPainter(this, theme, teal),
              ),
            ),
            const SizedBox(height: 12),
            ScaleWords({
              for (var h = 6; h <= 22; h += 2) (h - 6) / 16: '$h',
            }, style: type.small.copyWith(fontFeatures: figures)),
          ],
        ),
      ),
    );
  }
}

class _DayPainter extends CustomPainter {
  const _DayPainter(this.day, this.theme, this.teal);

  final DayStrip day;
  final StreamlineThemeData theme;
  final Color teal;

  @override
  void paint(Canvas canvas, Size size) {
    final c = theme.colors, box = Offset.zero & size;
    double x(double hour) => size.width * (hour - 6) / 16;
    Path round(Rect box, double corner) =>
        Path()..addRRect(RRect.fromRectAndRadius(box, Radius.circular(corner)));
    void pane((double, double) s, Color color) {
      final at = Rect.fromLTRB(x(s.$1), 2, x(s.$2), size.height - 2);
      glass(canvas, theme, round(at, 4), color, around: box);
    }

    slot(canvas, theme, round(box, 6));
    for (final hours in day.taken) {
      pane(hours, teal);
    }
    pane(day.chosen, c.isLight ? c.accent : c.litAccent);
    final top = Offset(x(day.now), -7), foot = Offset(top.dx, size.height + 4);
    needle(canvas, theme, top, foot);
  }

  @override
  bool shouldRepaint(_DayPainter old) =>
      old.day != day || old.theme != theme || old.teal != teal;
}
```
