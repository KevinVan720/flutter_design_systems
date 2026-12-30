/// Sketch's board: columns of cards that can be moved.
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

/// A board: columns of cards that a user moves within a column and to another,
/// such as the steps of a job. It needs a height, such as from an [Expanded].
///
/// Your app keeps the lists: [onMove] tells where a card was put, and you then
/// build the board with the changed [columns].
///
/// With the keyboard, the arrow keys go from card to card, Space picks one up
/// and puts it down, and Escape puts it back.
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

  /// The columns, in order.
  final List<RawBoardColumn<T>> columns;

  /// The name of a card, for a screen reader.
  final String Function(T item) labelOf;

  /// Builds the content of a card.
  final Widget Function(BuildContext context, T item) itemBuilder;

  /// Called with the move the user made; null keeps the cards in their places.
  final ValueChanged<RawBoardMove<T>>? onMove;

  /// Whether a card can go to a place; null allows all.
  final bool Function(RawBoardMove<T> move)? canMove;

  /// The key of a card, which no other card on the board has; null uses the
  /// card itself.
  final Object Function(T item)? keyOf;

  /// Called when a card is pressed, or Enter with the focus on it; null does
  /// nothing.
  final ValueChanged<T>? onActivate;

  /// The width of a column when they don't all fit. Otherwise they share the
  /// width.
  final double columnWidth;

  /// The space round the columns, which scrolls with them.
  final EdgeInsets padding;

  /// The controller for scrolling sideways. You create it and dispose it.
  final ScrollController? controller;

  /// The name for a screen reader.
  final String? semanticLabel;

  /// The style; it overrides [SketchThemeData.boardStyle]. It is for the cards,
  /// in each state, such as [WidgetState.dragged].
  ///
  /// Uses only `backgroundColor`, `foregroundColor`, `sideColor`, `side`,
  /// `shape`, `borderRadius`, `corners`, `padding`, `textStyle` and `shadows`.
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
