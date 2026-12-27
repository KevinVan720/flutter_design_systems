import 'dart:math' as math;

import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../surface/face.dart';
import '../surface/surface.dart';
import '../theme/palette.dart';
import '../theme/shape.dart';
import 'common.dart';

import 'scroll_area.dart';

// What the charts share. Not exported.

// The colours of a chart's series, in their order: Spectrum's twenty
// categorical ones.
const List<(SpectrumHue, int)> _categorical = [
  (SpectrumHue.indigo, 1100),
  (SpectrumHue.magenta, 900),
  (SpectrumHue.orange, 700),
  (SpectrumHue.blue, 700),
  (SpectrumHue.purple, 900),
  (SpectrumHue.pink, 700),
  (SpectrumHue.seafoam, 700),
  (SpectrumHue.fuchsia, 1000),
  (SpectrumHue.green, 1000),
  (SpectrumHue.celery, 700),
  (SpectrumHue.red, 700),
  (SpectrumHue.cyan, 1000),
  (SpectrumHue.silver, 1200),
  (SpectrumHue.turquoise, 1000),
  (SpectrumHue.cinnamon, 700),
  (SpectrumHue.yellow, 1000),
  (SpectrumHue.blue, 1000),
  (SpectrumHue.seafoam, 1000),
  (SpectrumHue.pink, 500),
  (SpectrumHue.red, 1200),
];

/// The colour of series [index].
Color spectrumSeriesColor(SpectrumPart part, int index) {
  if (index == 0) {
    if (part.look.backgroundColor case final own?) return own;
  }
  final (hue, step) = _categorical[index % _categorical.length];
  return part.colors.palette[hue][step];
}

/// How strong a mark is while another one is picked.
const double spectrumFaded = 0.2;

/// How a chart draws itself in the first time it shows.
const Curve spectrumDrawIn = Cubic(0.45, 0, 0.4, 1);

/// The small figures and names round a plot.
TextStyle spectrumChartLabels(SpectrumPart part) => part.text(
  part.type.ui.m.copyWith(
    fontSize: 14,
    height: 18 / 14,
    fontFeatures: const [FontFeature.tabularFigures()],
  ),
  part.ink(part.colors.subdued),
);

/// Counts from 0 to 1 once, as what it holds shows for the first time; there
/// from the start under Reduce Motion.
class SpectrumDrawIn extends StatelessWidget {
  /// Draws in what [builder] builds within [duration].
  const SpectrumDrawIn({
    super.key,
    required this.duration,
    required this.builder,
  });

  /// How long it takes.
  final Duration duration;

  /// Builds it at a share of the way.
  final Widget Function(BuildContext context, double drawn) builder;

  @override
  Widget build(BuildContext context) => TweenAnimationBuilder<double>(
    tween: Tween(begin: 0, end: 1),
    duration: rawReduceMotionOf(context) ? Duration.zero : duration,
    curve: spectrumDrawIn,
    builder: (context, drawn, _) => builder(context, drawn),
  );
}

/// One line of a readout: a mark, a name and a value.
@immutable
class SpectrumReadoutRow {
  /// [value] of [label], with [mark] before it.
  const SpectrumReadoutRow({this.mark, this.label, required this.value});

  /// The mark of its series.
  final Widget? mark;

  /// Its name.
  final String? label;

  /// Its value in words.
  final String value;
}

/// The ring round a plot that has the keyboard's focus, clear of the words
/// round it.
class SpectrumPlotFocus extends StatelessWidget {
  /// A ring round [plot] while [part] has the focus.
  const SpectrumPlotFocus({super.key, required this.part, required this.plot});

  /// The chart, with its states.
  final SpectrumPart part;

  /// Where the marks stand in the chart's stack.
  final Rect plot;

  @override
  Widget build(BuildContext context) => Positioned.fromRect(
    rect: plot.inflate(4),
    child: IgnorePointer(
      child: SpectrumFocusFrame(
        part: part,
        radius: 8,
        child: const SizedBox.expand(),
      ),
    ),
  );
}

/// The words of a picked point on a small piece over the chart, which lets the
/// pointer through.
class SpectrumReadout extends StatelessWidget {
  /// [rows] under [title], over [anchor] in the chart's stack, or beside it
  /// where there is no room over it.
  const SpectrumReadout({
    super.key,
    required this.part,
    required this.anchor,
    required this.gap,
    required this.title,
    required this.rows,
  });

  /// The chart.
  final SpectrumPart part;

  /// The mark it speaks of.
  final Rect anchor;

  /// How far from [anchor] it stands.
  final double gap;

  /// The point's place along x.
  final String title;

  /// Its values.
  final List<SpectrumReadoutRow> rows;

  @override
  Widget build(BuildContext context) {
    final c = part.colors;
    final text = part.type.ui.s;
    final quiet = text.copyWith(color: c.subdued);
    final value = spectrumWeight(text, 700).copyWith(
      color: c.body,
      fontFeatures: const [FontFeature.tabularFigures()],
    );
    return Positioned.fill(
      child: IgnorePointer(
        child: ExcludeSemantics(
          child: CustomSingleChildLayout(
            delegate: _Over(anchor, gap, part.direction),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 260),
              child: SpectrumSurface(
                face: SpectrumFace(
                  fill: c.layer2,
                  line: c.gray[200],
                  radius: part.corners.control,
                  elevation: SpectrumElevation.elevated,
                ),
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 8,
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    spacing: 2,
                    children: [
                      if (title.isNotEmpty) Text(title, style: quiet),
                      for (final row in rows)
                        Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            if (row.mark != null) ...[
                              row.mark!,
                              const SizedBox(width: 8),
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
class SpectrumChartLegend extends StatelessWidget {
  /// The names in [entries].
  const SpectrumChartLegend({
    super.key,
    required this.part,
    required this.entries,
  });

  /// The chart.
  final SpectrumPart part;

  /// A mark and a name for each series.
  final List<(Widget, String)> entries;

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
    child: RawWrap(
      spacing: 20,
      runSpacing: 8,
      children: [
        for (final (mark, label) in entries)
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              mark,
              const SizedBox(width: 8),
              Flexible(child: Text(label, style: spectrumChartLabels(part))),
            ],
          ),
      ],
    ),
  );
}

/// The mark of a series, a slice or a cell: a small square in its colour.
class SpectrumSwatch extends StatelessWidget {
  /// A square of [color].
  const SpectrumSwatch(this.color, {super.key, this.size = 16});

  /// Its colour.
  final Color color;

  /// Its side.
  final double size;

  @override
  Widget build(BuildContext context) => SizedBox.square(
    dimension: size,
    child: DecoratedBox(
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(size * 0.225),
      ),
    ),
  );
}

/// Writes [words] at [at]: [along] and [across] say which part of the words
/// stands there, 0 their start and 1 their end.
void spectrumDrawWords(
  Canvas canvas,
  TextPainter words,
  Offset at, {
  double along = 0.5,
  double across = 0.5,
}) => words.paint(
  canvas,
  at - Offset(words.width * along, words.height * across),
);
