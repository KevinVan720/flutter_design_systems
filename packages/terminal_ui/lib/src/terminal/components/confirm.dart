/// Confirmations nobody gives by accident: a knob slid along a line of cells,
/// and a button held until its cells are full.
library;

import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../grid.dart';
import '../primitives/box.dart';
import '../primitives/control.dart';
import '../primitives/pointer.dart';
import '../primitives/spring.dart';
import '../primitives/style_slots.dart';
import '../primitives/words.dart';
import '../style.dart';
import '../theme.dart';
import 'work_mark.dart';

export 'package:ui_core/ui_core.dart'
    show RawConfirmCallback, RawConfirmErrorCallback;

// The knob's cells: a bracket, a space, its glyph, a space, a bracket.
const int _knob = 5;

/// Slide to confirm: a bracketed knob on a line of empty cells, for a step that
/// should never happen by accident, like paying. The knob goes with the finger
/// or the mouse from cell to cell and fills the cells behind it. At the end it
/// confirms; let go before, it runs back.
///
/// [onConfirm] may return a Future: the spinner turns in the knob, then a `✓`
/// with the line in green, or the knob goes back when it fails. Done stays done;
/// to start again, give it a new key.
///
/// Without sliding: press the knob, then the place that lights up at the end of
/// the line. With the keyboard, the arrow keys and End move the knob and Enter
/// confirms at the end. In a right-to-left page it runs to the left.
///
/// ```dart
/// TermSlideToConfirm(
///   label: r'slide to pay $48.00',
///   doneLabel: r'paid $48.00',
///   onConfirm: pay,
/// )
/// ```
class TermSlideToConfirm extends StatelessWidget {
  /// A line of cells that says [label] and calls [onConfirm] at its end.
  const TermSlideToConfirm({
    super.key,
    required this.label,
    required this.onConfirm,
    this.workingLabel,
    this.doneLabel,
    this.icon,
    this.isDestructiveAction = false,
    this.onError,
    this.focusNode,
    this.autofocus = false,
    this.style,
  });

  /// The words on the line: what sliding does.
  final String label;

  /// Called at the end; null turns it off. While the Future it returns runs,
  /// it can't be slid again.
  final RawConfirmCallback? onConfirm;

  /// The words while [onConfirm]'s Future runs; null: "working".
  final String? workingLabel;

  /// The words once it is done; null: "done".
  final String? doneLabel;

  /// The glyph in the knob; null: an arrow.
  final Widget? icon;

  /// Whether it deletes something: the cells fill in the danger colour.
  final bool isDestructiveAction;

  /// Hears what [onConfirm] failed with; null: Flutter's error report does.
  final RawConfirmErrorCallback? onError;

  /// {@macro term.focusNode}
  final FocusNode? focusNode;

  /// {@macro term.autofocus}
  final bool autofocus;

  /// Overrides, over the theme's [TermComponentThemes.confirm]: `fill` the
  /// cells behind the knob, `foreground` the words, `edge` the frame.
  ///
  /// Reads only `fill`, `foreground`, `edge`, `side`, `shape`,
  /// `borderRadius`, `corners` and `textStyle`.
  final TermStyle? style;

  @override
  Widget build(BuildContext context) {
    final grid = context.termGrid;
    return LayoutBuilder(
      builder: (context, box) {
        final cells = math.max(
          _knob * 2 + 3,
          box.hasBoundedWidth ? grid.colsIn(box.maxWidth) : 40,
        );
        return Align(
          alignment: AlignmentDirectional.centerStart,
          widthFactor: 1,
          heightFactor: 1,
          child: SizedBox(
            width: grid.cols(cells),
            child: RawSlideToConfirm(
              label: label,
              workingLabel: workingLabel,
              doneLabel: doneLabel,
              onConfirm: onConfirm,
              onError: onError,
              focusNode: focusNode,
              autofocus: autofocus,
              // With the frame's cell on either side.
              thumbExtent: grid.cols(_knob + 2),
              builder: (context, details) => _draw(context, details, cells - 2),
            ),
          ),
        );
      },
    );
  }

