/// A board: columns of the app's own cards, moved from one to another.
library;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import 'layer.dart';
import 'parts/styled.dart';
import 'theme.dart';

export 'package:ui_core/ui_core.dart'
    show RawBoardColumn, RawBoardMove, RawBoardPlace;

/// A board: columns of cards that move within a column and from one to another,
/// like the steps of a job. A column stands under a rule with its name and
/// its count; a card floats while it is held, and a ruled place opens where it
/// would lie.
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
/// SizedBox(height: 400, child: CarbonBoard<String>(columns: const [RawBoardColumn(id: 'todo', label: 'To do', items: ['Order paper']), RawBoardColumn(id: 'done', label: 'Done', items: [])], labelOf: (item) => item, itemBuilder: (context, item) => Text(item), onMove: (move) {}))
/// ```
///
/// {@category Lists and data}
class CarbonBoard<T extends Object> extends StatelessWidget {
  /// A board of [columns].
  const CarbonBoard({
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

  /// A card's style, over [CarbonThemeData.boardStyle], at each of its states (`dragged`
  /// while it is held).
  /// Reads only `fill`, `foreground`, `edge`, `side`, `shape`, `borderRadius`,
  /// `corners`, `padding`, `textStyle` and `shadows`.
  final CarbonStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = CarbonTheme.of(context);
    final c = theme.colors;
    final level = CarbonLayer.levelOf(context);
    final slot = _plane(
      theme,
      _layers(theme, const {}),
      CarbonDecoration(
        fill: c.highlight,
        radii: theme.radiiFor(const RawCorners.all(RawCorner.medium), _box),
      ),
    );
    return RawBoard<T>(
      columns: columns,
      labelOf: labelOf,
      onMove: onMove,
      canMove: canMove,
      keyOf: keyOf,
      onActivate: onActivate,
      columnWidth: columnWidth,
      columnSpacing: CarbonSpacing.spacing05,
      itemSpacing: CarbonSpacing.spacing03,
      padding: padding,
      controller: controller,
      semanticLabel: semanticLabel,
      motion: const RawMotion.timed(
        duration: CarbonMotion.moderate01,
        curve: CarbonMotion.standardCurve,
      ),
      itemsPadding: const EdgeInsets.fromLTRB(
        CarbonSpacing.spacing03,
        0,
        CarbonSpacing.spacing03,
        CarbonSpacing.spacing03,
      ),
      // Where a card would lie, in its shape: Carbon's highlight, ruled at its
      // start as every place that is the current one.
      slotBuilder: (context) => CarbonFrame(
        decoration: CarbonDecoration(
          fill: c.highlight,
          rules: [
            CarbonLine(side: CarbonSide.start, color: c.interactive, width: 3),
          ],
          radii: slot.radii,
          shape: slot.shape,
        ),
        child: const SizedBox.expand(),
      ),
      // A column is one layer up from the page, under a rule: heavier and in
      // the accent while a card would go to it.
      columnBuilder: (context, column, cards) => CarbonLayer(
        level: level + 1,
        child: CarbonFrame(
          decoration: CarbonDecoration(
            fill: c.layerAt(level + 1),
            rules: [
              CarbonLine(
                side: CarbonSide.top,
                color: column.isTarget ? c.interactive : c.borderStrong01,
                width: column.isTarget ? 3 : 1,
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _Heading(details: column),
              Expanded(child: cards),
            ],
          ),
        ),
      ),
      itemBuilder: (context, item, details) => CarbonLayer(
        level: level + 1,
        child: Builder(
          builder: (context) =>
              _card(context, details, itemBuilder(context, item)),
        ),
      ),
    );
  }

  static const Size _box = Size(240, 80);

  RawStyleOf _layers(CarbonThemeData theme, Set<WidgetState> states) =>
      RawStyleOf([style, theme.boardStyle, theme.cardStyle], states);

  // [plane] in a card's style, with a card's corners.
  CarbonDecoration _plane(
    CarbonThemeData theme,
    RawStyleOf layered,
    CarbonDecoration plane,
  ) => carbonStyledDecoration(
    theme,
    layered,
    plane,
    corners: const RawCorners.all(RawCorner.medium),
    size: _box,
  );

  // A card, a clickable tile a layer up from its column; held, it floats.
  Widget _card(
    BuildContext context,
    RawBoardItemDetails details,
    Widget child,
  ) {
    final theme = CarbonTheme.of(context);
    final c = theme.colors;
    final states = details.states;
    final layered = _layers(theme, states);
    final wash =
        layered.overlayColor?.resolve(states) ??
        (!details.isDragged &&
                (states.contains(WidgetState.pressed) ||
                    states.contains(WidgetState.hovered))
            ? c.layerHoverAt(CarbonLayer.levelOf(context) + 1)
            : null);
    return CarbonFocusBorder(
      shown: states.contains(WidgetState.focused),
      child: CarbonFrame(
        spring: carbonSpring(layered),
        decoration: _plane(
          theme,
          layered,
          carbonSurface(
            context,
            overlayColor: wash,
            radii: theme.radiiFor(const RawCorners.all(RawCorner.medium), _box),
          ).copyWith(shadows: details.isDragged ? c.dropShadow : null),
        ),
        child: Padding(
          padding: carbonPadding(
            layered,
            context,
            const EdgeInsets.all(CarbonSpacing.spacing04),
          ),
          child: SizedBox(
            width: double.infinity,
            child: CarbonLayer.above(
              context,
              child: carbonContent(
                layered,
                text: theme.textTheme.bodyCompact01.copyWith(
                  color: c.textPrimary,
                ),
                child: child,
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
      ..add(DoubleProperty('columnWidth', columnWidth, defaultValue: 256.0))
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
        DiagnosticsProperty<CarbonStyle>('style', style, defaultValue: null),
      );
  }
}

// A column's name and how many cards are in it, and the app's own at its end.
class _Heading extends StatelessWidget {
  const _Heading({required this.details});

  final RawBoardColumnDetails<Object> details;

  @override
  Widget build(BuildContext context) {
    final theme = CarbonTheme.of(context);
    final c = theme.colors;
    final column = details.column;
    return ConstrainedBox(
      constraints: const BoxConstraints(minHeight: 48),
      child: Padding(
        padding: const EdgeInsetsDirectional.only(
          start: CarbonSpacing.spacing05,
          end: CarbonSpacing.spacing02,
          top: CarbonSpacing.spacing02,
          bottom: CarbonSpacing.spacing02,
        ),
        child: Row(
          children: [
            Expanded(
              child: Row(
                spacing: CarbonSpacing.spacing03,
                children: [
                  Flexible(
                    child: Semantics(
                      header: true,
                      child: DefaultTextStyle.merge(
                        style: theme.textTheme.headingCompact01.copyWith(
                          color: c.textPrimary,
                        ),
                        child: column.labelWidget ?? Text(column.label),
                      ),
                    ),
                  ),
                  if (column.labelWidget == null)
                    Text(
                      RawWidgetsLocalizations.of(context)
                          .formatDecimal(details.count),
                      style: theme.textTheme.bodyCompact01.tabular.copyWith(
                        color: c.textSecondary,
                      ),
                    ),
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
