/// A board: columns of the app's own cards, moved from one to another.
library;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../component_themes.dart';
import '../helpers/dash_paint.dart';
import '../helpers/kit_paint.dart';
import '../helpers/face.dart';
import '../helpers/styled.dart';
import '../theme.dart';

export 'package:ui_core/ui_core.dart'
    show RawBoardColumn, RawBoardMove, RawBoardPlace;

/// A board: columns of cards that move within a column and from one to another,
/// like the steps of a job. A column is a quiet strip of the page with its name
/// and its count over it; a card held over it leaves a dashed place where it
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
/// SizedBox(height: 400, child: MinimalBoard<String>(columns: const [RawBoardColumn(id: 'todo', label: 'To do', items: ['Order paper']), RawBoardColumn(id: 'done', label: 'Done', items: [])], labelOf: (item) => item, itemBuilder: (context, item) => Text(item), onMove: (move) {}))
/// ```
class MinimalBoard<T extends Object> extends StatelessWidget {
  /// A board of [columns].
  const MinimalBoard({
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

  /// A card's style, over `components.board`, at each of its states (`dragged`
  /// while it is held).
  /// It reads `fill`, `foreground`, `edge`, `side`, `shape`, `borderRadius`,
  /// `corners`, `padding`, `textStyle`, `depth` and `shadows`.
  final MinimalStyle? style;

  @override
  Widget build(BuildContext context) {
    final t = context.minimalTheme;
    final motion = MinimalMotion.of(context);
    final strip = Color.alphaBlend(t.sunken, t.background);
    return RawBoard<T>(
      columns: columns,
      labelOf: labelOf,
      onMove: onMove,
      canMove: canMove,
      keyOf: keyOf,
      onActivate: onActivate,
      columnWidth: columnWidth,
      columnSpacing: MinimalSpacing.s12,
      itemSpacing: MinimalSpacing.s8,
      padding: padding,
      controller: controller,
      semanticLabel: semanticLabel,
      motion: RawMotion.timed(duration: t.motion.slow, curve: t.motion.curve),
      itemsPadding: const EdgeInsets.fromLTRB(
        MinimalSpacing.s8,
        MinimalSpacing.s4,
        MinimalSpacing.s8,
        MinimalSpacing.s8,
      ),
      slotBuilder: (context) => CustomPaint(
        painter: MinimalDashPainter(
          shape: t.shapes.small,
          color: t.input,
          fill: t.card.withValues(alpha: 0),
          width: t.borderWidth,
          textDirection: Directionality.of(context),
        ),
      ),
      columnBuilder: (context, column, cards) => AnimatedContainer(
        duration: motion.base,
        curve: motion.curve,
        clipBehavior: Clip.antiAlias,
        // The column a card would go to stands a step off the page.
        decoration: minimalFrame(
          t.shapes.medium,
          fill: column.isTarget ? Color.alphaBlend(t.muted, strip) : strip,
        ),
        child: MinimalBackgroundFill(
          fill: strip,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _Heading(details: column),
              Expanded(child: cards),
            ],
          ),
        ),
      ),
      itemBuilder: (context, item, details) => AnimatedBuilder(
        animation: details.lift,
        builder: (context, child) => _card(
          context,
          details,
          context.minimalStill
              ? (details.isDragged ? 1 : 0)
              : details.lift.value.clamp(0.0, 1.0),
          child!,
        ),
        child: itemBuilder(context, item),
      ),
    );
  }

  // A card: a hairline card on its strip, over all of them while it is held.
  Widget _card(
    BuildContext context,
    RawBoardItemDetails details,
    double up,
    Widget child,
  ) {
    final t = context.minimalTheme;
    final states = details.states;
    final so = RawStyleOf([style, t.components.board], states);
    final shape = so.outline(t, RawCorner.small);
    final fill = so.backgroundColor ?? t.card;
    return MinimalAnimatedBox(
      padding:
          so.paddingIn(context) ?? const EdgeInsets.all(MinimalSpacing.s12),
      decoration: minimalFrame(
        shape,
        fill: fill,
        side: so.borderSide(
          details.isDragged || states.contains(WidgetState.hovered)
              ? t.borderStrong
              : t.border,
          t.borderWidth,
        ),
        shadows:
            so.lift(t, null) ??
            [for (final shadow in t.shadowMd) shadow.scale(up)],
      ),
      foregroundDecoration: minimalStateLayer(t, shape, {
        for (final state in states)
          // Held, it is what it was; the page under it moves.
          if (!details.isDragged && state != WidgetState.hovered ||
              state == WidgetState.focused)
            state,
      }, gapColor: minimalBackgroundColor(context)),
      builder: (context, _) => MinimalBackgroundFill(
        fill: fill,
        child: SizedBox(
          width: double.infinity,
          child: DefaultTextStyle.merge(
            style: so.text(t.bodySmall, so.foregroundColor ?? t.foreground),
            child: child,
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
        DiagnosticsProperty<MinimalStyle>('style', style, defaultValue: null),
      );
  }
}

// A column's name and how many cards are in it, and the app's own at its end.
class _Heading extends StatelessWidget {
  const _Heading({required this.details});

  final RawBoardColumnDetails<Object> details;

  @override
  Widget build(BuildContext context) {
    final t = context.minimalTheme;
    final column = details.column;
    return ConstrainedBox(
      constraints: const BoxConstraints(minHeight: 40),
      child: Padding(
        padding: const EdgeInsetsDirectional.only(
          start: MinimalSpacing.s8 + MinimalSpacing.s4,
          end: MinimalSpacing.s4,
          top: MinimalSpacing.s4,
          bottom: MinimalSpacing.s4,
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
                        style: t.bodySmall.semibold.c(t.foreground),
                        child: column.labelWidget ?? Text(column.label),
                      ),
                    ),
                  ),
                  if (column.labelWidget == null) ...[
                    const SizedBox.square(dimension: MinimalSpacing.s8),
                    Text(
                      RawWidgetsLocalizations.of(context)
                          .formatDecimal(details.count),
                      style: t.mono.c(t.mutedForeground),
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
