## What it stands on

The flat face of a `HyperCard`. The drawing adds no panel, frame or ground. Its greys go with what lies under it, and
inside the card `HyperGround.of(context)` knows what that is.

## Colours

- Main shape: `theme.feel.accent ?? theme.colors.accent`. Where one of many is chosen, or is today, it alone has it. The
  others are `theme.colors.bars`, but `theme.colors.mark` on a grey strip.
- A second kind: `theme.colors.warning`, the nearest to the charts' own orange. A third: `theme.colors.success`.
- Empty part: `HyperGround.of(context).trackColor(theme.colors)`.
- How much, cell by cell: `Color.lerp(HyperGround.of(context).fillColor(theme.colors), theme.colors.accent, …)`, from .1
  to 1. A cell without a figure is only a hairline in `theme.colors.rule`.
- Now: a line in `theme.colors.ink`. On a curve it is a `knob` on a guide in `theme.colors.mark`.
- Good: `theme.colors.success`. Late or low: `theme.colors.warning`. Bad: `theme.colors.danger`.
- Grid: `dotted`, in `theme.colors.wash`.
- Words: `theme.colors.ink` for figures, `theme.colors.inkMuted` for names, `theme.colors.inkFaint` on a scale.

## Line, ends, corners, fill

Everything is flat, and every end is round. These four draw it:

```dart
/// A flat area without an edge: a [box] with round ends, or any closed
/// [shape]. [under] a curve it fades out towards its foot.
void filled(
  Canvas canvas,
  HyperThemeData theme,
  Color color, {
  Rect? box,
  Path? shape,
  bool under = false,
}) {
  final rect = box ?? shape!.getBounds(), paint = Paint()..color = color;
  if (under) {
    paint.shader = LinearGradient(
      begin: Alignment.topCenter,
      end: Alignment.bottomCenter,
      colors: [color.withValues(alpha: .4), color.withValues(alpha: 0)],
    ).createShader(rect);
  }
  final end = theme.feel.corners == 0 ? 0.0 : rect.shortestSide / 2;
  final piece = RRect.fromRectAndRadius(rect, Radius.circular(end));
  canvas.drawPath(shape ?? (Path()..addRRect(piece)), paint);
}

/// A line along [path], through points Path()..addPolygon(points, false).
/// Wide: guide 1, now 2, curve 2.5, ring and arc 14.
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

/// A line of the scale, level or upright: fine dots, close together.
void dotted(Canvas canvas, HyperColors colors, Offset from, Offset to) {
  final dots = Path(), length = (to - from).distance;
  final dot = from.dy == to.dy ? const Size(1, .7) : const Size(.7, 1);
  for (var at = 0.0; at < length; at += 2) {
    dots.addRect(Offset.lerp(from, to, at / length)! & dot);
  }
  final ink = colors.wash.withValues(alpha: colors.isDark ? .24 : .16);
  canvas.drawPath(dots.shift(-dot.center(Offset.zero)), Paint()..color = ink);
}

/// The point that counts on a curve, with a hole that shows the [ground].
void knob(Canvas canvas, Offset at, Color color, Color ground) => canvas
  ..drawCircle(at, 4.6, Paint()..color = color)
  ..drawCircle(at, 2, Paint()..color = ground);
```

- Bars are 18 wide at most; those of one group 12, and 3 apart. Nought is a stub 6 high.
- A strip is 28 thick, a meter 6, a bar of several parts 18. Its parts touch, and only the bar's two ends are round.
- A ring or an arc is 14 wide with round ends, on a whole one in the empty part's grey. An arc is open at the foot,
  270°. Now is where the accent ends. To mark it the ring is 28 wide, and a disc of 20 in `theme.colors.knob` lies on
  that end. Where low or high begins, a gap of 3 cuts both.
- Cells are 24 high, 4 apart, with corners of 7. The one of now is 3 larger all round, with a line of 2 in
  `theme.colors.ink`.
- Lines go straight from point to point. A second one is dashed, 8 long and 6.5 apart.
- The ground's colour: `HyperGround.of(context).cardColor(theme.colors)`, on the bare page `theme.colors.page`.

## Words

- Large figure: `theme.textTheme.display`, once to a page. In a ring `theme.textTheme.headline`, its name below it.
- Label, above the figure: `theme.textTheme.secondary`, muted by itself.
- A scale: `theme.textTheme.secondary.apply(fontSizeFactor: .8)` in `theme.colors.inkFaint`, 8 below the drawing.
  Figures of the height stand at its end, 11 off.
- Figures that stand in a row or change have `FontFeature.tabularFigures()`.

## Foreign here

- An axis, a grid in both directions or in whole lines.
- A square end on a bar, a strip or an arc.
- A line round a shape: only a cell has one.
- A shadow, a shine, a gradient. Only the area under a curve fades.
- The accent on two things when one of them is chosen.
- A curve rounded off between its points.

## One, whole

```dart
import 'package:hyper_design_ui/hyper_design_ui.dart';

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
    final theme = HyperTheme.of(context), type = theme.textTheme;
    final tick = type.secondary
        .apply(fontSizeFactor: .8, color: theme.colors.inkFaint)
        .copyWith(fontFeatures: const [FontFeature.tabularFigures()]);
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
          const SizedBox(height: 16),
          Transform.flip(
            flipX: Directionality.of(context) == TextDirection.rtl,
            child: CustomPaint(
              size: const Size.fromHeight(36), // 28, and 8 down to the words
              painter: _DayPainter(this, theme, HyperGround.of(context)),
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
  const _DayPainter(this.day, this.theme, this.ground);

  final DayStrip day;
  final HyperThemeData theme;
  final HyperGroundKind ground;

  @override
  void paint(Canvas canvas, Size size) {
    final c = theme.colors;
    double x(double hour) => size.width * (hour - 6) / 16;
    Rect span((double, double) s) => Rect.fromLTRB(x(s.$1), 0, x(s.$2), 28);
    filled(canvas, theme, ground.trackColor(c), box: span((6, 22)));
    for (final hours in day.taken) {
      filled(canvas, theme, c.mark, box: span(hours));
    }
    final accent = theme.feel.accent ?? c.accent;
    filled(canvas, theme, accent, box: span(day.chosen));
    final now = Path()
      ..moveTo(x(day.now), -3)
      ..lineTo(x(day.now), 31);
    lined(canvas, now, c.ink, width: 2);
  }

  @override
  bool shouldRepaint(_DayPainter old) =>
      old.day != day || old.theme != theme || old.ground != ground;
}
```
