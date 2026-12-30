/// A board: columns drawn on the page with the app's own cards in them, moved
/// from one to another.
library;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import 'parts/dashed_box.dart';
import 'parts/styled.dart';
import 'pencil.dart';
import 'theme.dart';

export 'package:ui_core/ui_core.dart'
    show RawBoardColumn, RawBoardMove, RawBoardPlace;

/// A board: columns of cards that move within a column and from one to another,
/// like the steps of a job. Each column is a box of darker paper with its name
/// over a rule; a card is a slip of paper that tilts a little while it is held,
/// and a dashed outline waits where it will lie.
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
/// SizedBox(height: 400, child: SketchBoard<String>(columns: const [RawBoardColumn(id: 'todo', label: 'To do', items: ['Order paper']), RawBoardColumn(id: 'done', label: 'Done', items: [])], labelOf: (item) => item, itemBuilder: (context, item) => Text(item), onMove: (move) {}))
/// ```
///
/// {@category Lists and data}
class SketchBoard<T extends Object> extends StatelessWidget {
  /// A board of [columns].
  const SketchBoard({
    super.key,
    required this.columns,
    required this.labelOf,
    required this.itemBuilder,
    this.onMove,
    this.canMove,
    this.keyOf,
    this.onActivate,
    this.columnWidth = 248,
    this.padding = const EdgeInsets.all(SketchSpacing.tight),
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

  /// The space round the columns, which scrolls with them: a little, for the
  /// lines that run past their corners.
  final EdgeInsets padding;

  /// Scrolls the board sideways. Yours to dispose.
  final ScrollController? controller;

  /// What a screen reader calls the board.
  final String? semanticLabel;

  /// Overrides a card, over [SketchThemeData.boardStyle], at each of its states
  /// (`dragged` while it is held).
  ///
  /// Reads only `fill`, `foreground`, `edge`, `side`, `shape`,
  /// `borderRadius`, `corners`, `padding`, `textStyle` and `shadows`.
  final SketchStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = SketchTheme.of(context);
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
      motion: theme.motion.state,
      itemsPadding: const EdgeInsets.fromLTRB(
        SketchSpacing.small,
        SketchSpacing.small,
        SketchSpacing.small,
        SketchSpacing.medium,
      ),
      slotBuilder: (context) => CustomPaint(
        painter: SketchDashedBox(
          color: c.accent,
          stroke: theme.stroke,
          roughness: theme.effects.line,
          radii: theme.radiiFor(
            const RawCorners.all(RawCorner.medium),
            const Size(248, 64),
          ),
        ),
      ),
      columnBuilder: (context, column, cards) => SketchFrame(
        seed: sketchSeed(column.column.id),
        decoration: SketchDecoration(
          fill: c.sunk,
          // The column a card would drop in is drawn in the accent.
          edge: column.isTarget ? c.accent : c.hairline,
          stroke: theme.stroke,
          wobbleScale: 1.1,
          radii: theme.radiiFor(
            const RawCorners.all(RawCorner.medium),
            const Size(248, 400),
          ),
        ),
        child: Padding(
          // The cards that scroll stay inside the line.
          padding: const EdgeInsets.all(2),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _Heading(details: column),
              Expanded(child: cards),
            ],
          ),
        ),
      ),
      itemBuilder: (context, item, details) => _card(
        context,
        details,
        sketchSeed(keyOf?.call(item) ?? labelOf(item)),
        itemBuilder(context, item),
      ),
    );
  }

  // A card: a slip of paper, tilted and drawn round once more while it is held.
  Widget _card(
    BuildContext context,
    RawBoardItemDetails details,
    int seed,
    Widget child,
  ) {
    final theme = SketchTheme.of(context);
    final c = theme.colors;
    final states = details.states;
    final layered = RawStyleOf([style, theme.boardStyle], states);
    final held = details.isDragged;
    final pressed = states.contains(WidgetState.pressed) && !held;
    const box = Size(232, 72);
    return AnimatedBuilder(
      animation: details.lift,
      builder: (context, child) => Transform.rotate(
        angle: !theme.effects.tilt || rawReduceMotionOf(context)
            ? 0
            : 0.02 * details.lift.value,
        child: child,
      ),
      child: SketchFrame(
        seed: seed,
        decoration:
            sketchDecoration(
              theme,
              layered,
              SketchDecoration(
                fill: c.raised,
                edge: held ? c.textMuted : c.pencil,
                stroke: theme.stroke,
                emphasis: held ? 1 : 0,
                overlay: pressed
                    ? c.pressOverlay
                    : states.contains(WidgetState.hovered) && !held
                    ? c.hoverOverlay
                    : null,
                radii: theme.radiiFor(
                  const RawCorners.all(RawCorner.small),
                  box,
                ),
              ),
              corners: const RawCorners.all(RawCorner.small),
              size: box,
              // Drawn round in the ink of the focus, as a field is.
            ).copyWith(
              edge: states.contains(WidgetState.focused) ? c.accent : null,
              emphasis: states.contains(WidgetState.focused) ? 1 : null,
            ),
        child: Padding(
          padding: sketchPadding(
            layered,
            context,
            const EdgeInsets.all(SketchSpacing.medium),
          ),
          child: SizedBox(
            width: double.infinity,
            child: DefaultTextStyle.merge(
              style: theme.textTheme.body
                  .merge(layered.textStyle)
                  .copyWith(color: layered.foregroundColor ?? c.text),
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
        DiagnosticsProperty<SketchStyle>('style', style, defaultValue: null),
      );
  }
}

// A column's name in the hand and how many cards are in it, over a rule, with
// the app's own at its end.
class _Heading extends StatelessWidget {
  const _Heading({required this.details});

  final RawBoardColumnDetails<Object> details;

  @override
  Widget build(BuildContext context) {
    final theme = SketchTheme.of(context);
    final c = theme.colors;
    final column = details.column;
    return SketchRule(
      color: c.hairline,
      seed: sketchSeed('rule ${column.label}'),
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 48),
        child: Padding(
          padding: const EdgeInsetsDirectional.fromSTEB(
            SketchSpacing.medium + 6,
            SketchSpacing.tight,
            SketchSpacing.small,
            SketchSpacing.tight,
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
                          style: theme.textTheme.section.copyWith(
                            color: c.text,
                          ),
                          child: column.labelWidget ?? Text(column.label),
                        ),
                      ),
                    ),
                    if (column.labelWidget == null) ...[
                      const SizedBox(width: SketchSpacing.small),
                      Text(
                        RawWidgetsLocalizations.of(context)
                            .formatDecimal(details.count),
                        style: theme.textTheme.bodySmall.copyWith(
                          color: c.textMuted,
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
