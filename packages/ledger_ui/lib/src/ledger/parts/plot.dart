import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

import '../theme.dart';
import 'content.dart';

/// A label in a [LedgerPlot].
class LedgerPlotLabel {
  /// A label at [top], and at [left] or [right].
  const LedgerPlotLabel({
    required this.top,
    required this.child,
    this.left,
    this.right,
    this.shift = Offset.zero,
  }) : assert((left == null) != (right == null), 'left or right');

  /// Where its start is.
  final double? left;

  /// Where its end is, from the end of the drawing; for a label without [left].
  final double? right;

  /// Where its top is.
  final double top;

  /// How far it is moved, in multiples of its own size.
  final Offset shift;

  /// The label.
  final Widget child;
}

/// A drawing with its labels.
typedef LedgerPlotParts = ({
  CustomPainter painter,
  List<LedgerPlotLabel> labels,
});

/// A drawing with labels, as wide as its parent. It is mirrored from right to
/// left.
class LedgerPlot extends StatelessWidget {
  /// A drawing by [draw].
  const LedgerPlot({
    required this.phoneAspect,
    required this.deskAspect,
    required this.draw,
    this.height,
    this.textDirection,
    super.key,
  });

  /// The direction it is read in; null takes the page's.
  final TextDirection? textDirection;

  /// Its height divided by its width on a phone.
  final double phoneAspect;

  /// Its height divided by its width from 1024 wide.
  final double deskAspect;

  /// Its height; null takes it from the width.
  final double? height;

  /// Draws it at a size, from left to right.
  final LedgerPlotParts Function(Size size, bool wide) draw;

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DoubleProperty('phoneAspect', phoneAspect))
      ..add(DoubleProperty('deskAspect', deskAspect))
      ..add(DoubleProperty('height', height, defaultValue: null))
      ..add(
        EnumProperty<TextDirection>(
          'textDirection',
          textDirection,
          defaultValue: null,
        ),
      );
  }

  @override
  Widget build(BuildContext context) {
    final wide = LedgerLayout.isWide(context);
    final mirror =
        (textDirection ?? Directionality.of(context)) == TextDirection.rtl;
    return LayoutBuilder(
      builder: (context, box) {
        final w = box.maxWidth.isFinite ? box.maxWidth : _fallbackWidth;
        final h = height ?? w * (wide ? deskAspect : phoneAspect);
        final size = Size(w, h);
        final parts = draw(size, wide);
        return SizedBox(
          width: w,
          height: h,
          // Drawn left to right and mirrored as a whole in a right-to-left
          // page, its labels with it: each stands beside the point it
          // names, and a figure's sign and a date's words keep their order.
          child: Stack(
            clipBehavior: Clip.none,
            textDirection: TextDirection.ltr,
            children: [
              Positioned.fill(
                child: CustomPaint(
                  painter: mirror ? _Mirrored(parts.painter) : parts.painter,
                ),
              ),
              if (parts.labels.isNotEmpty)
                Positioned.fill(
                  // Each label's room and leader on the side the plot
                  // draws them, mirrored with it; its words set by it.
                  child: Directionality(
                    textDirection: mirror
                        ? TextDirection.rtl
                        : TextDirection.ltr,
                    child: MediaQuery.withClampedTextScaling(
                      maxScaleFactor: labelTextScale,
                      child: CustomMultiChildLayout(
                        delegate: _LabelLayout(parts.labels, mirror: mirror),
                        children: [
                          for (var i = 0; i < parts.labels.length; i++)
                            LayoutId(id: i, child: parts.labels[i].child),
                        ],
                      ),
                    ),
                  ),
                ),
            ],
          ),
        );
      },
    );
  }

  /// How much a label grows at most with the device's text size.
  static const double labelTextScale = 1.3;

  static const double _fallbackWidth = 342;
}

/// Mirrors a drawing.
class _Mirrored extends CustomPainter {
  _Mirrored(this.painter);

  final CustomPainter painter;

  @override
  void paint(Canvas canvas, Size size) {
    canvas
      ..save()
      ..translate(size.width, 0)
      ..scale(-1, 1);
    painter.paint(canvas, size);
    canvas.restore();
  }

  @override
  bool shouldRepaint(_Mirrored old) => painter.shouldRepaint(old.painter);
}

class _LabelLayout extends MultiChildLayoutDelegate {
  _LabelLayout(this.labels, {this.mirror = false});

  final List<LedgerPlotLabel> labels;

  /// Whether the labels are mirrored.
  final bool mirror;

  @override
  void performLayout(Size size) {
    for (var i = 0; i < labels.length; i++) {
      final l = labels[i];
      final s = layoutChild(i, const BoxConstraints());
      final x = l.left != null
          ? l.left! + l.shift.dx * s.width
          : size.width - l.right! - s.width + l.shift.dx * s.width;
      positionChild(
        i,
        Offset(
          mirror ? size.width - x - s.width : x,
          // A name over the topmost line stays inside the plot, its paper
          // breaking the line.
          math.max(0, l.top + l.shift.dy * s.height),
        ),
      );
    }
  }