  Widget _draw(BuildContext context, RawConfirmDetails details, int cells) {
    final theme = TermTheme.of(context);
    final grid = context.termGrid;
    final own = RawStyleOf([style, theme.components.confirm], details.states);
    final state = details.state;
    final off = details.states.contains(WidgetState.disabled);
    final failed = state == RawWorkState.failed;
    final done = state == RawWorkState.done;
    final fill = done
        ? theme.success
        : own.backgroundColor ??
              (isDestructiveAction ? theme.danger : theme.accent);
    final onFill = fill == theme.accent ? theme.onAccent : theme.background;
    final ink = off
        ? theme.rule
        : failed
        ? theme.danger
        : own.foregroundColor ?? theme.foreground;
    final words = theme.textStyle.merge(own.textStyle);
    final l = RawWidgetsLocalizations.of(context);
    String state0(RawWorkState state) =>
        termSmall(context, l.workStateLabel(state));
    // Every word the line may have to say: where the longest fits between the
    // knob's two ends they stand on it, else on lines of their own over it, so
    // the frame is as tall from first to last.
    final all = {
      label,
      workingLabel ?? state0(RawWorkState.working),
      doneLabel ?? state0(RawWorkState.done),
      '${theme.glyphs.cross} ${state0(RawWorkState.failed)}',
      termSmall(context, l.pressToConfirmLabel(l.keyboardKeyEnter)),
    };
    final room = grid.cols(cells - 2 * (_knob + 1));
    final inline = all.every((word) => grid.widthOf(word) <= room + 0.5);
    final said = _said(context, details);
    // The knob's first cell, and the cells filled up to it.
    final at = ((cells - _knob) * details.progress).round();
    final wide = (grid.widthOf(said) / grid.cellWidth).round();
    final from = (cells - wide) ~/ 2;
    Widget line(Color ink) => Padding(
      padding: EdgeInsetsDirectional.only(start: grid.cols(from)),
      child: Text(
        said,
        maxLines: 1,
        softWrap: false,
        style: words.copyWith(color: ink),
      ),
    );
    final track = SizedBox(
      height: grid.lineHeight,
      width: grid.cols(cells),
      child: CustomPaint(
        painter: _CellsPainter(
          grid: grid,
          filled: at,
          color: fill,
          empty: theme.rule,
          clear: [
            (at, at + _knob),
            if (inline) (from - 1, from + wide + 1),
            if (details.isArmed) (cells - _knob, cells),
          ],
          textDirection: Directionality.of(context),
        ),
        child: Stack(
          children: [
            if (inline) ...[
              Positioned.fill(
                child: _Cells(
                  grid: grid,
                  from: at + _knob,
                  to: cells,
                  child: line(ink),
                ),
              ),
              Positioned.fill(
                child: _Cells(grid: grid, from: 0, to: at, child: line(onFill)),
              ),
            ],
            if (details.isArmed)
              PositionedDirectional(
                end: 0,
                child: _Knob(
                  fill: theme.accent,
                  ink: theme.onAccent,
                  edge: theme.accent,
                  child: Text(theme.glyphs.check),
                ),
              ),
            PositionedDirectional(
              start: grid.cols(at),
              child: _knobOf(context, details, at: at, off: off),
            ),
          ],
        ),
      ),
    );
    final outline = termOutlineOf(own);
    return TermSpring(
      target: details.states.contains(WidgetState.focused) ? 1 : 0,
      token: theme.motion.move,
      spatial: true,
      focus: true,
      builder: (context, focus, child) {
        final line = termSideOf(
          own,
          failed
              ? theme.danger
              : Color.lerp(
                  own.sideColor ?? theme.rule,
                  theme.accent,
                  focus.clamp(0, 1),
                )!,
          termStrokeWidth(theme, grid),
        );
        return CustomPaint(
          painter: TermFramePainter(
            box: theme.box,
            glyphStyle: theme.textStyle,
            grid: grid,
            color: line.color,
            stroke: line.width,
            doubled: focus,
            outline: outline,
            textDirection: Directionality.of(context),
          ),
          child: child,
        );
      },
      child: Padding(
        padding: EdgeInsets.symmetric(
          horizontal: grid.cellWidth,
          vertical: grid.lineHeight,
        ),
        child: inline
            ? track
            : Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Padding(
                    padding: grid.cells(1),
                    child: Stack(
                      alignment: Alignment.center,
                      children: [
                        for (final word in {...all, said})
                          Visibility.maintain(
                            visible: word == said,
                            child: Text(
                              word,
                              textAlign: TextAlign.center,
                              style: words.copyWith(color: ink),
                            ),
                          ),
                      ],
                    ),
                  ),
                  track,
                ],
              ),
      ),
    );
  }

  // The knob: brackets and an arrow at rest, in inverse video in hand and on its
  // way, as a button's cells are.
  Widget _knobOf(
    BuildContext context,
    RawConfirmDetails details, {
    required int at,
    required bool off,
  }) {
    final theme = TermTheme.of(context);
    final state = details.state;
    final held = at > 0 || details.states.contains(WidgetState.pressed);
    final ink = off
        ? theme.rule
        : held
        ? theme.background
        : isDestructiveAction
        ? theme.danger
        : theme.accent;
    final rtl = Directionality.of(context) == TextDirection.rtl;
    return _Knob(
      fill: held ? theme.foreground : null,
      ink: ink,
      edge: off
          ? theme.rule
          : held
          ? theme.foreground
          : termHoverTextColor(
              theme,
              theme.rule,
              details.states,
              to: isDestructiveAction ? theme.danger : null,
            ),
      child: switch (state) {
        RawWorkState.working || RawWorkState.done => TermWorkMark(
          state: state,
          semanticLabel: '',
          style: TermStyle(foregroundColor: WidgetStatePropertyAll(ink)),
        ),
        _ => icon ?? Text(rtl ? theme.glyphs.back : theme.glyphs.forward),
      },
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(StringProperty('label', label))
      ..add(ObjectFlagProperty<RawConfirmCallback>.has('onConfirm', onConfirm))
      ..add(StringProperty('workingLabel', workingLabel, defaultValue: null))
      ..add(StringProperty('doneLabel', doneLabel, defaultValue: null))
      ..add(
        FlagProperty(
          'isDestructiveAction',
          value: isDestructiveAction,
          ifTrue: 'destructive',
        ),
      )
      ..add(ObjectFlagProperty.has('onError', onError))
      ..add(
        DiagnosticsProperty<FocusNode>(
          'focusNode',
          focusNode,
          defaultValue: null,
        ),
      )
      ..add(FlagProperty('autofocus', value: autofocus, ifTrue: 'autofocus'))
      ..add(DiagnosticsProperty<TermStyle>('style', style, defaultValue: null));
  }
}

