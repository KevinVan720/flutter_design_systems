/// A board with columns of cards.
library;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import 'component_themes.dart';
import 'parts/caps.dart';
import 'parts/common.dart';
import 'parts/face.dart';
import 'pixels.dart';
import 'press.dart';
import 'theme.dart';
import 'tokens.dart';

export 'package:ui_core/ui_core.dart'
    show RawBoardColumn, RawBoardMove, RawBoardPlace;

/// Columns of cards that can be moved from one to another, like the steps of a
/// job.
///
/// You keep the lists: [onMove] tells you where a card was put, and the board
/// shows what [columns] then says. It needs a limited height, such as from an
/// [Expanded] or a [SizedBox]. With the keyboard, Space picks a card up and
/// puts it down.
///
/// ```dart
/// SizedBox(height: 400, child: RetroDesktopBoard<String>(columns: const [RawBoardColumn(id: 'todo', label: 'To do', items: ['Order paper']), RawBoardColumn(id: 'done', label: 'Done', items: [])], labelOf: (item) => item, itemBuilder: (context, item) => Text(item), onMove: (move) {}))
/// ```
class RetroDesktopBoard<T extends Object> extends StatelessWidget {
  /// A board with [columns].
  const RetroDesktopBoard({
    super.key,
    required this.columns,
    required this.labelOf,
    required this.itemBuilder,
    this.onMove,
    this.canMove,
    this.keyOf,
    this.onActivate,
    this.columnWidth = 264,
    this.padding = EdgeInsets.zero,
    this.controller,
    this.semanticLabel,
    this.style,
  });

  /// The columns.
  final List<RawBoardColumn<T>> columns;

  /// The name of a card for a screen reader.
  final String Function(T item) labelOf;

  /// Builds what is on a card.
  final Widget Function(BuildContext context, T item) itemBuilder;

  /// Called with where a card was put; null: cards can't be moved.
  final ValueChanged<RawBoardMove<T>>? onMove;

  /// Whether a card can go to a place; null allows all.
  final bool Function(RawBoardMove<T> move)? canMove;

  /// What identifies a card, such as its id; null takes the card itself.
  final Object Function(T item)? keyOf;

  /// Called when a card is pressed; null does nothing.
  final ValueChanged<T>? onActivate;

  /// The width of a column where they don't all fit; otherwise they share the
  /// board's width.
  final double columnWidth;

  /// The space around the columns.
  final EdgeInsets padding;

  /// Scrolls the board sideways; dispose it yourself.
  final ScrollController? controller;

  /// The name for a screen reader.
  final String? semanticLabel;

  /// Its style, over [RetroDesktopThemeData.boardTheme] and
  /// [RetroDesktopThemeData.cardTheme].
  final RetroDesktopStyle? style;