  @override
  bool shouldRelayout(_LabelLayout old) => true;
}

/// The text styles in the charts.
extension LedgerPlotType on LedgerThemeData {
  /// The numbers of the scale.
  TextStyle plotScale(bool wide) =>
      meta.sized(wide ? 11 : 10).line(12).tracked(0).colored(textTertiary);

  /// The value of a point.
  TextStyle get plotPoint =>
      meta.medium.sized(11).line(14).tracked(0).colored(pace);

  /// A mark in the chart.
  TextStyle get plotMark =>
      meta.medium.sized(11).line(12).tracked(0).colored(pace);

  /// A note in the chart.
  TextStyle get plotNote =>
      meta.sized(11).line(13).tracked(0).colored(textSecondary);

  /// The caption.
  TextStyle get plotCaption =>
      meta.sized(11).line(12).tracked(0).colored(textSecondary);
}

/// A label of a chart; what is between `**` is bold.
Widget ledgerPlotText(
  Widget text,
  TextStyle style,
  Color strong, {
  TextAlign? align,
}) {
  final data = text is Text ? text.data : null;
  if (data == null) {
    return ledgerText(text, style: style, textAlign: align, softWrap: false);
  }
  if ((text as Text).style case final own?) style = style.merge(own);
  final parts = data.split('**');
  return Text.rich(
    TextSpan(
      children: [
        for (var i = 0; i < parts.length; i++)
          if (parts[i].isNotEmpty)
            TextSpan(
              text: parts[i],
              style: i.isOdd
                  ? TextStyle(fontWeight: FontWeight.w500, color: strong)
                  : null,
            ),
      ],
    ),
    style: style,
    textAlign: align,
    softWrap: false,
  );
}

/// A label below a chart of days: its text, its place, and whether it is the
/// first or today's.
typedef LedgerRulerMark = ({String text, double x, bool first, bool today});

/// The labels below a chart of days.
class LedgerDayRulerLabels extends StatelessWidget {
  /// The [marks] over [width].
  const LedgerDayRulerLabels({
    required this.marks,
    required this.width,
    super.key,
  });

  /// The labels.
  final List<LedgerRulerMark> marks;

