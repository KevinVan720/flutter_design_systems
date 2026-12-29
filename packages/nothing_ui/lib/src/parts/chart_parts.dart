import 'dart:math' as math;

import 'package:flutter/widgets.dart';

import '../surface/face.dart';
import '../surface/surface.dart';
import '../theme/colors.dart';
import 'common.dart';
import 'scroll_area.dart';

// What the charts share. Not exported.

/// The grey of series [index] of [count]: the first is the ink and the last is
/// nearest to the page.
Color nothingSeriesShade(NothingColors c, int index, int count) {
  if (count < 2) return c.ink;
  return Color.lerp(c.ink, c.inkFaint, (index % count) / (count - 1))!;
}

/// The small figures and names round a plot.
TextStyle nothingChartLabels(NothingPart part) => part.text(
  part.type.caption.copyWith(
    fontFeatures: const [FontFeature.tabularFigures()],
  ),
  part.ink(part.colors.inkMuted),
);

/// One line of a readout: a mark, a name and a value.
@immutable
class NothingReadoutRow {
  /// [value] of [label], with [mark] before it.
  const NothingReadoutRow({this.mark, this.label, required this.value});

  /// The mark of its series.
  final Widget? mark;

  /// Its name.
  final String? label;

  /// Its value in words.
  final String value;
}

/// The line round a plot that has the keyboard's focus, clear of the words
/// round it.
class NothingPlotFocus extends StatelessWidget {
  /// A line round [plot] while [part] has the focus.
  const NothingPlotFocus({super.key, required this.part, required this.plot});

  /// The chart, with its states.
  final NothingPart part;

  /// Where the marks stand in the chart's stack.
  final Rect plot;

  @override
  Widget build(BuildContext context) => Positioned.fromRect(
    rect: plot.inflate(5),
    child: IgnorePointer(
      child: NothingFocusFrame(
        part: part,
        radius: math.min(12, part.corners.card),
        child: const SizedBox.expand(),
      ),
    ),
  );
}

/// The words of a picked point on a small panel over the chart, which lets
/// the pointer through.
class NothingReadout extends StatelessWidget {
  /// [rows] under [title], over [anchor] in the chart's stack, or beside it
  /// where there is no room over it.
  const NothingReadout({
    super.key,
    required this.part,
    required this.anchor,
    required this.gap,
    required this.title,
    required this.rows,
  });

  /// The chart.
  final NothingPart part;

  /// The mark it speaks of.
  final Rect anchor;

  /// How far from [anchor] it stands.
  final double gap;

  /// The point's place along x.
  final String title;

  /// Its values.
  final List<NothingReadoutRow> rows;

  @override
  Widget build(BuildContext context) {
    final c = part.colors;
    final text = part.type.secondary;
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
              child: NothingSurface(
                face: NothingFace(
                  fill: c.menu,
                  line: part.openEdge,
                  radius: math.min(12, part.corners.menu),
                  lift: 16,
                ),
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 9,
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
class NothingChartLegend extends StatelessWidget {
  /// The names in [entries].
  const NothingChartLegend({
    super.key,
    required this.part,
    required this.entries,
  });

  /// The chart.
  final NothingPart part;

  /// A mark and a name for each series.
  final List<(Widget, String)> entries;

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
    child: Wrap(
      spacing: 18,
      runSpacing: 6,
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
                    part.type.secondary,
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

/// The mark of a column, a slice or a cell: a dot in its grey.
class NothingSwatch extends StatelessWidget {
  /// A dot of [color].
  const NothingSwatch(this.color, {super.key});

  /// Its grey.
  final Color color;

  @override
  Widget build(BuildContext context) => SizedBox.square(
    dimension: 10,
    child: DecoratedBox(
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(5),
      ),
    ),
  );
}

/// Writes [words] in [style] at [at]: [along] and [across] say which part of
/// the words stands there, 0 their start and 1 their end.
void nothingDrawWords(
  Canvas canvas,
  TextPainter words,
  Offset at, {
  double along = 0.5,
  double across = 0.5,
}) => words.paint(
  canvas,
  at - Offset(words.width * along, words.height * across),
);
