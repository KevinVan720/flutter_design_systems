import 'dart:math' as math;

import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../face/face.dart';
import '../face/ground.dart';
import '../face/surface.dart';
import 'common.dart';
import 'scroll_area.dart';

// What the charts share. Not exported.

/// The colour of series [index]: the accent for the first, then one that stands
/// apart from those before it.
Color hyperSeriesColor(HyperPart part, int index) {
  if (index % 5 == 0) return part.look.backgroundColor ?? part.accent;
  final set = part.colors.isDark ? _onDark : _onLight;
  return set[index % 5 - 1];
}

const _onLight = [
  Color(0xFFF08A00),
  Color(0xFF12A594),
  Color(0xFF8B62E8),
  Color(0xFFDB4C7E),
];
const _onDark = [
  Color(0xFFFFA733),
  Color(0xFF2FC7B4),
  Color(0xFFA98BF5),
  Color(0xFFEF7BA3),
];

/// The colour of what a chart stands on.
Color hyperChartGround(HyperPart part) => part.ground == HyperGroundKind.page
    ? part.colors.page
    : part.ground.cardColor(part.colors);

/// The small figures and names round a plot.
TextStyle hyperChartLabels(HyperPart part) => part.text(
  part.theme.textTheme.secondary.copyWith(
    fontSize: 11,
    height: 14 / 11,
    fontFeatures: const [FontFeature.tabularFigures()],
  ),
  part.ink(part.isStrong ? part.colors.inkMuted : part.colors.inkFaint),
);

/// A bar or a cell of a chart that is picked, faded in over the others.
class HyperPickedPiece extends StatelessWidget {
  /// A piece at [rect].
  const HyperPickedPiece({
    super.key,
    required this.rect,
    required this.part,
    required this.face,
  });

  /// Where it stands in its chart's stack.
  final Rect rect;

  /// The chart, with its levers.
  final HyperPart part;

  /// Its face.
  final HyperFace face;

  @override
  Widget build(BuildContext context) => Positioned.fromRect(
    rect: rect,
    child: HyperFadeIn(
      child: HyperSurface(
        face: face,
        feel: part.feel,
        child: const SizedBox.expand(),
      ),
    ),
  );
}

/// [child] over a chart, faded in where it appears; pointers go through it.
class HyperFadeIn extends StatelessWidget {
  /// Fades [child] in.
  const HyperFadeIn({super.key, required this.child});

  /// What appears.
  final Widget child;

  @override
  Widget build(BuildContext context) => IgnorePointer(
    child: TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: rawReduceMotionOf(context)
          ? Duration.zero
          : const Duration(milliseconds: 140),
      curve: Curves.easeOut,
      builder: (context, shown, child) => Opacity(opacity: shown, child: child),
      child: child,
    ),
  );
}

/// One line of a readout: a mark, a name and a value.
@immutable
class HyperReadoutRow {
  /// [value] of [label], with [mark] before it.
  const HyperReadoutRow({this.mark, this.label, required this.value});

  /// The mark of its series.
  final Widget? mark;

  /// Its name.
  final String? label;

  /// Its value in words.
  final String value;
}

/// The line round a plot that has the keyboard's focus, clear of the words
/// round it.
class HyperPlotFocus extends StatelessWidget {
  /// A line round [plot] while [part] has the focus.
  const HyperPlotFocus({super.key, required this.part, required this.plot});

  /// The chart, with its states.
  final HyperPart part;

  /// Where the marks stand in the chart's stack.
  final Rect plot;

  @override
  Widget build(BuildContext context) => Positioned.fromRect(
    rect: plot.inflate(5),
    child: IgnorePointer(
      child: HyperFocusFrame(
        part: part,
        radius: 14,
        child: const SizedBox.expand(),
      ),
    ),
  );
}

/// The words of a picked point on a small panel over the chart, which lets
/// the pointer through.
class HyperReadout extends StatelessWidget {
  /// [rows] under [title], over [anchor] in the chart's stack, or beside it
  /// where there is no room over it.
  const HyperReadout({
    super.key,
    required this.part,
    required this.anchor,
    required this.gap,
    required this.title,
    required this.rows,
  });

  /// The chart.
  final HyperPart part;

  /// The mark it speaks of.
  final Rect anchor;

  /// How far from [anchor] it stands.
  final double gap;

  /// The point's place along x.
  final String title;

  /// Its values.
  final List<HyperReadoutRow> rows;

  @override
  Widget build(BuildContext context) {
    final c = part.colors;
    final text = part.theme.textTheme.secondary;
    final quiet = text.copyWith(color: c.inkMuted);
    final value = text.copyWith(
      color: c.ink,
      fontVariations: const [FontVariation.weight(560)],
      fontFeatures: const [FontFeature.tabularFigures()],
    );
    return Positioned.fill(
      child: IgnorePointer(
        child: ExcludeSemantics(
          child: CustomSingleChildLayout(
            delegate: _Over(anchor, gap, part.direction),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 260),
              child: HyperSurface(
                face: HyperFace(
                  fill: c.menu,
                  material: HyperMaterial.glass,
                  radius: 14 * part.feel.corners!,
                  smooth: HyperFace.soft,
                  lift: HyperLift.low,
                ),
                feel: part.feel,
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
class HyperChartLegend extends StatelessWidget {
  /// The names in [entries].
  const HyperChartLegend({
    super.key,
    required this.part,
    required this.entries,
  });

  /// The chart.
  final HyperPart part;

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
                    part.theme.textTheme.secondary.copyWith(fontSize: 13),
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

/// The mark of a column, a slice or a cell: a small disc in its colour.
class HyperSwatch extends StatelessWidget {
  /// A disc of [color].
  const HyperSwatch(this.color, {super.key});

  /// Its colour.
  final Color color;

  @override
  Widget build(BuildContext context) => SizedBox.square(
    dimension: 8,
    child: DecoratedBox(
      decoration: BoxDecoration(color: color, shape: BoxShape.circle),
    ),
  );
}

/// Writes [words] in [style] at [at]: [along] and [across] say which part of
/// the words stands there, 0 their start and 1 their end.
void hyperDrawWords(
  Canvas canvas,
  TextPainter words,
  Offset at, {
  double along = 0.5,
  double across = 0.5,
}) => words.paint(
  canvas,
  at - Offset(words.width * along, words.height * across),
);
