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

## One, whole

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
