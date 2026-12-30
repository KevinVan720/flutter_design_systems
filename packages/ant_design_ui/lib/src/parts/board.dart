import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../surface/face.dart';
import '../surface/surface.dart';
import '../theme/shape.dart';
import '../theme/style.dart';
import '../theme/theme.dart';
import 'common.dart';

export 'package:ui_core/ui_core.dart'
    show RawBoardColumn, RawBoardMove, RawBoardPlace;

// Between a column's edge and its cards.
const double _inset = 8;

// The room over a column's first card for the ring round it: the cards' list ends
// there. The heading over it gives it up.
const double _ringRoom = 4;

/// Cards in columns that can be dragged within a column and to another.
///
/// The board doesn't change your lists: move the card in [columns] when
/// [onMove] is called, or it goes back. A finger holds a card for a moment to
/// drag it.
///
/// It needs a height, such as from an [Expanded] or a [SizedBox].
///
/// ```dart
/// SizedBox(
///   height: 400,
///   child: AntBoard<String>(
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
/// {@category Data}
class AntBoard<T extends Object> extends StatelessWidget {
  /// A board with [columns].
  const AntBoard({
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

  /// The columns, in order.
  final List<RawBoardColumn<T>> columns;

  /// The name of a card, for a screen reader.
  final String Function(T item) labelOf;

  /// Builds the content of a card.
  final Widget Function(BuildContext context, T item) itemBuilder;

  /// Called when a card was moved; null means cards can't be moved.
  final ValueChanged<RawBoardMove<T>>? onMove;

  /// Whether a card can go to a place; anywhere when null.
  final bool Function(RawBoardMove<T> move)? canMove;

  /// The key of a card, different for each; the item itself when null.
  final Object Function(T item)? keyOf;

  /// Called when a card is pressed; null does nothing.
  final ValueChanged<T>? onActivate;

  /// The width of a column when they don't all fit; else they share the width.
  final double columnWidth;

  /// The space around the columns, which scrolls with them.
  final EdgeInsets padding;

  /// The controller for scrolling sideways; null creates one.
  final ScrollController? controller;

  /// The name for a screen reader.
  final String? semanticLabel;

  /// The style of a card, over [AntThemeData.boardStyle]; its state is
  /// `dragged` while it is moved.
  ///
  /// Doesn't use `iconColor`, `iconSize` and `minimumSize`.
  final AntStyle? style;

  @override
  Widget build(BuildContext context) {
    final layers = [style, AntTheme.of(context).boardStyle];
    final part = AntPart(context, layers, const {});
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
      motion: const RawMotion.timed(duration: antMid, curve: antEaseInOut),
      itemsPadding: const EdgeInsets.fromLTRB(
        _inset,
        _ringRoom,
        _inset,
        _inset,
      ),
      slotBuilder: (context) => AntSurface(
        face: AntFace(
          fill: c.primary.bg,
          line: c.primary.borderHover,
          dashed: true,
          radius: part.corners.base,
        ),
        child: const SizedBox.expand(),
      ),
      columnBuilder: (context, column, cards) => AntSurface(
        face: AntFace(fill: c.fillTertiary, radius: part.corners.lg),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _Heading(details: column),
            Expanded(
              // A card that scrolls out goes round the column's corners.
              child: RawClipRRect(
                borderRadius: BorderRadius.vertical(
                  bottom: Radius.circular(part.corners.lg),
                ),
                child: cards,
              ),
            ),
          ],
        ),
      ),
      itemBuilder: (context, item, details) =>
          _card(context, AntPart(context, layers, details.states), item),
    );
  }

  Widget _card(BuildContext context, AntPart part, T item) {
    final c = part.colors;
    final held = part.states.contains(WidgetState.dragged);
    final active = part.isHovered && onActivate != null && !held;
    return part.surface(
      AntFace(
        fill: held ? c.elevated : c.container,
        line: c.borderSecondary,
        radius: part.corners.base,
        shadows: held
            ? AntElevation.floating.shadows(isDark: c.isDark)
            : active
            ? AntElevation.card.shadows(isDark: c.isDark)
            : AntElevation.low.shadows(isDark: c.isDark),
      ),
      child: Padding(
        padding: part.padding(EdgeInsets.all(part.metrics.sm)),
        child: SizedBox(
          width: double.infinity,
          child: DefaultTextStyle.merge(
            style: part.text(part.type.base, part.ink(c.text)),
            child: itemBuilder(context, item),
          ),
        ),
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(IntProperty('columns', columns.length))
      ..add(DiagnosticsProperty<AntStyle>('style', style, defaultValue: null));
  }
}

// A column's name and how many cards are in it, with the app's own at its end.
class _Heading extends StatelessWidget {
  const _Heading({required this.details});

  final RawBoardColumnDetails<Object> details;

  @override
  Widget build(BuildContext context) {
    final theme = AntTheme.of(context);
    final c = theme.colors;
    final column = details.column;
    return ConstrainedBox(
      constraints: const BoxConstraints(minHeight: 44 - _ringRoom),
      child: Padding(
        // The name stands over the cards' own words.
        padding: const EdgeInsetsDirectional.fromSTEB(
          _inset + 12,
          6,
          _inset,
          6 - _ringRoom,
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
                        style: theme.textTheme.base.copyWith(
                          fontWeight: FontWeight.w600,
                          color: c.text,
                        ),
                        child: RawWholeLetters(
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
                      style: theme.textTheme.base.copyWith(
                        color: c.textTertiary,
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