/// Hold to confirm: a button whose cells fill one by one while it is held, for a
/// step that should never happen by accident, like deleting. Full, it confirms;
/// let go before, it empties and says to keep holding.
///
/// [onConfirm] may return a Future: the button shows the spinner, then a `✓`, or
/// a `✗` when it failed. Done stays done; to start again, give it a new key.
///
/// Enter or Space held fills it as well. A screen reader gets two steps in its
/// place.
///
/// ```dart
/// TermHoldToConfirm(
///   label: 'hold to delete',
///   isDestructiveAction: true,
///   onConfirm: delete,
/// )
/// ```
class TermHoldToConfirm extends StatelessWidget {
  /// A button that says [label] and calls [onConfirm] once it is full.
  const TermHoldToConfirm({
    super.key,
    required this.label,
    required this.onConfirm,
    this.duration = const Duration(milliseconds: 1100),
    this.workingLabel,
    this.doneLabel,
    this.icon,
    this.isDestructiveAction = false,
    this.onError,
    this.focusNode,
    this.autofocus = false,
    this.style,
  });

  /// The words in the brackets: what holding does.
  final String label;

  /// Called once it is full; null turns it off. While the Future it returns
  /// runs, it can't be held again.
  final RawConfirmCallback? onConfirm;

  /// How long it is held.
  final Duration duration;

  /// The words while [onConfirm]'s Future runs; null: "working".
  final String? workingLabel;

  /// The words once it is done; null: "done".
  final String? doneLabel;

  /// The glyph before the words; null: none, or the danger's `✗`.
  final Widget? icon;

  /// Whether it deletes something: in the danger colour, `✗` before the words.
  final bool isDestructiveAction;

  /// Hears what [onConfirm] failed with; null: Flutter's error report does.
  final RawConfirmErrorCallback? onError;

  /// {@macro term.focusNode}
  final FocusNode? focusNode;

  /// {@macro term.autofocus}
  final bool autofocus;

  /// Overrides, over the theme's [TermComponentThemes.confirm]: `fill` the
  /// cells filled, `foreground` the glyph and the words, `edge` the brackets.
  ///
  /// Reads only `fill`, `foreground`, `edge`, `side`, `shape`,
  /// `borderRadius`, `corners` and `textStyle`.
  final TermStyle? style;

  @override
  Widget build(BuildContext context) => TermTapTarget(
    child: RawHoldToConfirm(
      label: label,
      workingLabel: workingLabel,
      doneLabel: doneLabel,
      duration: duration,
      onConfirm: onConfirm,
      onError: onError,
      focusNode: focusNode,
      autofocus: autofocus,
      builder: _draw,
    ),
  );