  @override
  Widget build(BuildContext context) {
    final t = RetroDesktopTheme.of(context);
    final c = t.colors;
    return RawBoard<T>(
      columns: columns,
      labelOf: labelOf,
      onMove: onMove,
      canMove: canMove,
      keyOf: keyOf,
      onActivate: onActivate,
      columnWidth: columnWidth,
      padding: padding,
      controller: controller,
      semanticLabel: semanticLabel,
      columnSpacing: RetroDesktopSpacing.s12,
      itemSpacing: RetroDesktopSpacing.s8,
      itemsPadding: const EdgeInsets.all(RetroDesktopSpacing.s8),
      // The place it goes to, in the highlight and the card's own outline.
      slotBuilder: (context) => DecoratedBox(
        decoration: ShapeDecoration(
          color: c.highlightContainer,
          shape: _outline(context, t).copyWith(
            side: BorderSide(color: c.highlight, width: t.strokes.hairline),
          ),
        ),
      ),
      columnBuilder: (context, column, cards) => retroDesktopSunkenBox(
        context,
        states: const {},
        padding: EdgeInsets.zero,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _Heading(details: column),
            Expanded(child: cards),
          ],
        ),
      ),
      itemBuilder: (context, item, details) =>
          _card(context, details, itemBuilder(context, item)),
    );
  }

  OutlinedBorder _outline(
    BuildContext context,
    RetroDesktopThemeData t, [
    Set<WidgetState> states = const {},
  ]) => retroDesktopOutlineOf(
    context,
    own: t.shapes.medium,
    style: style,
    component: t.boardTheme.over(t.cardTheme),
    states: states,
  );

  Widget _card(
    BuildContext context,
    RawBoardItemDetails details,
    Widget child,
  ) {
    final t = RetroDesktopTheme.of(context);
    final c = t.colors;
    final states = details.states;
    final held = details.isDragged;
    final face = retroDesktopSurface(
      states: {
        for (final state in states)
          if (state == WidgetState.focused ||
              state == WidgetState.pressed && !held)
            state,
      },
      scale: RetroDesktopSurfaceScale.surface,
      style: style,
      component: t.boardTheme
          .over(t.cardTheme)
          .over(
            RetroDesktopStyle(
              backgroundColor: WidgetStatePropertyAll(c.platinum),
              foregroundColor: WidgetStatePropertyAll(c.text),
              textStyle: WidgetStatePropertyAll(t.textTheme.body),
            ),
          ),
      padding: const EdgeInsets.symmetric(
        horizontal: RetroDesktopSpacing.s10,
        vertical: RetroDesktopSpacing.s8,
      ),
      child: SizedBox(width: double.infinity, child: child),
    );
    // The same tree in the hand as in the list: what is on the card keeps its
    // state.
    return RetroDesktopPixelPaint(
      foreground: true,
      painter: _Dots(held ? c.text : const Color(0x00000000)),
      child: Opacity(
        opacity: held ? .82 : 1,
        // The board's own press offers a surface no ring to draw.
        child: RetroDesktopHighlight(
          shape: _outline(context, t, states),
          focused: states.contains(WidgetState.focused),
          insideColor: t.focus.dotted ? c.text : null,
          child: face,
        ),
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(
        IterableProperty<String>('columns', [for (final c in columns) c.label]),
      )
      ..add(ObjectFlagProperty<String Function(T item)>.has('labelOf', labelOf))
      ..add(
        ObjectFlagProperty<Widget Function(BuildContext context, T item)>.has(
          'itemBuilder',
          itemBuilder,
        ),
      )
      ..add(
        ObjectFlagProperty<ValueChanged<RawBoardMove<T>>>.has('onMove', onMove),
      )
      ..add(
        ObjectFlagProperty<bool Function(RawBoardMove<T> move)>.has(
          'canMove',
          canMove,
        ),
      )
      ..add(ObjectFlagProperty<Object Function(T item)>.has('keyOf', keyOf))
      ..add(ObjectFlagProperty<ValueChanged<T>>.has('onActivate', onActivate))
      ..add(DoubleProperty('columnWidth', columnWidth, defaultValue: 264.0))
      ..add(
        DiagnosticsProperty<EdgeInsets>(
          'padding',
          padding,
          defaultValue: EdgeInsets.zero,
        ),
      )
      ..add(
        DiagnosticsProperty<ScrollController>(
          'controller',
          controller,
          defaultValue: null,
        ),
      )
      ..add(StringProperty('semanticLabel', semanticLabel, defaultValue: null))
      ..add(
        DiagnosticsProperty<RetroDesktopStyle>(
          'style',
          style,
          defaultValue: null,
        ),
      );
  }
}

// A column's name on a list's head, with the number of cards in it, and the
// app's own at its end. While a card is over the column, the head is lit.
class _Heading extends StatelessWidget {
  const _Heading({required this.details});

  final RawBoardColumnDetails<Object> details;

  @override
  Widget build(BuildContext context) {
    final t = RetroDesktopTheme.of(context);
    final c = t.colors;
    final column = details.column;
    final lit = details.isTarget;
    final ink = lit ? c.onHighlight : c.text;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: lit ? c.highlight : c.platinumLight,
        border: Border(bottom: BorderSide(color: c.outline)),
      ),
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 32),
        child: Padding(
          padding: const EdgeInsetsDirectional.fromSTEB(
            RetroDesktopSpacing.s10,
            RetroDesktopSpacing.s4,
            RetroDesktopSpacing.s4,
            RetroDesktopSpacing.s4 + RetroDesktopSpacing.px,
          ),
          child: RetroDesktopLitRow(
            lit: lit,
            child: Row(
              children: [
                Expanded(
                  child: Row(
                    spacing: RetroDesktopSpacing.s8,
                    children: [
                      Flexible(
                        child: Semantics(
                          header: true,
                          child: DefaultTextStyle.merge(
                            style: t.textTheme.chrome.copyWith(color: ink),
                            child: RetroDesktopCaps(
                              column.labelWidget ?? Text(column.label),
                            ),
                          ),
                        ),
                      ),
                      if (column.labelWidget == null)
                        RetroDesktopCaps(
                          Text(
                            RawWidgetsLocalizations.of(context)
                                .formatDecimal(details.count),
                            style: t.textTheme.caption.copyWith(
                              color: lit ? c.onHighlight : c.textSecondary,
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
                ?column.trailing,
              ],
            ),
          ),
        ),
      ),
    );
  }
}

// An outline of dots, a pixel on and a pixel off.
class _Dots extends RetroDesktopPixelPainter {
  const _Dots(this.color);

  final Color color;

  @override
  void paint(RetroDesktopPixelGrid px, Size size) {
    if (color.a == 0) return;
    final box = px.snap(Offset.zero & size);
    final dot = Paint()..color = color;
    final w = px.hairX, h = px.hair;
    for (var x = box.left; x < box.right; x += 3 * w) {
      px.canvas
        ..drawRect(Rect.fromLTWH(x, box.top, 2 * w, h), dot)
        ..drawRect(Rect.fromLTWH(x, box.bottom - h, 2 * w, h), dot);
    }
    for (var y = box.top; y < box.bottom; y += 3 * h) {
      px.canvas
        ..drawRect(Rect.fromLTWH(box.left, y, w, 2 * h), dot)
        ..drawRect(Rect.fromLTWH(box.right - w, y, w, 2 * h), dot);
    }
  }

  @override
  bool shouldRepaint(_Dots old) => old.color != color;
}
