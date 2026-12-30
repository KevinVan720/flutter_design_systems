/// A board: columns of lacquer with the app's own cards in them, moved from one to
/// another.
library;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import 'corners.dart';
import 'plate.dart';
import 'states.dart';
import 'theme.dart';
import 'wide_focus.dart';

export 'package:ui_core/ui_core.dart'
    show RawBoardColumn, RawBoardMove, RawBoardPlace;

/// A board: columns of cards that move within a column and from one to another,
/// like the steps of a job. Each column is a quiet lacquer panel headed in tracked
/// capitals; a card is a small plate a step up from it, edged in brass while it is
/// held, and an inlaid outline waits where it will lie.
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
/// SizedBox(height: 400, child: LacquerBoard<String>(columns: const [RawBoardColumn(id: 'todo', label: 'To do', items: ['Order paper']), RawBoardColumn(id: 'done', label: 'Done', items: [])], labelOf: (item) => item, itemBuilder: (context, item) => Text(item), onMove: (move) {}))
/// ```
class LacquerBoard<T extends Object> extends StatelessWidget {
  /// A board of [columns].
  const LacquerBoard({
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
  /// the board's width. Four of its own width fit a page.
  final double columnWidth;

  /// The space round the columns, which scrolls with them.
  final EdgeInsets padding;

  /// Scrolls the board sideways. Yours to dispose.
  final ScrollController? controller;

  /// What a screen reader calls the board.
  final String? semanticLabel;

  /// Overrides a card, over [LacquerThemeData.boardStyle], at each of its states
  /// (`dragged` while it is held).
  ///
  /// Reads only `fill`, `foreground`, `edge`, `side`, `shape`, `borderRadius`,
  /// `corners`, `padding`, `textStyle`, `depth` and `shadows`.
  final LacquerStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = LacquerTheme.of(context);
    final c = theme.colors;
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
      motion: theme.motion.toggle,
      itemsPadding: const EdgeInsets.fromLTRB(
        LacquerSpacing.small,
        LacquerSpacing.small,
        LacquerSpacing.small,
        LacquerSpacing.medium,
      ),
      slotBuilder: (context) => CustomPaint(
        painter: LacquerPlatePainter(
          LacquerPlate(
            // The place a card goes to has the card's own outline.
            shape: _cardShape(theme, const {}),
            colors: c,
            fill: c.sunk,
            edge: c.metal,
            inlay: c.inlay,
            inlayInset: theme.metrics.inlayInset,
            stroke: theme.stroke,
          ),
          Directionality.of(context),
        ),
      ),
      columnBuilder: (context, column, cards) => DecoratedBox(
        decoration: ShapeDecoration(
          color: c.surface,
          shape: lacquerShape(
            theme,
            // The cards' own step, close inside it.
            RawCorner.small,
            side: BorderSide(
              // The column a card would drop in is edged in brass.
              color: column.isTarget ? c.metal : c.line,
              width: theme.stroke,
            ),
          ),
        ),
        child: Padding(
          // The cards that scroll stay inside the line, round its corners.
          padding: EdgeInsets.all(theme.stroke),
          child: ClipPath(
            clipper: ShapeBorderClipper(
              shape: lacquerShape(theme, RawCorner.small),
              textDirection: Directionality.of(context),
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
      ),
      itemBuilder: (context, item, details) =>
          _card(context, details, itemBuilder(context, item)),
    );
  }

  ShapeBorder _cardShape(LacquerThemeData theme, Set<WidgetState> states) {
    final layered = RawStyleOf([style, theme.boardStyle], states);
    return lacquerShape(
      theme,
      RawCorner.small,
      corners: layered.corners,
      shape: layered.shape,
      borderRadius: layered.borderRadius,
    );
  }

  // A card: a plate a step up from its column, edged and inlaid in brass while it
  // is held.
  Widget _card(
    BuildContext context,
    RawBoardItemDetails details,
    Widget child,
  ) {
    final theme = LacquerTheme.of(context);
    final c = theme.colors;
    final direction = Directionality.of(context);
    final states = details.states;
    final layered = RawStyleOf([style, theme.boardStyle], states);
    final held = details.isDragged;
    final dark = c.brightness == Brightness.dark;
    final shape = _cardShape(theme, states);
    final shadows = lacquerShadows(layered, [
      BoxShadow(
        color: const Color(0xFF000000).withValues(alpha: dark ? 0.55 : 0.2),
        blurRadius: dark ? 18 : 10,
        offset: Offset(0, dark ? 8 : 4),
      ),
    ]);
    return AnimatedBuilder(
      animation: details.lift,
      builder: (context, child) {
        final lift = details.lift.value.clamp(0.0, 1.0);
        return DecoratedBox(
          decoration: RawShapeDecoration(
            shape: shape,
            shadows: lift == 0
                ? null
                : [
                    for (final shadow in shadows)
                      shadow
                          .scale(lift)
                          .copyWith(
                            color: shadow.color.withValues(
                              alpha: shadow.color.a * lift,
                            ),
                          ),
                  ],
          ),
          child: child,
        );
      },
      child: LacquerStateSprings(
        states: held ? const {} : states,
        builder: (context, v, child) => CustomPaint(
          painter: LacquerPlatePainter(
            LacquerPlate(
              shape: shape,
              colors: c,
              fill: layered.backgroundColor ?? c.raised,
              edge:
                  layered.sideColor ??
                  (held ? c.metal : Color.lerp(c.line, c.metal, 0.3)!),
              side: layered.side,
              stroke: theme.stroke,
              inlay: held ? c.inlay : const Color(0x00000000),
              inlayInset: theme.metrics.inlayInset,
              overlay: lacquerPlateOverlay(
                v,
                c.text,
                metal: c.metal,
                sheen: theme.ornament.polish,
              ),
            ),
            direction,
          ),
          foregroundPainter: LacquerWideLines(c.accent, v.focus),
          child: child,
        ),
        child: Padding(
          padding:
              layered.padding(direction) ??
              const EdgeInsets.all(LacquerSpacing.medium),
          child: SizedBox(
            width: double.infinity,
            child: DefaultTextStyle.merge(
              style: theme.textTheme.body
                  .copyWith(color: layered.foregroundColor ?? c.text)
                  .merge(layered.textStyle),
              child: child,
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
      ..add(DoubleProperty('columnWidth', columnWidth, defaultValue: 248.0))
      ..add(StringProperty('semanticLabel', semanticLabel, defaultValue: null))
      ..add(
        DiagnosticsProperty<LacquerStyle>('style', style, defaultValue: null),
      );
  }
}

// A column's name in tracked capitals and how many cards are in it, over a
// hairline, with the app's own at its end.
class _Heading extends StatelessWidget {
  const _Heading({required this.details});

  final RawBoardColumnDetails<Object> details;

  @override
  Widget build(BuildContext context) {
    final theme = LacquerTheme.of(context);
    final c = theme.colors;
    final column = details.column;
    return DecoratedBox(
      decoration: BoxDecoration(
        border: Border(
          bottom: BorderSide(color: c.line, width: theme.stroke),
        ),
      ),
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 48),
        child: Padding(
          // The name starts where the cards' words do.
          padding: const EdgeInsetsDirectional.fromSTEB(
            LacquerSpacing.small + LacquerSpacing.medium,
            LacquerSpacing.tight,
            LacquerSpacing.small,
            LacquerSpacing.tight,
          ),
          child: Row(
            children: [
              Expanded(
                child: Row(
                  children: [
                    Flexible(
                      child: Semantics(
                        header: true,
                        child: lacquerText(
                          column.labelWidget ?? Text(column.label),
                          caps: true,
                          style: theme.textTheme.label.copyWith(
                            color: c.accent,
                          ),
                        ),
                      ),
                    ),
                    if (column.labelWidget == null) ...[
                      const SizedBox(width: LacquerSpacing.small),
                      Text(
                        RawWidgetsLocalizations.of(context)
                            .formatDecimal(details.count),
                        style: theme.textTheme.secondary.copyWith(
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
      ),
    );
  }
}
