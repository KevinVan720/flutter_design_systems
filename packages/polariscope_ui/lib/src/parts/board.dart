import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../material/dressed.dart';
import '../material/moulding.dart';
import '../material/surface.dart';
import '../theme/bands.dart';
import '../theme/effects.dart';
import '../theme/style.dart';
import '../theme/theme.dart';
import 'common.dart';

export 'package:ui_core/ui_core.dart'
    show RawBoardColumn, RawBoardMove, RawBoardPlace;

// Between a column's edge and its cards.
const double _inset = 8;

/// A board: columns of cards that move within a column and from one to another,
/// like the steps of a job. Each column is a plate of plastic with cards cut in
/// it; the card held is a plate of its own, loaded where the finger holds it,
/// and an empty mould waits where it will lie.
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
/// SizedBox(height: 400, child: PolariscopeBoard<String>(columns: const [RawBoardColumn(id: 'todo', label: 'To do', items: ['Order paper']), RawBoardColumn(id: 'done', label: 'Done', items: [])], labelOf: (item) => item, itemBuilder: (context, item) => Text(item), onMove: (move) {}))
/// ```
///
/// {@category Data}
class PolariscopeBoard<T extends Object> extends StatelessWidget {
  /// A board of [columns].
  const PolariscopeBoard({
    super.key,
    required this.columns,
    required this.labelOf,
    required this.itemBuilder,
    this.onMove,
    this.canMove,
    this.keyOf,
    this.onActivate,
    this.columnWidth = 248,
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

  /// A card's style over [PolariscopeThemeData.boardStyle]: `backgroundColor`
  /// (its plate), `foregroundColor` and `textStyle` (its words),
  /// `borderRadius`, `padding`, and its own light ([PolariscopeBands.asStyle],
  /// [PolariscopeEffects.asStyle]).
  final PolariscopeStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = PolariscopeTheme.of(context);
    final c = theme.colors;
    final corner = concentric(theme.shapes.plate, _inset);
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
      motion: RawMotion.timed(
        duration: theme.motion.release,
        curve: Curves.easeOutCubic,
      ),
      itemsPadding: const EdgeInsets.fromLTRB(_inset, 0, _inset, _inset),
      // No plastic lies in it, so no bands run there.
      slotBuilder: (context) => DecoratedBox(
        decoration: BoxDecoration(
          color: c.stage,
          borderRadius: BorderRadius.circular(corner),
          border: Border.all(
            color: outlineAgainst(c.stage, light: opticsOf(context).lightField),
            width: kOutlineWidth,
          ),
        ),
      ),
      columnBuilder: (context, column, cards) => Moulding(
        kind: PolariscopeBoard,
        mould: Mould(
          ground: c.plate,
          radius: theme.shapes.plate,
          plate: true,
          // The column a card would drop in: its edge stands out.
          outline: column.isTarget ? 1 : 0,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _Heading(details: column),
            Expanded(
              // A card that scrolls out goes round the plate's corners, inside its
              // edge.
              child: Padding(
                padding: const EdgeInsets.only(bottom: kOutlineWidth),
                child: ClipRRect(
                  borderRadius: BorderRadius.vertical(
                    bottom: Radius.circular(
                      math.max(0, theme.shapes.plate - kOutlineWidth),
                    ),
                  ),
                  child: cards,
                ),
              ),
            ),
          ],
        ),
      ),
      itemBuilder: (context, item, details) => dressed(
        context,
        [style, theme.boardStyle],
        (context) =>
            _card(context, details, corner, itemBuilder(context, item)),
        ground: DressedGround.plate,
      ),
    );
  }

  Widget _card(
    BuildContext context,
    RawBoardItemDetails details,
    double corner,
    Widget child,
  ) {
    final own = PolariscopeTheme.of(context);
    final look = RawStyleOf([style, own.boardStyle], const {});
    final direction = Directionality.of(context);
    return Moulding(
      kind: PolariscopeBoard,
      mould: Mould(
        ground: own.colors.raised,
        radius: radiusOf(look, corner, direction),
        nested: look.borderRadius == null,
        plate: true,
      ),
      pressed: pressedIn(details.states),
      followsPointer: details.isDragged,
      focused: focusedIn(details.states),
      child: Padding(
        padding: look.padding(direction) ?? const EdgeInsets.all(12),
        child: SizedBox(
          width: double.infinity,
          child: DefaultTextStyle.merge(
            style: own.textTheme.body.copyWith(color: own.colors.ink),
            child: AppContent(child: child),
          ),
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
      ..add(ObjectFlagProperty.has('onMove', onMove))
      ..add(ObjectFlagProperty.has('onActivate', onActivate))
      ..add(DoubleProperty('columnWidth', columnWidth, defaultValue: 248.0))
      ..add(StringProperty('semanticLabel', semanticLabel, defaultValue: null))
      ..add(
        DiagnosticsProperty<PolariscopeStyle>(
          'style',
          style,
          defaultValue: null,
        ),
      );
  }
}

// A column's name and how many cards are in it, with the app's own at its end.
class _Heading extends StatelessWidget {
  const _Heading({required this.details});

  final RawBoardColumnDetails<Object> details;

  @override
  Widget build(BuildContext context) {
    final theme = PolariscopeTheme.of(context);
    final c = theme.colors;
    final column = details.column;
    return ConstrainedBox(
      constraints: const BoxConstraints(minHeight: 48),
      child: Padding(
        padding: const EdgeInsetsDirectional.fromSTEB(20, 4, _inset, 4),
        child: Row(
          children: [
            Expanded(
              child: Row(
                children: [
                  Flexible(
                    child: Semantics(
                      header: true,
                      child: relieved(
                        column.labelWidget ?? Text(column.label),
                        theme.textTheme.heading,
                      ),
                    ),
                  ),
                  if (column.labelWidget == null) ...[
                    const Gap(8),
                    relieved(
                      Text(
                        RawWidgetsLocalizations.of(context)
                            .formatDecimal(details.count),
                      ),
                      theme.textTheme.small.copyWith(color: c.inkSoft),
                    ),
                  ],
                ],
              ),
            ),
            ?column.trailing,
          ],
        ),
      ),
    );
  }
}
