import 'dart:math' as math;

import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../surface/face.dart';
import '../surface/surface.dart';
import '../theme/colors.dart';
import 'common.dart';

// What the charts share. Not exported.

// The colours of a chart's series, in their order.
const List<Color> _colors = [
  Color(0xFF1783FF),
  Color(0xFF00C9C9),
  Color(0xFFF0884D),
  Color(0xFFD580FF),
  Color(0xFF7863FF),
  Color(0xFF60C42D),
  Color(0xFFBD8F24),
  Color(0xFFFF80CA),
  Color(0xFF2491B3),
  Color(0xFF17C76F),
  Color(0xFFAABA01),
  Color(0xFFBC7CFC),
  Color(0xFF237CBC),
  Color(0xFF2DE379),
  Color(0xFFCE8032),
  Color(0xFFFF7AF4),
  Color(0xFF545FD3),
  Color(0xFFAFE410),
  Color(0xFFD8C608),
  Color(0xFFFFA1E0),
];

/// The colour of series [index].
Color antSeriesColor(AntPart part, int index) {
  if (index == 0) {
    if (part.look.backgroundColor case final own?) return own;
  }
  return _colors[index % _colors.length];
}

/// How strong a mark is beside one that stands out.
const double antFaded = 0.35;

/// How a chart draws itself in the first time it shows.
const Curve antDrawIn = Curves.ease;

/// The small figures and names round a plot.
TextStyle antChartLabels(AntPart part) => part.text(
  part.type.base.copyWith(fontSize: 12, height: 1.3),
  part.ink(part.colors.textTertiary),
);

/// The colour of the lines behind the marks.
Color antChartGrid(AntColors c) =>
    c.text.withValues(alpha: c.isDark ? 0.25 : 0.1);

/// A dashed line, as those behind the marks.
void antDrawGrid(Canvas canvas, Offset from, Offset to, Color color) {
  final way = to - from;
  final length = way.distance;
  if (length == 0) return;
  final paint = Paint()
    ..color = color
    ..strokeWidth = 0.5;
  for (var at = 0.0; at < length; at += 7) {
    canvas.drawLine(
      from + way * (at / length),
      from + way * (math.min(at + 3, length) / length),
      paint,
    );
  }
}

/// Counts from 0 to 1 once, as what it holds shows for the first time; there
/// from the start under Reduce Motion.
class AntDrawIn extends StatelessWidget {
  /// Draws in what [builder] builds.
  const AntDrawIn({super.key, required this.builder});

  /// Builds it at a share of the way.
  final Widget Function(BuildContext context, double drawn) builder;

  @override
  Widget build(BuildContext context) => TweenAnimationBuilder<double>(
    tween: Tween(begin: 0, end: 1),
    duration: rawReduceMotionOf(context) ? Duration.zero : antSlow,
    curve: antDrawIn,
    builder: (context, drawn, _) => builder(context, drawn),
  );
}

/// One line of a readout: a mark, a name and a value.
@immutable
class AntReadoutRow {
  /// [value] of [label], with [mark] before it.
  const AntReadoutRow({this.mark, this.label, required this.value});

  /// The mark of its series.
  final Widget? mark;

  /// Its name.
  final String? label;

  /// Its value in words.
  final String value;
}

/// The ring round a plot that has the keyboard's focus, clear of the words
/// round it.
class AntPlotFocus extends StatelessWidget {
  /// A ring round [plot] while [part] has the focus.
  const AntPlotFocus({super.key, required this.part, required this.plot});

  /// The chart, with its states.
  final AntPart part;

  /// Where the marks stand in the chart's stack.
  final Rect plot;

  @override
  Widget build(BuildContext context) => Positioned.fromRect(
    rect: plot.inflate(4),
    child: IgnorePointer(
      child: part.surface(
        AntFace(
          fill: part.colors.container.withValues(alpha: 0),
          radius: part.corners.sm,
        ),
        child: const SizedBox.expand(),
      ),
    ),
  );
}

