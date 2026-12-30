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

## One, whole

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
