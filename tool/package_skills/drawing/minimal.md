## What it stands on

The page: no card, no panel, no frame around the plot. Its base is one thin line. Only an amount of a whole has a track, a
slim bar in the grey of that line.

## Colours

- Main shape: `minimalChartPalette(theme).first`, the text's colour, softer in dark mode. No accent
  colour: `theme.colors.primary` is for what can be pressed or dragged.
- A second and a third kind: `minimalChartPalette(theme)[1]` and `minimalChartPalette(theme)[2]`, greys too.
- Chosen: `theme.colors.foreground`, and all others beside it `theme.colors.textTertiary`. Where nothing is chosen, the
  highest one stands out like that.
- Empty part: `theme.colors.border`. An empty cell in dark mode: `theme.colors.borderStrong`.
- Now: a needle in `theme.colors.foreground`. On a cell it is a border 1.5 wide, inside the edge.
- Good: `theme.colors.success`. Late or low: `theme.colors.warning`. Bad: `theme.colors.destructive`. As text they are
  `theme.colors.successText`, `theme.colors.warningText` and `theme.colors.destructiveText`.
- Grid and base: `theme.colors.border`. Marks of a scale: `theme.colors.borderStrong`, the numbered ones
  `theme.colors.mutedForeground`. A guide: `theme.colors.textTertiary`.
- Text: `theme.colors.foreground` for numbers, `theme.colors.mutedForeground` for the rest.

## Line, ends, corners, fill

Flat areas and thin lines. These three draw all of it:

```dart
/// A flat area: a [box] with the theme's corners, square at the bottom when it
/// is [standing] on the base, or any closed [shape]. [under] a curve: a tint.
void filled(
  Canvas canvas,
  MinimalThemeData theme,
  Color color, {
  Rect? box,
  Path? shape,
  bool standing = false,
  bool under = false,
}) {
  final top = Radius.circular(theme.smallRadius / 2);
  final foot = standing ? Radius.zero : top;
  final area =
      shape ??
      (Path()..addRRect(
        RRect.fromRectAndCorners(
          box!,
          topLeft: top,
          topRight: top,
          bottomLeft: foot,
          bottomRight: foot,
        ),
      ));
  final ink = under ? color.withValues(alpha: .1) : color;
  canvas.drawPath(area, Paint()..color = ink);
}

/// A line from point to point. Wide: curve 1.6, needle 2, mark 1, all others
/// theme.hairline, which is 0 in a theme without lines.
void drawn(Canvas canvas, List<Offset> points, Color color, double width) {
  if (width <= 0) return;
  canvas.drawPath(
    Path()..addPolygon(points, false),
    Paint()
      ..style = PaintingStyle.stroke
      ..strokeCap = points.length > 2 ? StrokeCap.round : StrokeCap.butt
      ..strokeJoin = StrokeJoin.round
      ..strokeWidth = width
      ..color = color,
  );
}

/// A ring inside [box], or the part of it [from] here [to] there, in turns
/// from the top. Its ends are flat.
void ringed(
  Canvas canvas,
  Rect box,
  Color color,
  double width, {
  double from = 0,
  double to = 1,
}) => canvas.drawArc(
  box.deflate(width / 2),
  (from - .25) * 2 * math.pi,
  (to - from) * 2 * math.pi,
  false,
  Paint()
    ..style = PaintingStyle.stroke
    ..strokeWidth = width
    ..color = color,
);
```

- A bar is .6 of its step wide, 12 at most. Zero has none.
- A strip is 8 high, its pieces 2 apart. One amount alone is 6 high, its shape
  `theme.shapes.pill.getOuterPath(…)`.
- Marks hang from the strip: 7 long, the numbered ones 14. The needle is 18 long.
- Cells are square, 2 apart, in four steps from the empty colour to `theme.colors.foreground`.
- A curve has no points. The picked one is a ring of radius 4, 2 wide, in the curve's colour, `theme.colors.card`
  inside, with a guide as high as the plot. Where a curve stands now it ends in a disc of radius 2.2.
- A ring of shares is 22 wide at 168 across, its pieces 2 apart.
- A ring or an arc for one amount is a hairline in `theme.colors.borderStrong`. The part reached lies on it, 3 wide, in
  `theme.colors.foreground`. An arc is open at the bottom for a quarter turn. Now is a disc of radius 8 on it, in
  `theme.colors.background`, its border 1 wide in `theme.colors.foreground`.

## Words

- Large number: `theme.text.giant`, once on a page. In a ring `theme.text.figure`, on a dial `theme.text.h2`.
- Label, above the number: `theme.text.label`, in capitals by `upperCaseFor(…, Localizations.maybeLocaleOf(context))`.
- A scale: `theme.countFigure.c(theme.colors.mutedForeground)`, 6 off the drawing. The chosen one's text is
  `theme.countFigure.medium.c(theme.colors.foreground)`.

## Foreign here

- The accent on a shape, or a hue where a grey tells two kinds apart.
- A gradient, a shadow, a pattern, a panel behind.
- A line up the side: the grid has horizontal lines only.
- A curve made smooth, or a dot on every point.
- A bar wider than 12, a strip higher than 8.

## One, whole

```dart
import 'package:minimal_ui/minimal_parts.dart';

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
    final theme = context.minimalTheme;
    final heading = upperCaseFor(label, Localizations.maybeLocaleOf(context));
    final tick = theme.countFigure.c(theme.colors.mutedForeground);
    return Semantics(
      label: semanticLabel,
      excludeSemantics: true,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(heading, style: theme.text.label),
          const SizedBox(height: MinimalSpacing.s4),
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: AlignmentDirectional.centerStart,
            child: Text(figure, style: theme.text.giant),
          ),
          const SizedBox(height: MinimalSpacing.s16),
          Transform.flip(
            flipX: Directionality.of(context) == TextDirection.rtl,
            child: CustomPaint(
              size: const Size.fromHeight(26),
              painter: _DayPainter(this, theme),
            ),
          ),
          const SizedBox(height: 6),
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
  final MinimalThemeData theme;

  @override
  void paint(Canvas canvas, Size size) {
    final c = theme.colors;
    double x(double hour) => size.width * (hour - 6) / 16;
    filled(canvas, theme, c.border, box: Rect.fromLTRB(0, 0, size.width, 8));
    void piece((double, double) s, Color color) {
      final box = Rect.fromLTRB(x(s.$1), 0, x(s.$2), 8);
      filled(canvas, theme, color, box: box);
    }

    for (final hours in day.taken) {
      piece(hours, c.textTertiary);
    }
    piece(day.chosen, c.foreground);
    for (var h = 6; h <= 22; h++) {
      final top = Offset(x(h.toDouble()), 12), long = h.isEven;
      final color = long ? c.mutedForeground : c.borderStrong;
      final foot = top + Offset(0, long ? 14 : 7);
      drawn(canvas, [top, foot], color, 1);
    }
    final now = Offset(x(day.now), -5);
    drawn(canvas, [now, now + const Offset(0, 18)], c.foreground, 2);
  }

  @override
  bool shouldRepaint(_DayPainter old) => old.day != day || old.theme != theme;
}
```
