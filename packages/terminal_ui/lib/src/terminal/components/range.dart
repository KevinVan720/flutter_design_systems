/// Values along a line: a slider, a range slider and a meter, drawn on the
/// cell grid as a terminal draws them.
library;

import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../grid.dart';
import '../primitives/pointer.dart';
import '../primitives/words.dart';
import '../primitives/box.dart';
import '../primitives/control.dart';
import '../primitives/style_slots.dart';
import '../style.dart';
import '../theme.dart';
import 'feedback.dart';

export 'package:ui_core/ui_core.dart' show RawMeterPart;

/// A slider: a rule across its width, the part up to the value heavy in
/// the accent, the value a block one cell wide that steps from cell to
/// cell: `━━━━━━█──────────`. The arrows move it by [step], Page Up and
/// Down by a tenth, Home and End to the ends; a drag or a tap on the rule
/// puts it there. The keyboard's focus is the cursor: a block of the accent
/// a line tall across the rail, the rule and the value cut out of it; in
/// hand, the value fills its cell. Under the pointer the value's block takes
/// the accent. A screen reader hears a slider.
///
/// ```dart
/// TermSlider(
///   semanticLabel: 'canary share',
///   value: share,
///   onChanged: (v) => setState(() => share = v),
/// )
/// ```
class TermSlider extends StatefulWidget {
  /// A slider at [value] between [min] and [max].
  const TermSlider({
    super.key,
    required this.value,
    required this.onChanged,
    required this.semanticLabel,
    this.min = 0,
    this.max = 1,
    this.step,
    this.divisions,
    this.semanticFormatterCallback,
    this.focusNode,
    this.autofocus = false,
    this.style,
  });

  /// Overrides, over the theme's [TermComponentThemes.slider]: `fill` (the
  /// heavy part), `foreground` (the block) and `edge` (the rule).
  ///
  /// Reads only `fill`, `foreground`, `edge`, `side`, `shape`, `borderRadius`,
  /// `corners`, `minimumSize`, `maximumSize`, `fixedSize` and `mouseCursor`.
  final TermStyle? style;

  /// The value.
  final double value;

  /// Called as it moves; null disables it.
  final ValueChanged<double>? onChanged;

  /// What it sets.
  final String semanticLabel;

  /// The least value.
  final double min;

  /// The greatest value.
  final double max;

  /// How far an arrow moves it; null: a hundredth of the range.
  final double? step;

  /// The values it stops at; null: any.
  final int? divisions;

  /// What a screen reader says the value is; null: a percentage.
  final String Function(double value)? semanticFormatterCallback;

  /// {@macro term.focusNode}
  final FocusNode? focusNode;

  /// {@macro term.autofocus}
  final bool autofocus;

  @override
  State<TermSlider> createState() => _TermSliderState();

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DoubleProperty('value', value))
      ..add(DoubleProperty('min', min))
      ..add(DoubleProperty('max', max));
  }
}

class _TermSliderState extends State<TermSlider> {
  bool _dragging = false;

  double _at(double dx, double width) {
    final f = width <= 0 ? 0.0 : (dx / width).clamp(0.0, 1.0);
    var v = widget.min + f * (widget.max - widget.min);
    final d = widget.divisions;
    if (d != null && d > 0) {
      final unit = (widget.max - widget.min) / d;
      v = widget.min + (((v - widget.min) / unit).round() * unit);
    }
    return v;
  }

  // One cursor from the slider's states, as ui_core's RawRangeSlider: a
  // style's own, read at them; else the arrow while off, grabbing while
  // dragged (over the block and the rule alike: a quick hand is past the
  // block before a frame brings it), a grab over the block and a click over
  // the rule.
  MouseCursor _cursor({required bool thumb}) {
    final enabled = widget.onChanged != null;
    final states = {
      if (!enabled) WidgetState.disabled,
      if (enabled && _dragging) WidgetState.dragged,
    };
    final own = RawStyleOf([
      widget.style,
      TermTheme.of(context).components.slider,
    ], states).mouseCursor;
    if (own != null) {
      return own is WidgetStateMouseCursor ? own.resolve(states) : own;
    }
    if (!enabled) return SystemMouseCursors.basic;
    if (_dragging) return SystemMouseCursors.grabbing;
    return thumb ? SystemMouseCursors.grab : SystemMouseCursors.click;
  }

