/// A board: columns of the app's own cards, moved from one to another.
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

/// A board: columns of cards that move within a column and from one to another,
/// like the steps of a job. Every column is a list box with its name over it. Picked
/// up, a card is a dotted outline with its words, as an icon under the pointer of
/// an old desktop.
///
/// The app holds the lists: [onMove] says where a card was put, and the board
/// shows what [columns] then say; a move the app does not make goes back.
/// [canMove] refuses a place before the card gets there.
///
/// A mouse drags a card at once, a finger after a short rest. With the keyboard
/// the arrow keys go from card to card, Space picks one up and puts it down,
/// Escape puts it back. On a phone a column takes most of the width.
///
/// It needs a height: put it in an [Expanded] or a [SizedBox].
///
/// ```dart
/// SizedBox(height: 400, child: RetroDesktopBoard<String>(columns: const [RawBoardColumn(id: 'todo', label: 'To do', items: ['Order paper']), RawBoardColumn(id: 'done', label: 'Done', items: [])], labelOf: (item) => item, itemBuilder: (context, item) => Text(item), onMove: (move) {}))
/// ```
class RetroDesktopBoard<T extends Object> extends StatelessWidget {
  /// A board of [columns].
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

  /// The columns, from the start of the reading direction.
  final List<RawBoardColumn<T>> columns;

  /// A card's name, for a screen reader's messages.
  final String Function(T item) labelOf;

  /// Builds what is on a card.
  final Widget Function(BuildContext context, T item) itemBuilder;

  /// Called with the move a person made; null: the cards stay where they are.
  final ValueChanged<RawBoardMove<T>>? onMove;

  /// Whether a card may go to a place; null: anywhere. No place opens where it
  /// is false.
  final bool Function(RawBoardMove<T> move)? canMove;

  /// A card's key, unique on the board; null: the card itself.
  final Object Function(T item)? keyOf;

  /// Called when a card is pressed, or Enter pressed on it; null: a press does
  /// nothing.
  final ValueChanged<T>? onActivate;

  /// A column's width where the columns don't all fit; where they do they share
  /// the board's width.
  final double columnWidth;

  /// The space round the columns, which scrolls with them.
  final EdgeInsets padding;

  /// Scrolls the board sideways. Yours to dispose.
  final ScrollController? controller;

  /// What a screen reader calls the board.
  final String? semanticLabel;

  /// The cards' style, over [RetroDesktopThemeData.boardTheme] and
  /// [RetroDesktopThemeData.cardTheme].
  ///
  /// Reads only `fill`, `foreground`, `iconColor`, `edge`, `overlay`, `side`,
  /// `shape`, `borderRadius`, `corners`, `padding`, `minimumSize`,
  /// `maximumSize`, `fixedSize`, `alignment`, `textStyle`, `iconSize`,
  /// `mouseCursor`, `depth`, `shadows`, `motion`, `backgroundBuilder` and
  /// `foregroundBuilder`.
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
