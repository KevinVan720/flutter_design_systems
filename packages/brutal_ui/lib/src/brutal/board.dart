/// A board with columns of cards.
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

/// Columns of cards that the user can move, as for the steps of a job.
///
/// A card is a [BrutalBlock] with a hard shadow. Your app holds the lists:
/// [onMove] says where a card was put, and a card whose move you don't make
/// goes back. [canMove] can refuse a place.
///
/// A mouse drags a card at once, a finger after a short hold. With the
/// keyboard, the arrow keys go to a card, Space picks it up and puts it down,
/// and Escape puts it back. The board needs a height, as in an [Expanded] or a
/// [SizedBox].
///
/// ```dart
/// SizedBox(height: 400, child: BrutalBoard<String>(columns: const [RawBoardColumn(id: 'todo', label: 'To do', items: ['Order paper']), RawBoardColumn(id: 'done', label: 'Done', items: [])], labelOf: (item) => item, itemBuilder: (context, item) => Text(item), onMove: (move) {}))
/// ```
class BrutalBoard<T extends Object> extends StatelessWidget {
  /// A board with [columns].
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

  /// The columns, from the start to the end.
  final List<RawBoardColumn<T>> columns;

  /// The name of a card for a screen reader.
  final String Function(T item) labelOf;

  /// Builds the content of a card.
  final Widget Function(BuildContext context, T item) itemBuilder;

  /// Called with each move of a card; null when cards can't be moved.
  final ValueChanged<RawBoardMove<T>>? onMove;

  /// Whether a card can go to a place; null allows all.
  final bool Function(RawBoardMove<T> move)? canMove;

  /// The key of a card, different for each one on the board; null uses the item
  /// itself.
  final Object Function(T item)? keyOf;

  /// Called on a tap on a card or Enter; null does nothing.
  final ValueChanged<T>? onActivate;

  /// The width of a column when not all fit. When they do, they share the width
  /// of the board.
  final double columnWidth;

  /// The space round the columns, which scrolls with them.
  final EdgeInsets padding;

  /// The controller for scrolling sideways. Dispose it yourself.
  final ScrollController? controller;

  /// The name for a screen reader.
  final String? semanticLabel;

  /// The style of its cards, over [BrutalThemeData.boardStyle].
  ///
  /// Doesn't use `minimumSize`, `maximumSize`, `fixedSize`, `motion`,
  /// `backgroundBuilder` and `foregroundBuilder`.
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