  @override
  Widget build(BuildContext context) {
    final theme = TermTheme.of(context);
    final grid = context.termGrid;
    final floor = termMinTapTargetSize(context);
    final change = widget.onChanged;
    final span = widget.max - widget.min;
    final f = span <= 0 ? 0.0 : (widget.value - widget.min) / span;
    final rtl = Directionality.of(context) == TextDirection.rtl;
    return LayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.maxWidth.isFinite
            ? grid.cols(grid.colsIn(constraints.maxWidth))
            : grid.cols(24);
        void put(Offset local) {
          if (change == null) return;
          final dx = rtl ? width - local.dx : local.dx;
          change(_at(dx, width));
        }

        return GestureDetector(
          behavior: HitTestBehavior.opaque,
          // The handle is what a screen reader hears; the rail's own taps
          // and drags stay out of its tree, so no box round it says it
          // takes a tap.
          excludeFromSemantics: true,
          // A finger held on the rail has the block in hand, as a drag
          // does: the handle shows it pressed until the finger lifts.
          onTapDown: change == null
              ? null
              : (d) {
                  setState(() => _dragging = true);
                  put(d.localPosition);
                },
          onTapUp: change == null
              ? null
              : (_) => setState(() => _dragging = false),
          onTapCancel: change == null
              ? null
              : () => setState(() => _dragging = false),
          onHorizontalDragStart: change == null
              ? null
              : (d) {
                  setState(() => _dragging = true);
                  put(d.localPosition);
                },
          onHorizontalDragUpdate: change == null
              ? null
              : (d) => put(d.localPosition),
          onHorizontalDragEnd: change == null
              ? null
              : (_) => setState(() => _dragging = false),
          onHorizontalDragCancel: change == null
              ? null
              : () => setState(() => _dragging = false),
          child: RawValueHandle(
            value: widget.value,
            onChanged: change,
            min: widget.min,
            max: widget.max,
            step: widget.step,
            divisions: widget.divisions,
            dragging: _dragging,
            semanticLabel: widget.semanticLabel,
            semanticFormatterCallback: widget.semanticFormatterCallback,
            focusNode: widget.focusNode,
            autofocus: widget.autofocus,
            mouseCursor: _cursor(thumb: false),
            minimumSize: Size(width, floor.height),
            builder: (context, states) {
              final own = RawStyleOf([
                widget.style,
                theme.components.slider,
              ], states);
              final face = termControlSize(own, Size(width, grid.lineHeight));
              // The block grabs: a region over its cell, where the painter
              // puts it.
              final block = _RailPainter.cellOf(
                f.clamp(0.0, 1.0),
                face,
                grid.cellWidth,
                Directionality.of(context),
              );
              return TermStateSprings(
                pressed: states.contains(WidgetState.pressed),
                focused: states.contains(WidgetState.focused),
                builder: (context, press, focus) => SizedBox(
                  width: face.width,
                  height: face.height,
                  child: Stack(
                    fit: StackFit.expand,
                    children: [
                      CustomPaint(
                        painter: _RailPainter(
                          grid: grid,
                          start: 0,
                          end: f.clamp(0.0, 1.0),
                          thumbs: [f.clamp(0.0, 1.0)],
                          focused: [focus],
                          pressed: [press],
                          thumbShape: termOutlineOf(own),
                          rule:
                              termSideGiven(own)?.color ??
                              own.sideColor ??
                              theme.rule,
                          fill: change == null
                              ? theme.rule
                              : own.backgroundColor ?? theme.accent,
                          // Under the pointer the block takes the accent.
                          thumb: change == null
                              ? theme.rule
                              : own.foregroundColor ??
                                    termHoverTextColor(
                                      theme,
                                      theme.foreground,
                                      states,
                                    ),
                          cursor: theme.accent,
                          knockout: theme.onAccent,
                          stroke: termSideOf(
                            own,
                            theme.rule,
                            termStrokeWidth(theme, grid),
                          ).width,
                          textDirection: Directionality.of(context),
                          inset: 0,
                        ),
                      ),
                      Positioned.fromRect(
                        rect: block,
                        child: MouseRegion(cursor: _cursor(thumb: true)),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        );
      },
    );
  }
}

/// A range slider: two blocks on one rule, the part between them heavy in
/// the accent: `──█━━━━━━━█─────`. They cannot cross; the arrows move the
/// one with the keyboard, a drag the nearer one. Under the pointer a block
/// takes the accent.
///
/// ```dart
/// TermRangeSlider(
///   values: const RawRangeValues(200, 800),
///   max: 1000,
///   onChanged: (v) => setState(() => latency = v),
/// )
/// ```
class TermRangeSlider extends StatelessWidget {
  /// A range slider over [values].
  const TermRangeSlider({
    super.key,
    required this.values,
    required this.onChanged,
    this.min = 0,
    this.max = 1,
    this.divisions,
    this.minGap = 0,
    this.startLabel,
    this.endLabel,
    this.semanticFormatterCallback,
    this.style,
  });

  /// Overrides, over the theme's [TermComponentThemes.slider]: `fill` (the
  /// heavy part), `foreground` (the blocks) and `edge` (the rule).
  ///
  /// Reads only `fill`, `foreground`, `edge`, `side`, `shape`, `borderRadius`,
  /// `corners`, `minimumSize`, `maximumSize`, `fixedSize` and `mouseCursor`.
  final TermStyle? style;

  /// The range.
  final RawRangeValues values;

  /// Called as it moves; null disables it.
  final ValueChanged<RawRangeValues>? onChanged;

  /// The least value.
  final double min;

  /// The greatest value.
  final double max;

  /// The values it stops at; null: any.
  final int? divisions;

  /// The least gap between the ends.
  final double minGap;

  /// What a screen reader calls the lower end.
  final String? startLabel;

  /// What a screen reader calls the upper end.
  final String? endLabel;

  /// What a screen reader says a value is.
  final String Function(double value)? semanticFormatterCallback;

  @override
  Widget build(BuildContext context) {
    final rest = RawStyleOf([
      style,
      TermTheme.of(context).components.slider,
    ], const {});
    final theme = TermTheme.of(context);
    final grid = context.termGrid;
    final floor = termMinTapTargetSize(context);
    // A thumb's target: the floor wide, its face one cell in the middle.
    final target = Size(math.max(floor.width, grid.cellWidth), floor.height);
    return RawRangeSlider(
      values: values,
      onChanged: onChanged,
      min: min,
      max: max,
      divisions: divisions,
      minGap: minGap,
      startLabel: startLabel,
      endLabel: endLabel,
      semanticFormatterCallback: semanticFormatterCallback,
      thumbSize: target,
      trackBuilder: (context, track) => SizedBox(
        height: termControlSize(rest, Size(0, grid.lineHeight)).height,
        child: CustomPaint(
          painter: _RailPainter(
            grid: grid,
            start: track.start,
            end: track.end,
            thumbs: const [],
            focused: const [],
            rule:
                termSideGiven(rest)?.color ??
                RawStyleOf([
                  style,
                  theme.components.slider,
                ], const {}).sideColor ??
                theme.rule,
            fill: track.enabled
                ? RawStyleOf([
                        style,
                        theme.components.slider,
                      ], const {}).backgroundColor ??
                      theme.accent
                : theme.rule,
            thumb: theme.foreground,
            cursor: theme.accent,
            knockout: theme.onAccent,
            stroke: termSideOf(
              rest,
              theme.rule,
              termStrokeWidth(theme, grid),
            ).width,
            textDirection: Directionality.of(context),
            inset: target.width / 2,
          ),
        ),
      ),
      thumbBuilder: (context, index, states) => termCursorOver(
        [style, TermTheme.of(context).components.slider],
        states,
        TermStateSprings(
          pressed: states.contains(WidgetState.pressed),
          focused: states.contains(WidgetState.focused),
          builder: (context, press, focus) => Center(
            child: CustomPaint(
              size: Size(
                grid.cellWidth,
                termControlSize(rest, Size(0, grid.lineHeight)).height,
              ),
              painter: _BlockPainter(
                shape: termOutlineOf(rest),
                direction: Directionality.of(context),
                color: states.contains(WidgetState.disabled)
                    ? theme.rule
                    : RawStyleOf([
                            style,
                            theme.components.slider,
                          ], states).foregroundColor ??
                          termHoverTextColor(theme, theme.foreground, states),
                cursor: states.contains(WidgetState.disabled) ? 0 : focus,
                cursorColor: theme.cursorColor,
                knockout: theme.onAccent,
                cellWidth: grid.cellWidth,
              ),
            ),
          ),
        ),
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DoubleProperty('start', values.start))
      ..add(DoubleProperty('end', values.end));
  }
}

/// A meter: how full something is, as blocks to the eighth of a cell with
/// dots for the cells left, in green, then yellow past [high]'s warning
/// and red past [full]'s, and the reading after it: `███████▌··· 72%`.
/// Past [high] the warning's `!` follows the reading, past [full] the
/// failure's `✗`, so it reads without colour: `█████████▌ 96% ✗`. A screen
/// reader hears the reading.
///
/// ```dart
/// TermMeter(value: 0.72, label: Text('disk'), reading: Text('7.2 of 10 GB'))
/// ```
///
/// What it measures in several parts, each in a fill and a colour of its own, is
/// a [TermMeter.parts].
class TermMeter extends StatelessWidget {
  /// A meter [value] full.
  const TermMeter({
    super.key,
    required this.value,
    required this.label,
    this.reading,
    this.cols = 20,
    this.high = 0.7,
    this.full = 0.9,
    this.style,
  }) : parts = null,
       total = null,
       freeLabel = null,
       formatValue = null,
       legend = false,
       onActivePartChanged = null;

  /// A meter of several [parts], as wide as its line: each part's cells in a
  /// fill and a colour of its own (`████ ▒▒▒ ╱╱ ·····`), and a line for each
  /// under them with its fill, its name and its value.
  ///
  /// The pointer, a tap or the arrow keys pick a part, and the others step
  /// back.
  ///
  /// ```dart
  /// TermMeter.parts(
  ///   const [RawMeterPart('photos', 84.2), RawMeterPart('videos', 61)],
  ///   label: const Text('disk'),
  ///   total: 256,
  ///   freeLabel: 'free',
  ///   formatValue: (value) => '$value GB',
  /// )
  /// ```
  const TermMeter.parts(
    List<RawMeterPart> this.parts, {
    super.key,
    required this.label,
    this.reading,
    this.total,
    this.freeLabel,
    this.formatValue,
    this.legend = true,
    this.onActivePartChanged,
    this.style,
  }) : value = 0,
       cols = 20,
       high = 1,
       full = 1;

  /// Overrides, over the theme's [TermComponentThemes.meter]: `fill` (the
  /// blocks, over the tone's colour) and `edge` (the dots of the cells left).
  ///
  /// Reads only `fill`, `edge`, `minimumSize`, `maximumSize`, `fixedSize`,
  /// `alignment` and `textStyle`.
  final TermStyle? style;

  /// The parts, in order ([TermMeter.parts]); null: it measures one thing.
  final List<RawMeterPart>? parts;

  /// The whole the [parts] are of; null, or less than they are together: their
  /// sum.
  final double? total;

  /// What is left of [total], in words (`free`), which makes it a part to pick
  /// as the others; null: only empty cells.
  final String? freeLabel;

  /// A part's value in words (`84.2 GB`); null: the reader's number alone.
  final String Function(double value)? formatValue;

  /// Whether each part has a line under the bar with its name and its value.
  final bool legend;

  /// Hears the part picked, by its place in [parts], or [parts]' length for what
  /// is free; null: none.
  final ValueChanged<int?>? onActivePartChanged;

  /// How full, 0 to 1.
  final double value;

  /// What it measures.
  final Widget label;

  /// The reading written after it; null: the percentage, or of [parts] nothing.
  final Widget? reading;

  /// The bar's width in cells.
  final int cols;

  /// From here the bar warns.
  final double high;

  /// From here the bar is in danger.
  final double full;

  @override
  Widget build(BuildContext context) {
    if (parts != null) return _PartsMeter(this);
    final theme = TermTheme.of(context);
    final grid = context.termGrid;
    final v = value.clamp(0.0, 1.0);
    final tone = v >= full
        ? TermTone.error
        : v >= high
        ? TermTone.warning
        : TermTone.success;
    final percent = RawWidgetsLocalizations.of(context).formatPercent(v);
    final said = reading ?? Text(percent);
    final own = RawStyleOf([style, theme.components.meter], const {});
    // The reading, and past [high] the tone's glyph after it in its ink.
    final warned = tone != TermTone.success;
    // On a line of its own [wraps]: a reading longer than the line wraps.
    Widget readout({bool wraps = false}) {
      final reading = termLabel(
        context,
        said,
        style: theme.textStyle.merge(own.textStyle),
      );
      return Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (wraps) Flexible(child: reading) else reading,
          if (warned) ...[
            SizedBox(width: grid.cellWidth),
            Text(
              tone.glyphOf(context.termGlyphs),
              style: theme.boldStyle
                  .merge(own.textStyle)
                  .copyWith(color: own.backgroundColor ?? tone.colorIn(theme)),
            ),
          ],
        ],
      );
    }

    final first = [
      termLabel(context, label, style: theme.dimStyle.merge(own.textStyle)),
      SizedBox(width: grid.cellWidth),
      // [cols] cells, or as many whole ones as the line leaves it
      // (larger text on a phone).
      Flexible(
        child: LayoutBuilder(
          builder: (context, box) => CustomPaint(
            size: Size(
              grid.cols(
                box.hasBoundedWidth
                    ? math.min(cols, grid.colsIn(box.maxWidth))
                    : cols,
              ),
              grid.lineHeight,
            ),
            painter: TermBlocksPainter(
              glyphs: theme.bars,
              glyphStyle: theme.textStyle,
              grid: grid,
              value: v,
              color: own.backgroundColor ?? tone.colorIn(theme),
              track: own.sideColor ?? theme.rule,
              textDirection: Directionality.of(context),
            ),
          ),
        ),
      ),
    ];
    return termSized(
      own,
      Semantics(
        label: termTextOf(label),
        value: termTextOf(said) ?? percent,
        excludeSemantics: true,
        child: LayoutBuilder(
          builder: (context, box) {
            // The label, a cell of the bar and the reading, a cell apart.
            final line =
                grid.widthOf(termTextOf(label) ?? '') +
                grid.widthOf(termTextOf(said) ?? percent) +
                grid.cols(warned ? 5 : 3);
            if (!box.hasBoundedWidth || line <= box.maxWidth + 0.5) {
              return Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  ...first,
                  SizedBox(width: grid.cellWidth),
                  readout(),
                ],
              );
            }
            // Too narrow for them on one line (a phone at large text): the
            // reading takes the line under the label and the bar, whole.
            // Where the label would leave the bar fewer than four cells, the
            // label takes a line of its own, and the bar the next.
            const least = 4;
            final beside =
                grid.widthOf(termTextOf(label) ?? '') + grid.cols(1 + least) <=
                box.maxWidth + 0.5;
            return Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (beside)
                  Row(mainAxisSize: MainAxisSize.min, children: first)
                else ...[
                  first.first,
                  Row(children: [first.last]),
                ],
                readout(wraps: true),
              ],
            );
          },
        ),
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DoubleProperty('value', value))
      ..add(DiagnosticsProperty<Widget>('label', label))
      ..add(IterableProperty<RawMeterPart>('parts', parts, defaultValue: null))
      ..add(DoubleProperty('total', total, defaultValue: null))
      ..add(StringProperty('freeLabel', freeLabel, defaultValue: null))
      ..add(ObjectFlagProperty.has('formatValue', formatValue))
      ..add(FlagProperty('legend', value: legend, ifTrue: 'legend'))
      ..add(ObjectFlagProperty.has('onActivePartChanged', onActivePartChanged));
  }
}

// What the parts are filled with, in order: told apart without their colours.
const List<String> _fills = ['█', '▒', '╱', '░', '▚', '▓'];
// The same for bars of plain characters.
const List<String> _asciiFills = ['#', '=', '/', '+', '%', 'o'];

// A part's fill and its colour; what is free is an empty cell's dot.
({String? glyph, Color color}) _fillOf(
  TermThemeData theme,
  RawStyleOf own,
  int i,
  Color? given,
) {
  final slots = [
    theme.accent,
    TermAnsi.magenta.of(theme.palette),
    TermAnsi.yellow.of(theme.palette),
    TermAnsi.green.of(theme.palette),
    TermAnsi.blue.of(theme.palette),
    TermAnsi.red.of(theme.palette),
  ];
  final full = theme.bars.full;
  final plain = full != null && full.codeUnits.every((unit) => unit < 128);
  final fills = plain ? _asciiFills : _fills;
  return (
    glyph: fills[i % fills.length],
    color: given ?? slots[i % slots.length],
  );
}

// A meter of several parts: its label and reading, the bar, a line a part.
class _PartsMeter extends StatelessWidget {
  const _PartsMeter(this.meter);

