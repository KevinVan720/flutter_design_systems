/// A board: columns of a text screen with the app's own cards in them.
library;

import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../grid.dart';
import '../primitives/box.dart';
import '../primitives/control.dart';
import '../primitives/words.dart';
import '../style.dart';
import '../theme.dart';
import 'pane.dart';

export 'package:ui_core/ui_core.dart'
    show RawBoardColumn, RawBoardMove, RawBoardPlace;

// The cells between two columns.
const int _between = 2;

/// A board: columns of cards that move within a column and from one to another,
/// like the steps of a job. Each column's name stands on a rule over its cards;
/// a card is a frame, and one that is picked up goes from cell to cell.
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
/// TermBoard<String>(
///   columns: const [
///     RawBoardColumn(id: 'todo', label: 'to do', items: ['order paper']),
///     RawBoardColumn(id: 'done', label: 'done', items: []),
///   ],
///   labelOf: (item) => item,
///   itemBuilder: (context, item) => Text(item),
///   onMove: move,
/// )
/// ```
class TermBoard<T extends Object> extends StatelessWidget {
  /// A board of [columns].
  const TermBoard({
    super.key,
    required this.columns,
    required this.labelOf,
    required this.itemBuilder,
    this.onMove,
    this.canMove,
    this.keyOf,
    this.onActivate,
    this.columnCols = 30,
    this.padding = EdgeInsets.zero,
    this.controller,
    this.semanticLabel,
    this.style,
  }) : assert(columnCols > 0);

  /// The columns, from the start of the reading direction.
  final List<RawBoardColumn<T>> columns;

  /// A card's name, for a screen reader's messages.
  final String Function(T item) labelOf;

  /// Builds what is in a card.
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

  /// A column's width in cells where the columns don't all fit; where they do
  /// they share the board's width.
  final int columnCols;

  /// The space round the columns, which scrolls with them.
  final EdgeInsets padding;

  /// Scrolls the board sideways. Yours to dispose.
  final ScrollController? controller;

  /// What a screen reader calls the board.
  final String? semanticLabel;

  /// A card's style, over the theme's [TermComponentThemes.board], at each of
  /// its states (`dragged` while it is held): its frame's, as
  /// [TermPane.style] reads it.
  ///
  /// Reads only `fill`, `foreground`, `edge`, `side`, `shape`,
  /// `borderRadius`, `corners`, `padding`, `minimumSize`, `maximumSize`,
  /// `fixedSize`, `alignment`, `textStyle` and `shadows`.
  final TermStyle? style;

  @override
  Widget build(BuildContext context) {
    final grid = context.termGrid;
    return LayoutBuilder(
      builder: (context, box) {
        if (!box.hasBoundedWidth) return _board(context, grid, columnCols);
        // Whole cells for every column, so each frame stands on the grid.
        final cells = grid.colsIn(box.maxWidth - padding.horizontal);
        final gaps = _between * (columns.length - 1);
        final share = columns.isEmpty ? 0 : (cells - gaps) ~/ columns.length;
        if (columns.isEmpty || share < columnCols) {
          return _board(
            context,
            grid,
            math.min(columnCols, (cells * 0.85).floor()),
          );
        }
        final wide = math.min(share, columnCols * 3 ~/ 2);
        return Align(
          alignment: AlignmentDirectional.topStart,
          child: SizedBox(
            width: grid.cols(wide * columns.length + gaps) + padding.horizontal,
            child: _board(context, grid, wide),
          ),
        );
      },
    );
  }

