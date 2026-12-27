import 'dart:math' as math;

import 'package:flutter/widgets.dart';

import '../light/face.dart';
import '../light/ink.dart';
import '../light/lamps.dart';
import '../light/surface.dart';
import 'common.dart';
import 'select.dart' show backlitPlainEdge, backlitQuietLamp;
import 'scroll_area.dart';

// What the charts share. Not exported.

/// What series [index] of [count] is drawn with: the upper lamp's colour, then
/// the lower one's, each further series darker.
List<Color> backlitSeries(
  BacklitPart part,
  int index,
  int count, {
  double less = 0,
  int steps = 6,
}) {
  final c = part.colors, lamps = part.theme.lamps;
  // The upper lamp's colour, then the lower one's, each next one darker, so
  // that they are told apart without their colours too: on a dark wall towards
  // the opening, on a light one towards the ink.
  final mix = math.min(0.24 * index, 0.55 * index / math.max(1, count - 1));
  final dark = c.isDark ? c.open : c.ink;
  return [
    for (final color in backlitFilling(
      c,
      index.isEven
          ? lamps
          : BacklitLamps(upper: lamps.lower, lower: lamps.upper),
      part.effects,
      steps: steps,
    ))
      Color.lerp(Color.lerp(color, dark, mix), c.open, less)!,
  ];
}

/// The one colour that stands for series [index] of [count] beside its name.
Color backlitSeriesShade(
  BacklitPart part,
  int index,
  int count, {
  double less = 0,
}) => backlitSeries(part, index, count, less: less, steps: 3)[1];

/// The small figures and names round a plot.
TextStyle backlitChartLabels(BacklitPart part) => part.text(
  part.theme.textTheme.caption.copyWith(
    fontFeatures: const [FontFeature.tabularFigures()],
  ),
  part.ink(part.colors.inkMuted),
);

/// A piece of a chart with the light in it, faded in where it appears.
class BacklitLitPiece extends StatelessWidget {
  /// A piece at [rect] that looks like [face].
  const BacklitLitPiece({
    super.key,
    required this.rect,
    required this.part,
    required this.face,
  });

  /// Where it stands.
  final Rect rect;

  /// The chart it belongs to.
  final BacklitPart part;

  /// Its look.
  final BacklitFace face;

  @override
  Widget build(BuildContext context) => Positioned.fromRect(
    rect: rect,
    child: IgnorePointer(
      child: BacklitSurface(
        face: face,
        effects: part.effects,
        child: const SizedBox.expand(),
      ),
    ),
  );
}

/// One line of a readout: a mark, a name and a value.
@immutable
class BacklitReadoutRow {
  /// [value] of [label], with [mark] before it.
  const BacklitReadoutRow({this.mark, this.label, required this.value});

  /// The mark of its series.
  final Widget? mark;

  /// Its name.
  final String? label;

  /// Its value in words.
  final String value;
}

/// The line round a plot that has the keyboard's focus, clear of the words
/// round it.
class BacklitPlotFocus extends StatelessWidget {
  /// A line round [plot] while [part] has the focus.
  const BacklitPlotFocus({super.key, required this.part, required this.plot});

  /// The chart, with its states.
  final BacklitPart part;

  /// Where the marks stand in the chart's stack.
  final Rect plot;

  @override
  Widget build(BuildContext context) => Positioned.fromRect(
    rect: plot.inflate(5),
    child: IgnorePointer(
      child: BacklitFocusFrame(
        part: part,
        radius: 14,
        child: const SizedBox.expand(),
      ),
    ),
  );
}

/// The words of a picked point on a small panel over the chart, which lets
/// the pointer through.
class BacklitReadout extends StatelessWidget {
  /// [rows] under [title], over [anchor] in the chart's stack, or beside it
  /// where there is no room over it.
  const BacklitReadout({
    super.key,
    required this.part,
    required this.anchor,
    required this.gap,
    required this.title,
    required this.rows,
  });

  /// The chart.
  final BacklitPart part;

  /// The mark it speaks of.
  final Rect anchor;

  /// How far from [anchor] it stands.
  final double gap;

  /// The point's place along x.
  final String title;