  final TermMeter meter;

  @override
  Widget build(BuildContext context) {
    final theme = TermTheme.of(context);
    final grid = context.termGrid;
    final own = RawStyleOf([meter.style, theme.components.meter], const {});
    final words = theme.textStyle.merge(own.textStyle);
    return termSized(
      own,
      RawPartsMeter(
        parts: meter.parts!,
        total: meter.total,
        freeLabel: meter.freeLabel,
        formatValue: meter.formatValue,
        onActivePartChanged: meter.onActivePartChanged,
        semanticLabel: termTextOf(meter.label) ?? '',
        motion: RawMotion.timed(
          duration: theme.motion.screen,
          curve: Curves.linear,
        ),
        builder: (context, details) => Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          children: [
            Wrap(
              alignment: WrapAlignment.spaceBetween,
              spacing: grid.cols(2),
              children: [
                termLabel(
                  context,
                  meter.label,
                  style: words.copyWith(color: theme.dim),
                ),
                if (meter.reading case final reading?)
                  termLabel(context, reading, style: words),
              ],
            ),
            RawPartsMeterBar(
              child: SizedBox(
                height: grid.lineHeight,
                child: CustomPaint(
                  painter: _PartsPainter(
                    grid: grid,
                    style: words,
                    parts: [
                      for (final (i, part) in details.parts.indexed)
                        (
                          start: part.start,
                          share: part.share,
                          glyph: _fillOf(theme, own, i, part.color).glyph!,
                          color: details.active == null || details.active == i
                              ? _fillOf(theme, own, i, part.color).color
                              : theme.rule,
                        ),
                    ],
                    empty: details.active == details.parts.length
                        ? theme.foreground
                        : own.sideColor ?? theme.rule,
                    textDirection: Directionality.of(context),
                  ),
                ),
              ),
            ),
            if (meter.legend) _legend(context, details, own, words),
          ],
        ),
      ),
    );
  }

