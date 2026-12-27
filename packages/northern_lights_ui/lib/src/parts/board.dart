import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../light/face.dart';
import '../light/surface.dart';
import '../light/touch.dart';
import '../theme/style.dart';
import '../theme/theme.dart';
import 'common.dart';
import 'whole_words.dart';

export 'package:ui_core/ui_core.dart'
    show RawBoardColumn, RawBoardMove, RawBoardPlace;

// Between a column's edge and its cards, and a card's corner: round as the
// column's from there.
const double _inset = 6, _corner = 13;

/// A board: columns of cards that move within a column and from one to another,
/// like the steps of a job. Each column is a tray with grey cards in it. The one
/// in the hand is lit from below, and where it will lie a line waits in its
/// shape.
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
///   child: AuroraBoard<String>(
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
class AuroraBoard<T extends Object> extends StatelessWidget {
  /// A board of [columns].
  const AuroraBoard({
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

  /// A card's look over [AuroraThemeData.boardStyle]: the light, the face, the
  /// words, the corner and the padding.
  final AuroraStyle? style;

  @override
  Widget build(BuildContext context) {
    final layers = [style, AuroraTheme.of(context).boardStyle];
    final part = AuroraPart(context, layers, const {});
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
      motion: const RawMotion.timed(
        duration: Duration(milliseconds: 220),
        curve: Cubic(0.2, 0.7, 0.2, 1),
      ),
      itemsPadding: const EdgeInsets.fromLTRB(_inset, 0, _inset, _inset),
      slotBuilder: (context) => DecoratedBox(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(_corner),
          border: Border.all(color: c.ink.withValues(alpha: 0.2)),
        ),
      ),
      columnBuilder: (context, column, cards) => AuroraSurface(
        effects: part.effects,
        face: AuroraFace(
          fill: c.tray,
          hairline: 0.06,
          radius: _corner + _inset,
          reach: 0,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _Heading(details: column),
            Expanded(
              // A card that scrolls out goes round the column's corners, inside
              // its hairline.
              child: Padding(
                padding: const EdgeInsets.only(bottom: 1),
                child: ClipRRect(
                  borderRadius: const BorderRadius.vertical(
                    bottom: Radius.circular(_corner + _inset - 1),
                  ),
                  child: cards,
                ),
              ),
            ),
          ],
        ),
      ),
      itemBuilder: (context, item, details) =>
          _card(context, AuroraPart(context, layers, details.states), item),
    );
  }

  Widget _card(BuildContext context, AuroraPart part, T item) {
    final c = part.colors;
    final held = part.states.contains(WidgetState.dragged);
    final card = AuroraFace(
      fill: held ? (part.isPlain ? c.chosen : c.float) : c.raised,
      hairline: held ? 0.12 : 0.055,
      radius: _corner,
      reach: held ? 0 : 0.8,
      lift: held ? 10 : 0,
      flare: held && !part.isPlain
          ? const AuroraFlare(width: 0.62, height: 22)
          : null,
    );
    return AuroraTouch(
      child: part.surface(
        card,
        child: Padding(
          padding: part.padding(
            const EdgeInsets.symmetric(horizontal: 12, vertical: 11),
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
        DiagnosticsProperty<AuroraStyle>('style', style, defaultValue: null),
      );
  }
}

// A column's name and how many cards are in it, with the app's own at its end.
class _Heading extends StatelessWidget {
  const _Heading({required this.details});

  final RawBoardColumnDetails<Object> details;

  @override
  Widget build(BuildContext context) {
    final theme = AuroraTheme.of(context);
    final c = theme.colors;
    final column = details.column;
    return ConstrainedBox(
      constraints: const BoxConstraints(minHeight: 46),
      child: Padding(
        // The name stands over the cards' own words.
        padding: const EdgeInsetsDirectional.fromSTEB(
          _inset + 12,
          6,
          _inset,
          6,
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
                        child: AuroraWholeWords(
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