  Widget _draw(BuildContext context, RawConfirmDetails details) {
    final theme = TermTheme.of(context);
    final grid = context.termGrid;
    final own = RawStyleOf([style, theme.components.confirm], details.states);
    final state = details.state;
    final off = details.states.contains(WidgetState.disabled);
    final pressed = details.states.contains(WidgetState.pressed);
    final base = isDestructiveAction ? theme.danger : theme.foreground;
    final rest = off
        ? theme.rule
        : switch (state) {
            RawWorkState.done => theme.success,
            RawWorkState.failed => theme.danger,
            _ => own.foregroundColor ?? base,
          };
    final fill = own.backgroundColor ?? base;
    final style0 = theme.textStyle.merge(own.textStyle);

    // The mark and the words, in [ink]: as wide as the words at rest, so a word
    // of help in their place moves nothing beside the button.
    Widget content(Color ink) {
      final words = style0.copyWith(color: ink);
      final sign = switch (state) {
        RawWorkState.waiting =>
          icon ?? (isDestructiveAction ? Text(theme.glyphs.cross) : null),
        _ => TermWorkMark(
          state: state,
          semanticLabel: '',
          style: TermStyle(foregroundColor: WidgetStatePropertyAll(ink)),
        ),
      };
      Widget line(Widget? sign, String text) => Row(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (sign != null) ...[
            termLabel(context, sign, style: words, maxLines: 1),
            SizedBox(width: grid.cellWidth),
          ],
          Flexible(
            child: Text(text, textAlign: TextAlign.center, style: words),
          ),
        ],
      );
      return Stack(
        alignment: Alignment.center,
        children: [
          Visibility.maintain(
            visible: false,
            child: line(
              icon != null || isDestructiveAction ? const Text(' ') : null,
              label,
            ),
          ),
          line(sign, _said(context, details, marked: false)),
        ],
      );
    }