  Widget _legend(
    BuildContext context,
    RawPartsMeterDetails details,
    RawStyleOf own,
    TextStyle words,
  ) {
    final theme = TermTheme.of(context);
    final grid = context.termGrid;
    final touch = RawTapTargets.of(context).inputOn() == RawInput.touch;
    final all = [...details.parts, ?details.free];
    // The widest line: its fill, its name, two dots, its value.
    final widest = all
        .map(
          (part) =>
              grid.widthOf(part.label) +
              grid.widthOf(part.valueText) +
              grid.cols(9),
        )
        .fold(0.0, math.max);
    // Where a line has no room for both, the value goes under the name.
    Widget row(int i, {required bool stacked}) {
      final part = all[i];
      final free = i == details.parts.length;
      final fill = _fillOf(theme, own, i, part.color);
      final picked = details.active == i;
      final cursor = picked && details.states.contains(WidgetState.focused);
      final ink = cursor
          ? theme.onAccent
          : picked && details.activeBy != null
          ? theme.accent
          : words.color ?? theme.foreground;
      final said = words.copyWith(color: ink);
      return RawPartsMeterItem(
        index: i,
        child: TermCursorCells(
          focus: cursor ? 1 : 0,
          child: ConstrainedBox(
            constraints: BoxConstraints(minHeight: grid.lines(touch ? 2 : 1)),
            child: Padding(
              padding: grid.cells(1),
              child: Row(
                children: [
                  Text(
                    free ? '··' : fill.glyph! * 2,
                    maxLines: 1,
                    softWrap: false,
                    style: words.copyWith(
                      color: cursor
                          ? theme.onAccent
                          : free
                          ? theme.dim
                          : fill.color,
                    ),
                  ),
                  SizedBox(width: grid.cellWidth),
                  if (stacked)
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(part.label, style: said),
                          Text(part.valueText, style: said),
                        ],
                      ),
                    )
                  else ...[
                    Expanded(
                      child: CustomPaint(
                        painter: _LeaderPainter(
                          grid: grid,
                          after: grid.widthOf(part.label),
                          color: cursor ? theme.onAccent : theme.rule,
                          textDirection: Directionality.of(context),
                        ),
                        child: Text(part.label, style: said),
                      ),
                    ),
                    SizedBox(width: grid.cellWidth),
                    Text(
                      part.valueText,
                      maxLines: 1,
                      softWrap: false,
                      style: said,
                    ),
                  ],
                ],
              ),
            ),
          ),
        ),
      );
    }

    return LayoutBuilder(
      builder: (context, box) {
        final cells = grid.colsIn(box.maxWidth);
        final two = grid.cols(cells) >= widest * 2 + grid.cols(4);
        final across = two ? (cells - 4) ~/ 2 : cells;
        final stacked = grid.cols(across) < widest - grid.cols(3);
        return Wrap(
          spacing: grid.cols(4),
          children: [
            for (var i = 0; i < all.length; i++)
              SizedBox(
                width: grid.cols(across),
                child: row(i, stacked: stacked),
              ),
          ],
        );
      },
    );
  }
}

