/// A board: columns of the app's own cards, moved from one to another.
library;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import 'options.dart';
import 'shared/pointer_rule.dart';
import 'shared/state_rule.dart';
import 'surface.dart';
import 'theme.dart';

export 'package:ui_core/ui_core.dart'
    show RawBoardColumn, RawBoardMove, RawBoardPlace;

/// A board: columns of cards that move within a column and from one to another,
/// like the steps of a job. A column is a ruled box under a head turned over; a
/// card is a block on its hard shadow. Held, it comes up off a longer one, and the
/// place where it would lie is hatched.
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
/// SizedBox(height: 400, child: BrutalBoard<String>(columns: const [RawBoardColumn(id: 'todo', label: 'To do', items: ['Order paper']), RawBoardColumn(id: 'done', label: 'Done', items: [])], labelOf: (item) => item, itemBuilder: (context, item) => Text(item), onMove: (move) {}))
/// ```
class BrutalBoard<T extends Object> extends StatelessWidget {
  /// A board of [columns].
  const BrutalBoard({
    super.key,
    required this.columns,
    required this.labelOf,
    required this.itemBuilder,
    this.onMove,
    this.canMove,
    this.keyOf,
    this.onActivate,
    this.columnWidth = 264,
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

  /// Its cards' style, over [BrutalThemeData.boardStyle].
  ///
  /// Reads only `fill`, `foreground`, `iconColor`, `edge`, `side`, `shape`,
  /// `borderRadius`, `corners`, `padding`, `textStyle`, `depth` and `shadows`.
  final BrutalStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = BrutalTheme.of(context);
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
      columnSpacing: BrutalSpacing.regular,
      itemSpacing: BrutalSpacing.medium + theme.shadowReach,
      motion: theme.motion.move,
      itemsPadding: EdgeInsetsDirectional.only(
        start: BrutalSpacing.medium,
        end: BrutalSpacing.medium + theme.shadowReach,
        top: BrutalSpacing.medium,
        bottom: BrutalSpacing.medium + theme.shadowReach,
      ).resolve(Directionality.of(context)),
      slotBuilder: (context) => CustomPaint(
        painter: _Hatched(c.foreground, theme.borderWidth),
        child: const SizedBox.expand(),
      ),
      columnBuilder: (context, column, cards) => BrutalSurface(
        clipBehavior: Clip.antiAlias,
        decoration: BrutalSurfaceDecoration(
          fill: c.paper,
          border: theme.ruleColor,
          foreground: c.foreground,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _Heading(details: column),
            Expanded(child: cards),
          ],
        ),
      ),
      itemBuilder: (context, item, details) =>
          _card(context, details, itemBuilder(context, item)),
    );
  }

  // A block on its hard shadow. Held, it is up off it and back from the end side,
  // and the shadow is twice as long.
  Widget _card(
    BuildContext context,
    RawBoardItemDetails details,
    Widget child,
  ) {
    final theme = BrutalTheme.of(context);
    final c = theme.colors;
    final states = details.states;
    final so = RawStyleOf([style, theme.boardStyle], states);
    final fill = so.backgroundColor ?? c.surface;
    final ink =
        so.foregroundColor ??
        (so.backgroundColor == null ? c.foreground : c.onColor(fill));
    final shift = theme.shadowIn(Directionality.of(context));
    return AnimatedBuilder(
      animation: details.lift,
      builder: (context, child) {
        final up = details.lift.value.clamp(0.0, 1.0);
        return Transform.translate(
          offset: -shift * up,
          child: BrutalSurface(
            decoration: so.form(
              BrutalSurfaceDecoration(
                fill: fill,
                border: so.ruleColor(c) ?? theme.ruleColor,
                foreground: ink,
                shadow: theme.shadowColor,
                depth: 1 + up,
                travel: details.isDragged || up > 0 ? 0 : brutalTravel(states),
                focus: states.contains(WidgetState.focused)
                    ? theme.focusColorOn(c.foreground)
                    : c.foreground.withValues(alpha: 0),
              ),
            ),
            child: child,
          ),
        );
      },
      child: Padding(
        padding:
            so.padding(Directionality.of(context)) ??
            const EdgeInsets.all(BrutalSpacing.medium),
        child: SizedBox(
          width: double.infinity,
          child: DefaultTextStyle.merge(
            style: so.text(theme.textTheme.body).copyWith(color: ink),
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
      ..add(DoubleProperty('columnWidth', columnWidth, defaultValue: 264.0))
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
        DiagnosticsProperty<BrutalStyle>('style', style, defaultValue: null),
      );
  }
}

// A column's head, turned over: its name, the number of cards in it, and the
// app's own at its end. Over the column a card would go to, it takes the look's
// one signal colour.
class _Heading extends StatelessWidget {
  const _Heading({required this.details});

  final RawBoardColumnDetails<Object> details;

  @override
  Widget build(BuildContext context) {
    final theme = BrutalTheme.of(context);
    final c = theme.colors;
    final column = details.column;
    final ink = details.isTarget ? c.onSignal : c.paper;
    final fill = details.isTarget ? c.signal : c.foreground;
    return AnimatedBrutalSurface(
      motion: theme.motion.color,
      decoration: BrutalSurfaceDecoration(
        fill: fill,
        border: c.foreground.withValues(alpha: 0),
        foreground: ink,
        borderWidth: 0,
      ),
      child: ConstrainedBox(
        constraints: BoxConstraints(minHeight: theme.controlHeight),
        child: Padding(
          padding: const EdgeInsetsDirectional.fromSTEB(
            BrutalSpacing.medium,
            BrutalSpacing.tight,
            BrutalSpacing.small,
            BrutalSpacing.tight,
          ),
          child: Row(
            children: [
              Expanded(
                child: Row(
                  spacing: BrutalSpacing.small,
                  children: [
                    Flexible(
                      child: Semantics(
                        header: true,
                        child: DefaultTextStyle.merge(
                          style: theme.textTheme.label.copyWith(color: ink),
                          child: column.labelWidget ?? Text(column.label),
                        ),
                      ),
                    ),
                    if (column.labelWidget == null)
                      Text(
                        RawWidgetsLocalizations.of(context)
                            .formatDecimal(details.count),
                        style: theme.textTheme.secondary.copyWith(
                          color: ink,
                          fontFeatures: const [FontFeature.tabularFigures()],
                        ),
                      ),
                  ],
                ),
              ),
              if (column.trailing case final trailing?)
                BrutalTheme(
                  data: theme.copyWith(
                    iconButtonStyle: _onHead(
                      ink,
                      fill,
                    ).merge(theme.iconButtonStyle),
                  ),
                  child: trailing,
                ),
            ],
          ),
        ),
      ),
    );
  }
}

// An icon button on the head, in its words' colour, turned over while it is
// held down.
BrutalStyle _onHead(Color ink, Color fill) {
  bool held(Set<WidgetState> states) =>
      states.contains(WidgetState.pressed) ||
      states.contains(WidgetState.selected);
  return BrutalStyle(
    foregroundColor: WidgetStateProperty.resolveWith(
      (states) => states.contains(WidgetState.disabled)
          ? null
          : held(states)
          ? fill
          : ink,
    ),
    backgroundColor: WidgetStateProperty.resolveWith(
      (states) => held(states) ? ink : fill.withValues(alpha: 0),
    ),
    sideColor: WidgetStatePropertyAll(ink),
  );
}

// Where a card would lie: a ruled box of slanted lines.
class _Hatched extends CustomPainter {
  const _Hatched(this.color, this.rule);

  final Color color;
  final double rule;

  @override
  void paint(Canvas canvas, Size size) {
    final box = Offset.zero & size;
    if (box.isEmpty) return;
    canvas
      ..save()
      ..clipRect(box);
    brutalPaintPattern(
      canvas,
      box,
      const BrutalShadow(fill: BrutalShadowFill.hatched, weight: 1, spacing: 8),
      color,
    );
    canvas
      ..restore()
      ..drawRect(
        box.deflate(rule / 2),
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = rule
          ..color = color,
      );
  }

  @override
  bool shouldRepaint(_Hatched old) => old.color != color || old.rule != rule;
}