    return TermSpring(
      // A press shows as the press, the cursor stepping aside for it.
      target: details.states.contains(WidgetState.focused) && !pressed ? 1 : 0,
      token: theme.motion.move,
      spatial: true,
      focus: true,
      builder: (context, focus, _) {
        final line = termSideOf(
          own,
          own.sideColor ??
              (off
                  ? theme.rule.withValues(alpha: 0.6)
                  : pressed
                  ? base
                  : termHoverTextColor(
                      theme,
                      theme.rule,
                      details.states,
                      to: isDestructiveAction ? theme.danger : null,
                    )),
          termStrokeWidth(theme, grid),
        );
        return CustomPaint(
          painter: TermBracketPainter(
            brackets: theme.brackets.button,
            glyphStyle: theme.textStyle,
            cursorShape: theme.cursor.shape,
            grid: grid,
            color: line.color,
            stroke: line.width,
            cursor: focus,
            cursorColor: theme.cursorColor,
            knockout: theme.onAccent,
            spansHeight: true,
            outline: termOutlineOf(own),
            textDirection: Directionality.of(context),
          ),
          child: ConstrainedBox(
            constraints: BoxConstraints(minHeight: grid.lineHeight),
            child: Stack(
              children: [
                Padding(
                  padding: grid.cells(2),
                  child: content(termCursorTextColor(theme, rest, focus)),
                ),
                if (state == RawWorkState.waiting && details.progress > 0)
                  Positioned.fill(
                    child: _Cells(
                      grid: grid,
                      from: 1,
                      share: details.progress,
                      child: ColoredBox(
                        color: fill,
                        child: Padding(
                          padding: grid.cells(2),
                          child: Center(child: content(theme.background)),
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        );
      },
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(StringProperty('label', label))
      ..add(ObjectFlagProperty<RawConfirmCallback>.has('onConfirm', onConfirm))
      ..add(StringProperty('workingLabel', workingLabel, defaultValue: null))
      ..add(StringProperty('doneLabel', doneLabel, defaultValue: null))
      ..add(
        FlagProperty(
          'isDestructiveAction',
          value: isDestructiveAction,
          ifTrue: 'destructive',
        ),
      )
      ..add(ObjectFlagProperty.has('onError', onError))
      ..add(
        DiagnosticsProperty<FocusNode>(
          'focusNode',
          focusNode,
          defaultValue: null,
        ),
      )
      ..add(FlagProperty('autofocus', value: autofocus, ifTrue: 'autofocus'))
      ..add(
        DiagnosticsProperty<Duration>(
          'duration',
          duration,
          defaultValue: const Duration(milliseconds: 1100),
        ),
      )
      ..add(DiagnosticsProperty<TermStyle>('style', style, defaultValue: null));
  }
}

// The words to show: the app's as given, ui_core's as Terminal's own stand. On a
// line of cells a failure has its mark in the words.
String _said(
  BuildContext context,
  RawConfirmDetails details, {
  bool marked = true,
}) {
  final l = RawWidgetsLocalizations.of(context);
  final word = details.label;
  final given =
      word == l.workStateLabel(details.state) ||
          word == l.keepHoldingLabel ||
          word == l.pressToConfirmLabel(l.keyboardKeyEnter)
      ? termSmall(context, word)
      : word;
  return marked && details.state == RawWorkState.failed
      ? '${context.termGlyphs.cross} $given'
      : given;
}

// A bracketed cell with something in it: the knob, and the place it goes to.
class _Knob extends StatelessWidget {
  const _Knob({
    required this.fill,
    required this.ink,
    required this.edge,
    required this.child,
  });

  final Color? fill;
  final Color ink;
  final Color edge;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final theme = TermTheme.of(context);
    final grid = context.termGrid;
    final ground = fill;
    Widget knob = SizedBox(
      width: grid.cols(_knob),
      height: grid.lineHeight,
      child: CustomPaint(
        painter: TermBracketPainter(
          brackets: theme.brackets.button,
          glyphStyle: theme.textStyle,
          grid: grid,
          color: ground == null ? edge : ink,
          stroke: termStrokeWidth(theme, grid),
          textDirection: Directionality.of(context),
        ),
        child: Center(
          child: termLabel(
            context,
            child,
            maxLines: 1,
            softWrap: false,
            style: theme.boldStyle.copyWith(color: ink),
          ),
        ),
      ),
    );
    // In inverse video the whole of it is a block, its brackets cut out.
    if (ground != null) knob = ColoredBox(color: ground, child: knob);
    return knob;
  }
}

// [child] shown in the cells from [from] to [to] alone, or in [share] of those
// between the first and the last: words in inverse video where the fill is.
class _Cells extends StatelessWidget {
  const _Cells({
    required this.grid,
    required this.from,
    this.to = 0,
    this.share,
    required this.child,
  });

  final TermGrid grid;
  final int from;
  final int to;
  final double? share;
  final Widget child;

  @override
  Widget build(BuildContext context) => ClipRect(
    clipper: _CellClip(
      grid: grid,
      from: from,
      to: to,
      share: share,
      rtl: Directionality.of(context) == TextDirection.rtl,
    ),
    child: child,
  );
}

class _CellClip extends CustomClipper<Rect> {
  const _CellClip({
    required this.grid,
    required this.from,
    required this.to,
    required this.share,
    required this.rtl,
  });

  final TermGrid grid;
  final int from;
  final int to;
  final double? share;
  final bool rtl;

  @override
  Rect getClip(Size size) {
    final part = share;
    final last = part == null
        ? to
        : from + ((grid.colsIn(size.width) - 2 * from) * part).round();
    final start = grid.cols(from);
    final end = math.max(start, grid.cols(last));
    return rtl
        ? Rect.fromLTRB(size.width - end, 0, size.width - start, size.height)
        : Rect.fromLTRB(start, 0, end, size.height);
  }

  @override
  bool shouldReclip(_CellClip old) =>
      old.grid != grid ||
      old.from != from ||
      old.to != to ||
      old.share != share ||
      old.rtl != rtl;
}

// A line of cells: the first ones filled, a dot in each of the rest, as in a
// meter, but for the cells something stands in.
class _CellsPainter extends CustomPainter {
  const _CellsPainter({
    required this.grid,
    required this.filled,
    required this.color,
    required this.empty,
    required this.clear,
    required this.textDirection,
  });

  final TermGrid grid;
  final int filled;
  final Color color;
  final Color empty;
  final List<(int, int)> clear;
  final TextDirection textDirection;

  @override
  void paint(Canvas canvas, Size size) {
    final cw = grid.cellWidth;
    final cells = grid.colsIn(size.width);
    final rtl = textDirection == TextDirection.rtl;
    if (filled > 0) {
      final width = cw * filled;
      canvas.drawRect(
        Rect.fromLTWH(rtl ? size.width - width : 0, 0, width, size.height),
        Paint()..color = color,
      );
    }
    final dot = Paint()..color = empty;
    final radius = grid.fontSize * 0.1;
    for (var i = filled; i < cells; i++) {
      if (clear.any((c) => i >= c.$1 && i < c.$2)) continue;
      final x = cw * (i + 0.5);
      canvas.drawCircle(
        Offset(rtl ? size.width - x : x, size.height / 2),
        radius,
        dot,
      );
    }
  }

  @override
  bool shouldRepaint(_CellsPainter old) =>
      old.grid != grid ||
      old.filled != filled ||
      old.color != color ||
      old.empty != empty ||
      !listEquals(old.clear, clear) ||
      old.textDirection != textDirection;
}