typedef _PartCells = ({double start, double share, String glyph, Color color});

// The parts' cells, each in its fill, the last of a part's cells left free
// before the next, and a dot in every cell that is empty.
class _PartsPainter extends CustomPainter {
  const _PartsPainter({
    required this.grid,
    required this.style,
    required this.parts,
    required this.empty,
    required this.textDirection,
  });

  final TermGrid grid;
  final TextStyle style;
  final List<_PartCells> parts;
  final Color empty;
  final TextDirection textDirection;

  @override
  void paint(Canvas canvas, Size size) {
    final cw = grid.cellWidth;
    final cells = grid.colsIn(size.width);
    final rtl = textDirection == TextDirection.rtl;
    double x(int from, int count) =>
        rtl ? size.width - cw * (from + count) : cw * from;
    var at = 0;
    for (final part in parts) {
      if (part.share <= 0) continue;
      final from = math.max(at, (part.start * cells).round());
      final to = math.max(
        from + 1,
        math.min(cells, ((part.start + part.share) * cells).round()),
      );
      if (from >= cells) break;
      final count = to - from > 1 && to < cells ? to - from - 1 : to - from;
      _run(canvas, size, part.glyph * count, part.color, x(from, count));
      at = to;
    }
    if (at < cells) {
      final dot = Paint()..color = empty;
      for (var i = at; i < cells; i++) {
        canvas.drawCircle(
          Offset(x(i, 1) + cw / 2, size.height / 2),
          grid.fontSize * 0.1,
          dot,
        );
      }
    }
  }

