import 'dart:math' as math;

import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../light/face.dart';
import '../light/surface.dart';
import '../theme/colors.dart';
import 'common.dart';
import 'scroll_area.dart';

// What the charts share. Not exported.

/// The grey of series [index] of [count]: the first stands out most and the
/// last is nearest to the page. A series alone has the grey of a column.
Color auroraSeriesShade(AuroraColors c, int index, int count) {
  if (count < 2) return c.bar;
  final place = 1 - (index % count) / (count - 1);
  return Color.lerp(c.bar, c.ink, 0.1 + 0.5 * place)!;
}

/// The small figures and names round a plot.
TextStyle auroraChartLabels(AuroraPart part) => part.text(
  part.theme.textTheme.caption.copyWith(
    fontFeatures: const [FontFeature.tabularFigures()],
  ),
  part.ink(part.colors.inkMuted),
);

/// A piece of a chart with the light in it, faded in where it appears.
class AuroraLitPiece extends StatelessWidget {
  /// A lit piece at [rect].
  const AuroraLitPiece({
    super.key,
    required this.rect,
    required this.part,
    required this.face,
    this.clip,
    this.faceless = false,
  });

  /// Where it stands in its chart's stack.
  final Rect rect;

  /// The chart, with its levers.
  final AuroraPart part;

  /// Its face.
  final AuroraFace face;

  /// What is kept of it, in the chart's own coordinates; null, all of it.
  final Path? clip;

  /// Whether only the light is drawn and no face: over marks that are there
  /// already.
  final bool faceless;

  @override
  Widget build(BuildContext context) {
    final clip = this.clip;
    final dark = part.colors.isDark;
    Widget piece = AuroraSurface(
      face: faceless
          ? face.copyWith(
              fill: dark ? const Color(0xFF000000) : const Color(0xFFFFFFFF),
            )
          : face,
      effects: part.effects,
      child: const SizedBox.expand(),
    );
    if (faceless) {
      piece = ColorFiltered(
        colorFilter: ColorFilter.matrix(dark ? _onBlack : _onWhite),
        child: piece,
      );
    }
    if (clip != null) {
      piece = ClipPath(clipper: _Kept(clip.shift(-rect.topLeft)), child: piece);
    }
    return Positioned.fromRect(
      rect: rect,
      child: IgnorePointer(
        child: TweenAnimationBuilder<double>(
          tween: Tween(begin: 0, end: 1),
          duration: rawReduceMotionOf(context)
              ? Duration.zero
              : const Duration(milliseconds: 140),
          curve: Curves.easeOut,
          builder: (context, shown, child) =>
              Opacity(opacity: shown, child: child),
          child: piece,
        ),
      ),
    );
  }
}

// Black, and white, let through what lies under them; a colour stays.
const List<double> _onBlack = [
  ...[1, 0, 0, 0, 0],
  ...[0, 1, 0, 0, 0],
  ...[0, 0, 1, 0, 0],
  ...[0.9, 0.9, 0.9, 0, 0],
];
const List<double> _onWhite = [
  ...[1, 0, 0, 0, 0],
  ...[0, 1, 0, 0, 0],
  ...[0, 0, 1, 0, 0],
  ...[-0.9, -0.9, -0.9, 2.7, 0],
];

class _Kept extends CustomClipper<Path> {
  const _Kept(this.path);

  final Path path;

  @override
  Path getClip(Size size) => path;

  @override
  bool shouldReclip(_Kept old) => old.path != path;
}

/// One line of a readout: a mark, a name and a value.
@immutable
class AuroraReadoutRow {
  /// [value] of [label], with [mark] before it.
  const AuroraReadoutRow({this.mark, this.label, required this.value});

  /// The mark of its series.
  final Widget? mark;

  /// Its name.
  final String? label;

  /// Its value in words.
  final String value;
}

/// The line round a plot that has the keyboard's focus, clear of the words
/// round it.
class AuroraPlotFocus extends StatelessWidget {
  /// A line round [plot] while [part] has the focus.
  const AuroraPlotFocus({super.key, required this.part, required this.plot});

  /// The chart, with its states.
  final AuroraPart part;

  /// Where the marks stand in the chart's stack.
  final Rect plot;

  @override
  Widget build(BuildContext context) => Positioned.fromRect(
    rect: plot.inflate(5),
    child: IgnorePointer(
      child: AuroraFocusFrame(
        part: part,
        radius: 9,
        child: const SizedBox.expand(),
      ),
    ),
  );
}

/// The words of a picked point on a small panel over the chart, which lets
/// the pointer through.
class AuroraReadout extends StatelessWidget {
  /// [rows] under [title], over [anchor] in the chart's stack, or beside it
  /// where there is no room over it.
  const AuroraReadout({
    super.key,
    required this.part,
    required this.anchor,
    required this.gap,
    required this.title,
    required this.rows,
  });

  /// The chart.
  final AuroraPart part;

  /// The mark it speaks of.
  final Rect anchor;

  /// How far from [anchor] it stands.
  final double gap;

  /// The point's place along x.
  final String title;

  /// Its values.
  final List<AuroraReadoutRow> rows;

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
              child: AuroraSurface(
                face: AuroraFace(
                  fill: c.float,
                  hairline: 0.12,
                  radius: 10,
                  reach: 0,
                  lift: 10,
                ),
                effects: part.effects,
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 11,
                    vertical: 7,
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
class AuroraChartLegend extends StatelessWidget {
  /// The names in [entries].
  const AuroraChartLegend({
    super.key,
    required this.part,
    required this.entries,
  });

  /// The chart.
  final AuroraPart part;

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

/// The mark of a column, a slice or a cell: a small square in its grey.
class AuroraSwatch extends StatelessWidget {
  /// A square of [color].
  const AuroraSwatch(this.color, {super.key});

  /// Its grey.
  final Color color;

  @override
  Widget build(BuildContext context) => SizedBox.square(
    dimension: 10,
    child: DecoratedBox(
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(3),
      ),
    ),
  );
}

/// Writes [words] in [style] at [at]: [along] and [across] say which part of
/// the words stands there, 0 their start and 1 their end.
void auroraDrawWords(
  Canvas canvas,
  TextPainter words,
  Offset at, {
  double along = 0.5,
  double across = 0.5,
}) => words.paint(
  canvas,
  at - Offset(words.width * along, words.height * across),
);
