import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../surface/face.dart';
import '../surface/surface.dart';
import '../theme/style.dart';
import '../theme/theme.dart';
import 'common.dart';
import 'ground.dart';
import 'whole_words.dart';

export 'package:ui_core/ui_core.dart'
    show RawBoardColumn, RawBoardMove, RawBoardPlace;

// Between a column's edge and its cards, and between the cards.
const double _inset = 8;

// Over the first card, in the list that scrolls: the ring round it shows whole.
const double _over = 4;

/// A board: columns of cards that move within a column and from one to another,
/// like the steps of a job. Each column is a grey group with white cards in it.
/// The one in the hand casts a shadow on the others, and a grey place opens where it
/// will lie.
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
/// SizedBox(
///   height: 400,
///   child: WeBoard<String>(
///     columns: const [
///       RawBoardColumn(id: 'todo', label: 'To do', items: ['Order paper']),
///       RawBoardColumn(id: 'done', label: 'Done', items: []),
///     ],
///     labelOf: (item) => item,
///     itemBuilder: (context, item) => Text(item),
///     onMove: (move) {},
///   ),
/// )
/// ```
///
/// {@category Containers}
class WeBoard<T extends Object> extends StatelessWidget {
  /// A board of [columns].
  const WeBoard({
    super.key,
    required this.columns,
    required this.labelOf,
    required this.itemBuilder,
    this.onMove,
    this.canMove,
    this.keyOf,
    this.onActivate,
    this.columnWidth = 256,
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

  /// A card's look over [WeThemeData.boardStyle]: the ground, the words, the
  /// corner and the padding.
  final WeStyle? style;

  @override
  Widget build(BuildContext context) {
    final layers = [style, WeTheme.of(context).boardStyle];
    final part = WePart(context, layers, const {});
    final c = part.colors;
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
      itemSpacing: _inset,
      itemsPadding: const EdgeInsets.fromLTRB(_inset, _over, _inset, _inset),
      slotBuilder: (context) => WeSurface(
        face: WeFace(
          fill: c.fill,
          radius: part.corners.tag,
          corners: part.look.borderRadius?.resolve(part.direction),
        ),
        child: const SizedBox.expand(),
      ),
      columnBuilder: (context, column, cards) => WeSurface(
        face: WeFace(fill: c.fill, radius: part.corners.card),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _Heading(details: column),
            Expanded(
              // A card that scrolls out goes round the column's corners.
              child: ClipRRect(
                borderRadius: BorderRadius.vertical(
                  bottom: Radius.circular(part.corners.card),
                ),
                child: cards,
              ),
            ),
          ],
        ),
      ),
      itemBuilder: (context, item, details) =>
          _card(context, WePart(context, layers, details.states), item),
    );
  }

  Widget _card(BuildContext context, WePart part, T item) {
    final c = part.colors;
    final held = part.states.contains(WidgetState.dragged);
    return part.surface(
      WeFace(
        fill: held ? c.raised : c.card,
        veil: held ? null : part.veil,
        radius: part.corners.tag,
        lift: held ? 1 : 0,
      ),
      child: Padding(
        padding: part.padding(const EdgeInsets.all(12)),
        child: SizedBox(
          width: double.infinity,
          child: DefaultTextStyle.merge(
            style: part.text(part.type.body, part.ink(c.ink)),
            child: WeGround.card(child: itemBuilder(context, item)),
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
      ..add(DoubleProperty('columnWidth', columnWidth, defaultValue: 256.0))
      ..add(StringProperty('semanticLabel', semanticLabel, defaultValue: null))
      ..add(DiagnosticsProperty<WeStyle>('style', style, defaultValue: null));
  }
}

// A column's name and how many cards are in it, with the app's own at its end.
class _Heading extends StatelessWidget {
  const _Heading({required this.details});

  final RawBoardColumnDetails<Object> details;

  @override
  Widget build(BuildContext context) {
    final theme = WeTheme.of(context);
    final c = theme.colors;
    final column = details.column;
    return ConstrainedBox(
      constraints: const BoxConstraints(minHeight: 44 - _over),
      child: Padding(
        // The name stands over the cards' own words.
        padding: const EdgeInsetsDirectional.fromSTEB(
          _inset + 12,
          4,
          _inset,
          4 - _over,
        ),
        child: Row(
          children: [
            Expanded(
              child: Row(
                children: [
                  Flexible(
                    child: Semantics(
                      header: true,
                      child: DefaultTextStyle.merge(
                        style: theme.textTheme.heading,
                        child: WeWholeWords(
                          child: column.labelWidget ?? Text(column.label),
                        ),
                      ),
                    ),
                  ),
                  if (column.labelWidget == null) ...[
                    const SizedBox(width: 8),
                    Text(
                      RawWidgetsLocalizations.of(context)
                          .formatDecimal(details.count),
                      style: theme.textTheme.secondary.copyWith(
                        color: c.inkMuted,
                        fontFeatures: const [FontFeature.tabularFigures()],
                      ),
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