  void _run(Canvas canvas, Size size, String text, Color color, double left) {
    final painter = TextPainter(
      text: TextSpan(
        text: text,
        style: style.copyWith(
          color: color,
          fontSize: grid.fontSize,
          height: grid.heightFactor,
        ),
      ),
      textDirection: TextDirection.ltr,
      maxLines: 1,
    )..layout();
    painter.paint(canvas, Offset(left, (size.height - painter.height) / 2));
    painter.dispose();
  }

  @override
  bool shouldRepaint(_PartsPainter old) =>
      old.grid != grid ||
      old.style != style ||
      !listEquals(old.parts, parts) ||
      old.empty != empty ||
      old.textDirection != textDirection;
}

// The dots from a name to its value, a cell's pitch apart.
class _LeaderPainter extends CustomPainter {
  const _LeaderPainter({
    required this.grid,
    required this.after,
    required this.color,
    required this.textDirection,
  });

  final TermGrid grid;
  final double after;
  final Color color;
  final TextDirection textDirection;

  @override
  void paint(Canvas canvas, Size size) {
    final cw = grid.cellWidth;
    final first = (after / cw).round() + 1;
    final cells = grid.colsIn(size.width);
    final dot = Paint()..color = color;
    for (var i = first; i < cells; i++) {
      final x = cw * (i + 0.5);
      canvas.drawCircle(
        Offset(
          textDirection == TextDirection.rtl ? size.width - x : x,
          size.height / 2,
        ),
        grid.fontSize * 0.06,
        dot,
      );
    }
  }

  @override
  bool shouldRepaint(_LeaderPainter old) =>
      old.grid != grid ||
      old.after != after ||
      old.color != color ||
      old.textDirection != textDirection;
}

/// A rating: a mark a step, `*` given and `·` not, and the count after it:
/// `* * * · · 3/5`. The keyboard's focus is the cursor over the marks, the
/// brackets it closes round them cut out of it, and the arrows move it a
/// mark, Home and End to none
/// and all, a digit to that many. A tap or a drag puts it on a mark (a tap
/// left of the first: none). The pointer over it previews the marks it
/// would give, the one hover a rating keeps. A screen reader hears a
/// slider, "3 of 5".
///
/// The behaviour is ui_core's [RawRating]; Terminal draws the marks,
/// the brackets and the count.
///
/// ```dart
/// TermRating(
///   semanticLabel: 'how did the deploy go',
///   value: stars,
///   onChanged: (v) => setState(() => stars = v),
/// )
/// ```
class TermRating extends StatefulWidget {
  /// A rating of [value] marks out of [max].
  const TermRating({
    super.key,
    required this.value,
    required this.onChanged,
    required this.semanticLabel,
    this.max = 5,
    this.showCount = true,
    this.focusNode,
    this.autofocus = false,
    this.style,
  }) : assert(max > 0),
       assert(value >= 0 && value <= max);

  /// Overrides, over the theme's [TermComponentThemes.rating]: `fill` (the
  /// marks given), `foreground` (the marks left and the count) and `edge`
  /// (the brackets at rest).
  ///
  /// Reads only `fill`, `foreground`, `edge`, `minimumSize`, `maximumSize`,
  /// `fixedSize`, `textStyle` and `mouseCursor`.
  final TermStyle? style;

  /// The marks given, 0 to [max].
  final int value;

  /// Called with the marks given; null shows it read-only.
  final ValueChanged<int>? onChanged;

  /// What it rates.
  final String semanticLabel;

  /// How many marks.
  final int max;

  /// Whether `3/5` follows the marks.
  final bool showCount;

  /// {@macro term.focusNode}
  final FocusNode? focusNode;

  /// {@macro term.autofocus}
  final bool autofocus;

  @override
  State<TermRating> createState() => _TermRatingState();

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(IntProperty('value', value))
      ..add(IntProperty('max', max));
  }
}

