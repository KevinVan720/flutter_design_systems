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

/// The colour of the series with [index].
Color antSeriesColor(AntPart part, int index) {
  if (index == 0) {
    if (part.look.backgroundColor case final own?) return own;
  }
  return _colors[index % _colors.length];
}

/// The opacity of the others while one stands out.
const double antFaded = 0.35;

/// The curve of a chart when it appears.
const Curve antDrawIn = Curves.ease;

/// The style of the small texts around a chart.
TextStyle antChartLabels(AntPart part) => part.text(
  part.type.base.copyWith(fontSize: 12, height: 1.3),
  part.ink(part.colors.textTertiary),
);

/// The colour of the lines behind the marks.
Color antChartGrid(AntColors c) =>
    c.text.withValues(alpha: c.isDark ? 0.25 : 0.1);

/// Draws a dashed line in [color], such as those behind the marks.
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

/// Counts from 0 to 1 once, to draw a chart when it first appears. With reduced
/// motion it is 1 at once.
class AntDrawIn extends StatelessWidget {
  /// Draws in what [builder] builds.
  const AntDrawIn({super.key, required this.builder});

  /// Builds the chart; `drawn` goes from 0 to 1.
  final Widget Function(BuildContext context, double drawn) builder;

  @override
  Widget build(BuildContext context) => TweenAnimationBuilder<double>(
    tween: Tween(begin: 0, end: 1),
    duration: rawReduceMotionOf(context) ? Duration.zero : antSlow,
    curve: antDrawIn,
    builder: (context, drawn, _) => builder(context, drawn),
  );
}

/// A row of the box with the values.
@immutable
class AntReadoutRow {
  /// A row with [value].
  const AntReadoutRow({this.mark, this.label, required this.value});

  /// The colour sample of the series.
  final Widget? mark;

  /// The name of the series.
  final String? label;

  /// The value as text.
  final String value;
}

/// The focus ring around the area of a chart.
class AntPlotFocus extends StatelessWidget {
  /// A focus ring around [plot].
  const AntPlotFocus({super.key, required this.part, required this.plot});

  /// The chart, with its states.
  final AntPart part;

  /// The area of the chart without the texts.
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

/// The box with the values of the picked point.
class AntReadout extends StatelessWidget {
  /// A box with [title] and [rows], above [anchor], or beside it when there is
  /// no space.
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

  /// Where the picked point is.
  final Rect anchor;

  /// The space between [anchor] and the box.
  final double gap;

  /// The value of x as text.
  final String title;

  /// The values.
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

/// The names of the series of a chart, each with a colour sample.
class AntChartLegend extends StatelessWidget {
  /// The names in [entries].
  const AntChartLegend({super.key, required this.part, required this.entries});

  /// The chart.
  final AntPart part;

  /// A colour sample and a name for each series.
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

/// The colour sample of a series: a square, a short line or a dot.
class AntChartMark extends StatelessWidget {
  /// A mark in [color].
  const AntChartMark(
    this.color, {
    super.key,
    this.isLine = false,
    this.isDot = false,
  });

  /// The colour.
  final Color color;

  /// Whether it is a line.
  final bool isLine;

  /// Whether it is a dot.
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

/// Draws [words] at the point [at]. [along] and [across] say which point of the
/// text is there, from 0 for its start to 1 for its end.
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