  Widget _board(BuildContext context, TermGrid grid, int cells) {
    final theme = TermTheme.of(context);
    return RawBoard<T>(
      columns: columns,
      labelOf: labelOf,
      onMove: onMove,
      canMove: canMove,
      keyOf: keyOf,
      onActivate: onActivate,
      columnWidth: grid.cols(cells),
      columnSpacing: grid.cols(_between),
      itemSpacing: 0,
      padding: padding,
      controller: controller,
      semanticLabel: semanticLabel,
      moveStep: grid.cell,
      motion: RawMotion.timed(
        duration: theme.motion.screen,
        curve: Curves.linear,
      ),
      slotBuilder: (context) => CustomPaint(
        painter: _EmptyCells(grid: grid, color: theme.accent),
      ),
      columnBuilder: (context, column, cards) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _Heading(details: column),
          Expanded(child: cards),
        ],
      ),
      itemBuilder: (context, item, details) =>
          _card(context, details, itemBuilder(context, item)),
    );
  }

  // A card: a frame of its own, doubled in the accent where the keyboard is and
  // while it is held; under the pointer its line takes the accent.
  Widget _card(
    BuildContext context,
    RawBoardItemDetails details,
    Widget child,
  ) {
    final theme = TermTheme.of(context);
    final states = details.states;
    final held = states.contains(WidgetState.dragged);
    final slot = theme.components.board;
    final own = RawStyleOf([style, slot], states);
    return TermPane(
      raised: held,
      focused: held || states.contains(WidgetState.focused),
      padding: own.padding(Directionality.of(context)) ?? EdgeInsets.zero,
      style: TermStyle(
        // At the card's own states, which a frame does not know.
        backgroundColor: WidgetStatePropertyAll(own.backgroundColor),
        sideColor: WidgetStatePropertyAll(
          own.sideColor ??
              (states.contains(WidgetState.hovered) ? theme.accent : null),
        ),
      ).merge(style).merge(slot),
      child: SizedBox(
        width: double.infinity,
        child: DefaultTextStyle.merge(
          style: theme.textStyle
              .merge(own.textStyle)
              .copyWith(color: own.foregroundColor),
          child: child,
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
      ..add(ObjectFlagProperty.has('labelOf', labelOf))
      ..add(ObjectFlagProperty.has('itemBuilder', itemBuilder))
      ..add(ObjectFlagProperty.has('keyOf', keyOf))
      ..add(ObjectFlagProperty.has('onMove', onMove))
      ..add(ObjectFlagProperty.has('canMove', canMove))
      ..add(ObjectFlagProperty.has('onActivate', onActivate))
      ..add(IntProperty('columnCols', columnCols, defaultValue: 30))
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
      ..add(DiagnosticsProperty<TermStyle>('style', style, defaultValue: null));
  }
}

// A column's name on its rule, and how many cards it has: `to do ───── 4`.
// While a card would drop here the rule is double, in the accent.
class _Heading extends StatelessWidget {
  const _Heading({required this.details});

  final RawBoardColumnDetails<Object> details;

  @override
  Widget build(BuildContext context) {
    final theme = TermTheme.of(context);
    final grid = context.termGrid;
    final column = details.column;
    final target = details.isTarget;
    final ink = target ? theme.accent : theme.foreground;
    final name = Semantics(
      header: true,
      child: termLabel(
        context,
        column.labelWidget ?? Text(column.label),
        style: theme.boldStyle.copyWith(color: ink),
      ),
    );
    Widget rule({int? nameCols}) => ConstrainedBox(
      constraints: BoxConstraints(minHeight: grid.lineHeight),
      child: Row(
        children: [
          if (nameCols != null) ...[
            ConstrainedBox(
              constraints: BoxConstraints(maxWidth: grid.cols(nameCols)),
              child: name,
            ),
            SizedBox(width: grid.cellWidth),
          ],
          Expanded(
            child: CustomPaint(
              painter: TermRulePainter(
                box: theme.box,
                grid: grid,
                glyphStyle: theme.textStyle,
                color: target ? theme.accent : theme.rule,
                stroke: termStrokeWidth(theme, grid),
                doubled: target ? 1 : 0,
              ),
              child: SizedBox(height: grid.lineHeight),
            ),
          ),
          if (column.labelWidget == null) ...[
            SizedBox(width: grid.cellWidth),
            Text(
              RawWidgetsLocalizations.of(context).formatDecimal(details.count),
              style: theme.dimStyle.copyWith(color: target ? ink : null),
            ),
          ],
          if (column.trailing case final trailing?) ...[
            SizedBox(width: grid.cellWidth),
            trailing,
          ],
        ],
      ),
    );
    return LayoutBuilder(
      builder: (context, box) {
        final cols = grid.colsIn(box.maxWidth);
        if (cols >= 18) {
          return rule(nameCols: cols - (column.trailing == null ? 4 : 8));
        }
        // Large text on a phone: the name takes a line of its own.
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [name, rule()],
        );
      },
    );
  }
}

// The place a held card would take: its cells, empty, a dot in each.
class _EmptyCells extends CustomPainter {
  const _EmptyCells({required this.grid, required this.color});

  final TermGrid grid;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final dot = Paint()..color = color;
    final radius = grid.fontSize * 0.1;
    for (var y = grid.lineHeight / 2; y < size.height; y += grid.lineHeight) {
      for (var x = grid.cellWidth / 2; x < size.width; x += grid.cellWidth) {
        canvas.drawCircle(Offset(x, y), radius, dot);
      }
    }
  }

  @override
  bool shouldRepaint(_EmptyCells old) => old.grid != grid || old.color != color;
}