class _TermRatingState extends State<TermRating> {
  // The score of the whole, `3/5`, in the reader's digits.
  String _count(BuildContext context) {
    final digits = RawWidgetsLocalizations.of(context);
    return '${digits.formatDecimal(widget.value)}/${digits.formatDecimal(widget.max)}';
  }

  // The marks grow with the reader's text, and never past the width they
  // are given: past that the last marks and the count run off a phone.
  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, box) {
      final grid = TermTheme.of(context).grid;
      final touch = RawTapTargets.of(context).inputOn() == RawInput.touch;
      var whole = grid.cols((touch ? 4 : 2) * widget.max + 1);
      if (widget.showCount) {
        whole += grid.cellWidth + grid.widthOf(_count(context));
      }
      if (!box.hasBoundedWidth) return Builder(builder: _rating);
      return MediaQuery.withClampedTextScaling(
        // To a hundredth below the fit: never a hair past the width.
        maxScaleFactor: math.max(1, (box.maxWidth / whole * 100).floor() / 100),
        child: Builder(builder: _rating),
      );
    },
  );

  Widget _rating(BuildContext context) {
    final theme = TermTheme.of(context);
    final grid = context.termGrid;
    final cw = grid.cellWidth;
    final touch = RawTapTargets.of(context).inputOn() == RawInput.touch;
    final floor = termMinTapTargetSize(context);
    // A mark and its gap; a finger's are wider.
    final per = touch ? 4 : 2;
    final change = widget.onChanged;
    final height = math.max(grid.lineHeight * (touch ? 2 : 1), floor.height);
    final marks = RawRating(
      value: widget.value.toDouble(),
      onChanged: change == null ? null : (v) => change(v.round()),
      itemCount: widget.max,
      semanticLabel: widget.semanticLabel,
      focusNode: widget.focusNode,
      autofocus: widget.autofocus,
      // The first mark carries the cell before it, where the opening
      // bracket stands; each mark its own cells after it, the last its
      // closing bracket. ui_core finds the mark under a pointer by them.
      itemBuilder: (context, item) {
        final i = item.index;
        final states = item.states;
        final own = RawStyleOf([widget.style, theme.components.rating], states);
        final disabled = change == null;
        final given = disabled
            ? theme.dim
            : own.backgroundColor ?? theme.accent;
        final left = disabled ? theme.rule : own.foregroundColor ?? theme.dim;
        // The keyboard's focus: the cursor over every mark, the brackets it
        // brings and the marks cut out of it.
        final focused = !disabled && states.contains(WidgetState.focused);
        final bracket = TextStyle(
          color: focused ? theme.onAccent : own.sideColor ?? theme.accent,
        );
        final pad = ' ' * ((per - 2) ~/ 2);
        final on = item.fill >= 1;
        final last = i == widget.max - 1;
        final mark = termControlSize(
          own,
          Size(grid.cols(per + (i == 0 ? 1 : 0)), height),
        );
        final face = SizedBox(
          width: mark.width,
          height: mark.height,
          child: ColoredBox(
            color: focused ? theme.accent : const Color(0x00000000),
            child: Align(
              alignment: AlignmentDirectional.centerStart,
              child: Text.rich(
                TextSpan(
                  style: theme.textStyle.merge(own.textStyle),
                  children: [
                    if (i == 0)
                      TextSpan(text: focused ? '[' : ' ', style: bracket),
                    TextSpan(
                      text: '$pad${on ? '*' : '·'}$pad',
                      style: TextStyle(
                        color: focused
                            ? theme.onAccent
                            : on
                            ? (item.isPreview ? theme.foreground : given)
                            : left,
                      ),
                    ),
                    if (last)
                      TextSpan(text: focused ? ']' : ' ', style: bracket)
                    else
                      const TextSpan(text: ' '),
                  ],
                ),
                maxLines: 1,
                softWrap: false,
              ),
            ),
          ),
        );
        final shown = termCursorOver(
          [widget.style, theme.components.rating],
          states,
          face,
        );
        if (i != 0 || change == null) return shown;
        // A tap on the cell before the first mark gives none, as it always
        // has; ui_core's rating puts a tap there on the first.
        return Stack(
          children: [
            shown,
            PositionedDirectional(
              start: 0,
              top: 0,
              bottom: 0,
              width: cw,
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                excludeFromSemantics: true,
                onTap: () {
                  if (widget.value != 0) change(0);
                },
              ),
            ),
          ],
        );
      },
    );
    if (!widget.showCount) return marks;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        marks,
        SizedBox(width: cw),
        ExcludeSemantics(child: Text(_count(context), style: theme.dimStyle)),
      ],
    );
  }
}

// A rule across the cells, heavy in [fill] from [start] to [end], with a
// block for each of [thumbs] (fractions of the span between [inset]s),
// each on the nearest cell.
class _RailPainter extends CustomPainter {
  _RailPainter({
    required this.grid,
    required this.start,
    required this.end,
    required this.thumbs,
    required this.focused,
    this.pressed = const [],
    required this.rule,
    required this.fill,
    required this.thumb,
    required this.cursor,
    required this.knockout,
    required this.stroke,
    required this.textDirection,
    required this.inset,
    this.thumbShape,
  });

  // An app's shape for the block.
  final OutlinedBorder? thumbShape;