  /// Its values.
  final List<BacklitReadoutRow> rows;

  @override
  Widget build(BuildContext context) {
    final c = part.colors;
    final text = part.theme.textTheme.secondary;
    final quiet = text.copyWith(color: c.inkMuted);
    final value = text.copyWith(
      color: c.ink,
      fontFeatures: const [FontFeature.tabularFigures()],
    );
    return Positioned.fill(
      child: IgnorePointer(
        child: ExcludeSemantics(
          child: CustomSingleChildLayout(
            delegate: _Over(anchor, gap, part.direction),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 260),
              child: BacklitSurface(
                face: BacklitFace(
                  fill: c.panel,
                  radius: 16,
                  gap: 12,
                  touch: 0,
                  lamp: part.isPlain ? null : backlitQuietLamp,
                  edge: backlitPlainEdge(part),
                ),
                over: c.wall,
                effects: part.effects,
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 15,
                    vertical: 10,
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      if (title.isNotEmpty) Text(title, style: quiet),
                      for (final row in rows)
                        Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            if (row.mark != null) ...[
                              row.mark!,
                              const SizedBox(width: 7),
                            ],
                            if (row.label != null) ...[
                              Flexible(child: Text(row.label!, style: quiet)),
                              const SizedBox(width: 12),
                            ],
                            Text(row.value, style: value),
                          ],
                        ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

// Places a readout over its mark, or where that has no room beside it, on the
// side the words run to first.
class _Over extends SingleChildLayoutDelegate {
  const _Over(this.anchor, this.gap, this.direction);

  final Rect anchor;
  final double gap;
  final TextDirection direction;

  @override
  BoxConstraints getConstraintsForChild(BoxConstraints constraints) =>
      BoxConstraints(maxWidth: constraints.maxWidth);

  @override
  Offset getPositionForChild(Size size, Size child) {
    double within(double at, double room) => math.max(0, math.min(at, room));
    final over = anchor.top - gap - child.height;
    if (over >= -12) {
      return Offset(
        within(anchor.center.dx - child.width / 2, size.width - child.width),
        over,
      );
    }
    final right = anchor.right + gap;
    final left = anchor.left - gap - child.width;
    final fitsRight = right + child.width <= size.width;
    final toRight = direction == TextDirection.ltr
        ? fitsRight || left < 0
        : left < 0 && fitsRight;
    return Offset(
      within(toRight ? right : left, size.width - child.width),
      within(anchor.top - 6, size.height - child.height),
    );
  }

  @override
  bool shouldRelayout(_Over old) =>
      old.anchor != anchor || old.gap != gap || old.direction != direction;
}

/// The names of a chart's series under it, each after its mark.
class BacklitChartLegend extends StatelessWidget {
  /// The names in [entries].
  const BacklitChartLegend({
    super.key,
    required this.part,
    required this.entries,
  });

  /// The chart.
  final BacklitPart part;

  /// A mark and a name for each series.
  final List<(Widget, String)> entries;

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
    child: Wrap(
      spacing: 22,
      runSpacing: 8,
      children: [
        for (final (mark, label) in entries)
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              mark,
              const SizedBox(width: 7),
              Flexible(
                child: Text(
                  label,
                  style: part.text(
                    part.theme.textTheme.secondary,
                    part.ink(part.colors.inkMuted),
                  ),
                ),
              ),
            ],
          ),
      ],
    ),
  );
}

/// The mark of a column, a slice or a cell: a small square in its colour.
class BacklitSwatch extends StatelessWidget {
  /// A square of [color].
  const BacklitSwatch(this.color, {super.key});

  /// Its colour.
  final Color color;

  @override
  Widget build(BuildContext context) => SizedBox.square(
    dimension: 12,
    child: DecoratedBox(
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(4),
      ),
    ),
  );
}

/// Writes [words] in [style] at [at]: [along] and [across] say which part of
/// the words stands there, 0 their start and 1 their end.
void backlitDrawWords(
  Canvas canvas,
  TextPainter words,
  Offset at, {
  double along = 0.5,
  double across = 0.5,
}) => words.paint(
  canvas,
  at - Offset(words.width * along, words.height * across),
);
