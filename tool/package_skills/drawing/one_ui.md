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

## One, whole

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