  /// The width of the chart.
  final double width;

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(IterableProperty<LedgerRulerMark>('marks', marks))
      ..add(DoubleProperty('width', width));
  }

  @override
  Widget build(BuildContext context) {
    final t = context.ledgerTheme;
    final wide = LedgerLayout.isWide(context);
    final base = t.plotScale(wide);
    final scaler = MediaQuery.textScalerOf(context);
    TextStyle style(LedgerRulerMark m) =>
        m.today ? base.medium.colored(t.textPrimary) : base;
    final (shown, secondLine) = _uncrowded(
      scaler,
      style,
      base.fontSize ?? _fallbackSize,
    );
    final lineHeight = scaler.scale(_height);
    final rtl = Directionality.of(context) == TextDirection.rtl;
    return Padding(
      padding: const EdgeInsets.only(top: _top),
      child: SizedBox(
        height: lineHeight * (secondLine == null ? 1 : 2),
        width: width,
        // Under its plot, mirrored with it in a right-to-left page.
        child: Directionality(
          textDirection: TextDirection.ltr,
          child: CustomMultiChildLayout(
            delegate: _LabelLayout(mirror: rtl, [
              for (final m in shown)
                LedgerPlotLabel(
                  left: m.x,
                  top: m == secondLine ? lineHeight : 0,
                  shift: m.first ? Offset.zero : const Offset(-.5, 0),
                  child: const SizedBox.shrink(),
                ),
            ]),
            children: [
              for (var i = 0; i < shown.length; i++)
                LayoutId(
                  id: i,
                  child: Text(
                    shown[i].text,
                    softWrap: false,
                    style: style(shown[i]),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }

  // The marks that stand at least a letter's width (the type's size) clear
  // of each other: the month's first and today always, then each other in
  // order. At a large text size a day that would close up on its
  // neighbour gives way ("Oct 1 8" would read as the 18th).
  (List<LedgerRulerMark>, LedgerRulerMark?) _uncrowded(
    TextScaler scaler,
    TextStyle Function(LedgerRulerMark) style,
    double size,
  ) {
    final gap = scaler.scale(size);
    final spans = <int, (double, double)>{};
    LedgerRulerMark? secondLine;
    bool fixed(LedgerRulerMark m) => m.first || m.today;
    for (final i in [
      for (var i = 0; i < marks.length; i++)
        if (fixed(marks[i])) i,
      for (var i = 0; i < marks.length; i++)
        if (!fixed(marks[i])) i,
    ]) {
      final m = marks[i];
      final painter = TextPainter(
        text: TextSpan(text: m.text, style: style(m)),
        textDirection: TextDirection.ltr,
        textScaler: scaler,
        maxLines: 1,
      )..layout();
      final w = painter.width;
      painter.dispose();
      final left = m.first ? m.x : m.x - w / 2;
      final right = left + w;
      final crowded = spans.values.any(
        (s) => left < s.$2 + gap && right > s.$1 - gap,
      );
      if (crowded) {
        if (!fixed(m)) continue;
        secondLine = m;
      }
      spans[i] = (left, right);
    }
    return (
      [
        for (var i = 0; i < marks.length; i++)
          if (spans.containsKey(i)) marks[i],
      ],
      secondLine,
    );
  }

  static const double _top = 4;
  static const double _height = 14;
  static const double _fallbackSize = 10;
}

/// The names of the months below a chart.
class LedgerMonthKeys extends StatelessWidget {
  /// The names in [keys].
  const LedgerMonthKeys({
    required this.keys,
    this.gutter = 0,
    this.now,
    this.end,
    super.key,
  });

  /// The names.
  final List<String> keys;

  /// The space at the end that is left empty for the scale.
  final double gutter;

  /// The index of this month, which is green; null for none.
  final int? now;

  /// The index of the month at the end, which is dark; null for none.
  final int? end;

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(IterableProperty<String>('keys', keys))
      ..add(DoubleProperty('gutter', gutter))
      ..add(IntProperty('now', now, defaultValue: null))
      ..add(IntProperty('end', end, defaultValue: null));
  }

  @override
  Widget build(BuildContext context) {
    final t = context.ledgerTheme;
    final wide = LedgerLayout.isWide(context);
    final base = t.plotScale(wide);
    return Padding(
      padding: const EdgeInsets.only(top: _top),
      // Under its plot, in the page's direction as the plot is: each month
      // stands under its own point. A month's letter stands centred on its
      // column, so it grows as the plot's labels do
      // ([LedgerPlot.labelTextScale]): past that, a run of them would close
      // up into one word.
      child: MediaQuery.withClampedTextScaling(
        maxScaleFactor: LedgerPlot.labelTextScale,
        child: Padding(
          padding: EdgeInsetsDirectional.only(end: gutter),
          child: _FootNames(
            names: keys,
            styleOf: (i) => i == now
                ? base.medium.colored(t.pace)
                : i == end
                ? base.medium.colored(t.textPrimary)
                : base,
            measure: base.medium,
            keep: now ?? end ?? 0,
          ),
        ),
      ),
    );
  }

  static const double _top = 8;
}

/// The names below a chart, only every second or third where they don't fit.
class _FootNames extends StatelessWidget {
  const _FootNames({
    required this.names,
    required this.styleOf,
    required this.measure,
    this.keep = 0,
  });

  final List<String> names;
  final TextStyle Function(int index) styleOf;

  /// The text style that is measured.
  final TextStyle measure;

  /// The space between two names.
  static const double gap = LedgerSpacing.s4;

  /// The index of the name that is always shown.
  final int keep;

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    // The names are measured again when a font arrives.
    listenable: PaintingBinding.instance.systemFonts,
    builder: (context, _) => LayoutBuilder(builder: _names),
  );

  Widget _names(BuildContext context, BoxConstraints box) {
    final column = box.maxWidth / math.max(1, names.length);
    var height = 0.0;
    final widths = <double>[];
    for (final name in names) {
      final text = TextPainter(
        text: TextSpan(text: name, style: measure),
        textDirection: Directionality.of(context),
        textScaler: MediaQuery.textScalerOf(context),
        maxLines: 1,
      )..layout();
      widths.add(text.width);
      height = math.max(height, text.height);
      text.dispose();
    }
    Text text(int i) => Text(
      names[i],
      textAlign: TextAlign.center,
      maxLines: 1,
      softWrap: false,
      style: styleOf(i),
    );
    if (widths.every((w) => w + gap <= column)) {
      return Row(
        children: [
          for (var i = 0; i < names.length; i++) Expanded(child: text(i)),
        ],
      );
    }
    final starts = [
      for (final (i, w) in widths.indexed)
        ((i + 0.5) * column - w / 2)
            .clamp(0.0, math.max(0.0, box.maxWidth - w))
            .toDouble(),
    ];
    // A month with no key takes no turn.
    final named = [
      for (final (i, name) in names.indexed)
        if (name.isNotEmpty) i,
    ];
    final from = math.max(0, named.indexOf(keep));
    List<int> every(int step) => [
      for (var j = from % step; j < named.length; j += step) named[j],
    ];
    bool clear(List<int> shown) {
      for (var j = 1; j < shown.length; j++) {
        final (a, b) = (shown[j - 1], shown[j]);
        if (starts[a] + widths[a] + gap > starts[b]) return false;
      }
      return true;
    }

    var step = 1;
    while (step < named.length && !clear(every(step))) {
      step++;
    }
    return SizedBox(
      height: height,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          for (final i in every(step))
            PositionedDirectional(start: starts[i], top: 0, child: text(i)),
        ],
      ),
    );
  }
}