/// The words of a picked point on a small piece over the chart, which lets the
/// pointer through.
class AntReadout extends StatelessWidget {
  /// [rows] under [title], over [anchor] in the chart's stack, or beside it
  /// where there is no room over it.
  const AntReadout({
    super.key,
    required this.part,
    required this.anchor,
    required this.gap,
    required this.title,
    required this.rows,
  });

  /// The chart.
  final AntPart part;

  /// The mark it speaks of.
  final Rect anchor;

  /// How far from [anchor] it stands.
  final double gap;

  /// The point's place along x.
  final String title;

  /// Its values.
  final List<AntReadoutRow> rows;

  @override
  Widget build(BuildContext context) {
    final c = part.colors;
    final text = part.type.base.copyWith(fontSize: 12, height: 1.35);
    final quiet = text.copyWith(color: c.textTertiary);
    return Positioned.fill(
      child: IgnorePointer(
        child: ExcludeSemantics(
          child: CustomSingleChildLayout(
            delegate: _Over(anchor, gap, part.direction),
            child: ConstrainedBox(
              constraints: const BoxConstraints(minWidth: 120, maxWidth: 360),
              child: AntSurface(
                face: AntFace(
                  fill: c.isDark
                      ? const Color(0xF21F1F1F)
                      : const Color(0xF5FFFFFF),
                  radius: 4,
                  shadows: const [
                    BoxShadow(
                      color: Color(0x1F000000),
                      blurRadius: 10,
                      offset: Offset(0, 6),
                    ),
                  ],
                ),
                child: Padding(
                  padding: const EdgeInsets.all(12),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    spacing: 8,
                    children: [
                      if (title.isNotEmpty) Text(title, style: quiet),
                      for (final row in rows)
                        Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            if (row.mark != null) ...[
                              row.mark!,
                              const SizedBox(width: 4),
                            ],
                            if (row.label != null) ...[
                              Flexible(
                                child: Text(
                                  row.label!,
                                  style: text.copyWith(color: c.textSecondary),
                                ),
                              ),
                              const SizedBox(width: 30),
                            ],
                            Text(
                              row.value,
                              style: text.copyWith(color: c.text),
                            ),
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

/// The names of a chart's series over it, each after its mark.
class AntChartLegend extends StatelessWidget {
  /// The names in [entries].
  const AntChartLegend({super.key, required this.part, required this.entries});

  /// The chart.
  final AntPart part;

  /// A mark and a name for each series.
  final List<(Widget, String)> entries;

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
    child: Wrap(
      spacing: 12,
      runSpacing: 4,
      children: [
        for (final (mark, label) in entries)
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              mark,
              const SizedBox(width: 8),
              Flexible(
                child: Text(
                  label,
                  style: antChartLabels(part)
                      .copyWith(color: part.ink(part.colors.text)),
                ),
              ),
            ],
          ),
      ],
    ),
  );
}

/// The mark of a series, a slice or a cell: a small square in its colour, a
/// short line, or in a readout a dot.
class AntChartMark extends StatelessWidget {
  /// A mark in [color].
  const AntChartMark(
    this.color, {
    super.key,
    this.isLine = false,
    this.isDot = false,
  });

  /// Its colour.
  final Color color;

  /// Whether it is a line.
  final bool isLine;

  /// Whether it is round.
  final bool isDot;

  @override
  Widget build(BuildContext context) => SizedBox(
    width: isLine ? 5 : 8,
    height: isLine ? 1 : 8,
    child: DecoratedBox(
      decoration: BoxDecoration(
        color: color,
        borderRadius: isDot ? BorderRadius.circular(4) : null,
      ),
    ),
  );
}

/// Writes [words] at [at]: [along] and [across] say which part of the words
/// stands there, 0 their start and 1 their end.
void antDrawWords(
  Canvas canvas,
  TextPainter words,
  Offset at, {
  double along = 0.5,
  double across = 0.5,
}) => words.paint(
  canvas,
  at - Offset(words.width * along, words.height * across),
);