  final TermGrid grid;
  final double start;
  final double end;
  final List<double> thumbs;
  final List<double> focused;

  /// How far each thumb is in hand: it fills its whole cell, in the fill.
  final List<double> pressed;
  final Color rule;
  final Color fill;
  final Color thumb;

  /// The keyboard's cursor: a block of it a line tall across the whole
  /// rail, the rule, the heavy part and the thumb cut out of it in
  /// [knockout].
  final Color cursor;
  final Color knockout;
  final double stroke;
  final TextDirection textDirection;
  final double inset;

  /// The cell a block at [t] (0 to 1) sits on, in a rail of [size] whose
  /// cells are [cellWidth] wide.
  static Rect cellOf(
    double t,
    Size size,
    double cellWidth,
    TextDirection textDirection,
  ) {
    final cells = math.max(1, (size.width / cellWidth).floor());
    final cell = (t * (cells - 1)).round();
    final left = textDirection == TextDirection.rtl
        ? size.width - (cell + 1) * cellWidth
        : cell * cellWidth;
    return Rect.fromLTWH(left, 0, cellWidth, size.height);
  }

  @override
  void paint(Canvas canvas, Size size) {
    final cw = grid.cellWidth;
    final y = size.height / 2;
    final x0 = inset;
    final x1 = size.width - inset;
    double at(double f) {
      final x = x0 + (x1 - x0) * f;
      return textDirection == TextDirection.rtl ? size.width - x : x;
    }

    var c = 0.0;
    for (final f in focused) {
      c = math.max(c, f.clamp(0.0, 1.0));
    }
    if (c > 0) {
      final lh = grid.lineHeight;
      canvas.drawRect(
        Rect.fromLTRB(0, y - lh / 2, size.width, y + lh / 2),
        Paint()..color = cursor.withValues(alpha: cursor.a * c),
      );
    }
    canvas.drawLine(
      Offset(x0, y),
      Offset(x1, y),
      Paint()
        ..color = Color.lerp(rule, knockout, c)!
        ..strokeWidth = stroke,
    );
    // A thumb on the nearest cell: the block steps, as a terminal's would.
    Rect cellOf(double t) => _RailPainter.cellOf(t, size, cw, textDirection);

    final a = at(start);
    // One thumb: the heavy part runs to its block's middle.
    final b = thumbs.length == 1 ? cellOf(thumbs.first).center.dx : at(end);
    canvas.drawLine(
      Offset(math.min(a, b), y),
      Offset(math.max(a, b), y),
      Paint()
        ..color = Color.lerp(fill, knockout, c)!
        ..strokeWidth = stroke * 3,
    );
    for (final (i, t) in thumbs.indexed) {
      final rect = cellOf(t);
      final p = (i < pressed.length ? pressed[i] : 0.0).clamp(0.0, 1.0);
      final block = rect.deflate(size.height * 0.08 * (1 - p));
      final paint = Paint()
        ..color = Color.lerp(Color.lerp(thumb, fill, p), knockout, c)!;
      final shape = thumbShape;
      if (shape == null) {
        canvas.drawRect(block, paint);
      } else {
        canvas.drawPath(
          shape.getOuterPath(block, textDirection: textDirection),
          paint,
        );
      }
    }
  }

  @override
  bool shouldRepaint(_RailPainter old) =>
      old.start != start ||
      old.end != end ||
      !listEquals(old.thumbs, thumbs) ||
      !listEquals(old.focused, focused) ||
      !listEquals(old.pressed, pressed) ||
      old.rule != rule ||
      old.fill != fill ||
      old.thumb != thumb ||
      old.cursor != cursor ||
      old.knockout != knockout ||
      old.grid != grid ||
      old.inset != inset ||
      old.textDirection != textDirection ||
      old.thumbShape != thumbShape;
}

// A thumb: a block one cell wide; under the keyboard's [cursor], a block
// of [cursorColor] over its cell and the cells either side, the thumb cut
// out of it in [knockout].
class _BlockPainter extends CustomPainter {
  const _BlockPainter({
    required this.color,
    required this.cursor,
    required this.cursorColor,
    required this.knockout,
    required this.cellWidth,
    this.shape,
    this.direction = TextDirection.ltr,
  });

  final OutlinedBorder? shape;
  final TextDirection direction;

  final Color color;
  final double cursor;
  final Color cursorColor;
  final Color knockout;
  final double cellWidth;

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    final f = cursor.clamp(0.0, 1.0);
    if (f > 0) {
      canvas.drawRect(
        Rect.fromLTRB(-cellWidth, 0, size.width + cellWidth, size.height),
        Paint()..color = cursorColor.withValues(alpha: cursorColor.a * f),
      );
    }
    final block = rect.deflate(size.height * 0.08);
    final paint = Paint()..color = Color.lerp(color, knockout, f)!;
    final outline = shape;
    if (outline == null) {
      canvas.drawRect(block, paint);
    } else {
      canvas.drawPath(
        outline.getOuterPath(block, textDirection: direction),
        paint,
      );
    }
  }

  @override
  bool shouldRepaint(_BlockPainter old) =>
      old.color != color ||
      old.cursor != cursor ||
      old.cursorColor != cursorColor ||
      old.knockout != knockout ||
      old.cellWidth != cellWidth ||
      old.shape != shape ||
      old.direction != direction;
}
