import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../face/face.dart';
import '../face/ground.dart';
import '../face/surface.dart';
import '../face/touch.dart';
import '../theme/colors.dart';
import '../theme/motion.dart';
import '../theme/style.dart';
import '../theme/theme.dart';
import 'common.dart';
import 'whole_words.dart';

export 'package:ui_core/ui_core.dart'
    show RawBoardColumn, RawBoardMove, RawBoardPlace;

// Between a column's edge and its cards, and a card's corner: round as the
// column's from there.
const double _inset = 7, _corner = 16;

// Over the first card, in the list that scrolls: the ring round it shows whole.
const double _over = 6;

/// A board: columns of cards that move within a column and from one to another,
/// like the steps of a job. Each column is a grey group with white cards in it.
/// The one in the hand floats, as glass, and a grey place opens where it will
/// lie.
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
///   child: HyperBoard<String>(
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
class HyperBoard<T extends Object> extends StatelessWidget {
  /// A board of [columns].
  const HyperBoard({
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

  /// A card's look over [HyperThemeData.boardStyle]: the feel, the face, the
  /// words, the corner and the padding.
  final HyperStyle? style;

  @override
  Widget build(BuildContext context) {
    final layers = [style, HyperTheme.of(context).boardStyle];
    final part = HyperPart(context, layers, const {});
    final c = part.colors;
    final column = _columnOf(c);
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
      motion: HyperMotion.fold,
      itemsPadding: const EdgeInsets.fromLTRB(_inset, _over, _inset, _inset),
      slotBuilder: (context) => HyperSurface(
        feel: part.feel,
        face: HyperFace(
          fill: c.wash.withValues(alpha: c.isDark ? 0.09 : 0.055),
          radius: _corner * part.feel.corners!,
          smooth: HyperFace.soft,
        ),
        child: const SizedBox.expand(),
      ),
      columnBuilder: (context, details, cards) => HyperSurface(
        feel: part.feel,
        face: HyperFace(
          fill: column,
          radius: (_corner + _inset) * part.feel.corners!,
          smooth: HyperFace.soft,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _Heading(details: details),
            Expanded(
              // A card that scrolls out goes round the column's corners.
              child: ClipRRect(
                borderRadius: BorderRadius.vertical(
                  bottom: Radius.circular(
                    (_corner + _inset) * part.feel.corners!,
                  ),
                ),
                child: cards,
              ),
            ),
          ],
        ),
      ),
      itemBuilder: (context, item, details) =>
          _card(context, HyperPart(context, layers, details.states), item),
    );
  }

  // A column's grey, over the page.
  static Color _columnOf(HyperColors c) =>
      c.wash.withValues(alpha: c.isDark ? 0.075 : 0.045);

  Widget _card(BuildContext context, HyperPart part, T item) {
    final c = part.colors;
    final held = part.states.contains(WidgetState.dragged);
    // In a light theme whose cards are darker than its page they would sink into
    // the column: there a card is as light as the page.
    final sinks =
        !c.isDark &&
        !c.isScene &&
        c.card.computeLuminance() <=
            Color.alphaBlend(_columnOf(c), c.page).computeLuminance();
    final rest = c.isDark && part.ground != HyperGroundKind.page
        ? c.cardOnSheet
        : sinks
        ? c.page
        : c.card;
    return HyperTouch(
      child: part.surface(
        HyperFace(
          // In the dark look a card that floats is lighter than those below.
          fill: held && c.isDark ? Color.lerp(rest, c.wash, 0.09)! : rest,
          material: held ? HyperMaterial.glass : HyperMaterial.card,
          radius: _corner,
          smooth: HyperFace.soft,
          lift: held ? HyperLift.low : HyperLift.none,
        ),
        washes: !held,
        child: Padding(
          padding: part.padding(
            const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          ),
          child: SizedBox(
            width: double.infinity,
            child: DefaultTextStyle.merge(
              style: part.text(part.theme.textTheme.body, part.ink(c.ink)),
              child: itemBuilder(context, item),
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
      ..add(
        IterableProperty<String>('columns', [for (final c in columns) c.label]),
      )
      ..add(ObjectFlagProperty.has('onMove', onMove))
      ..add(ObjectFlagProperty.has('onActivate', onActivate))
      ..add(DoubleProperty('columnWidth', columnWidth, defaultValue: 256.0))
      ..add(StringProperty('semanticLabel', semanticLabel, defaultValue: null))
      ..add(
        DiagnosticsProperty<HyperStyle>('style', style, defaultValue: null),
      );
  }
}

// A column's name and how many cards are in it, with the app's own at its end.
class _Heading extends StatelessWidget {
  const _Heading({required this.details});

  final RawBoardColumnDetails<Object> details;

  @override
  Widget build(BuildContext context) {
    final theme = HyperTheme.of(context);
    final c = theme.colors;
    final column = details.column;
    return ConstrainedBox(
      constraints: const BoxConstraints(minHeight: 48 - _over),
      child: Padding(
        // The name stands over the cards' own words.
        padding: const EdgeInsetsDirectional.fromSTEB(
          _inset + 14,
          6,
          _inset,
          6 - _over,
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
                        style: theme.textTheme.bodyStrong.copyWith(
                          color: c.ink,
                        ),
                        child: HyperWholeWords(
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
