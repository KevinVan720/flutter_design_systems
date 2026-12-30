/// A board of cards in columns.
library;

import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import 'parts/corners.dart';
import 'parts/menu_parts.dart';
import 'surface.dart';
import 'theme.dart';

export 'package:ui_core/ui_core.dart'
    show RawBoardColumn, RawBoardMove, RawBoardPlace;

/// Columns of cards that can be moved within a column or to another, like the
/// steps of a job. [onMove] tells you where a card was put, and you change
/// [columns].
///
/// A mouse drags a card at once, a finger after a short press. With the
/// keyboard, the arrow keys go from card to card, Space picks one up and puts
/// it down, and Escape puts it back.
///
/// Give it a height, with an [Expanded] or a [SizedBox].
///
/// ```dart
/// SizedBox(height: 400, child: GlossBoard<String>(columns: const [RawBoardColumn(id: 'todo', label: 'To do', items: ['Order paper']), RawBoardColumn(id: 'done', label: 'Done', items: [])], labelOf: (item) => item, itemBuilder: (context, item) => Text(item), onMove: (move) {}))
/// ```
class GlossBoard<T extends Object> extends StatelessWidget {
  /// A [GlossStyle] from plain values.
  static final styleFrom = glossStyleFrom;

  /// A board of [columns].
  const GlossBoard({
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

  /// The columns, in reading order.
  final List<RawBoardColumn<T>> columns;

  /// A card's name, for a screen reader.
  final String Function(T item) labelOf;

  /// Builds a card's content.
  final Widget Function(BuildContext context, T item) itemBuilder;

  /// Called with a card's new place; null makes the board read-only.
  final ValueChanged<RawBoardMove<T>>? onMove;

  /// Whether a card can go to a place; anywhere when null.
  final bool Function(RawBoardMove<T> move)? canMove;

  /// A card's key, unique on the board; the card itself when null.
  final Object Function(T item)? keyOf;

  /// Called when a card is pressed or opened with Enter.
  final ValueChanged<T>? onActivate;

  /// The width of a column where they don't all fit; where they do, they share
  /// the board's width.
  final double columnWidth;

  /// The padding round the columns, inside the scroll view.
  final EdgeInsets padding;

  /// Scrolls the board sideways. Dispose it yourself.
  final ScrollController? controller;

  /// The board's name for a screen reader.
  final String? semanticLabel;

  /// A card's style, over [GlossThemeData.boardStyle]; the state is `dragged`
  /// while it is held.
  ///
  /// Doesn't use `iconColor`, `minimumSize`, `maximumSize`, `fixedSize`,
  /// `alignment`, `iconSize`, `mouseCursor` and `tapTargetSize`.
  final GlossStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = GlossTheme.of(context);
    final c = theme.colors;
    final radius = glossCorner(theme, RawCorner.large);
    // The cards stand concentric in their tray.
    final corner = math.max(
      math.min(radius, glossCorner(theme, RawCorner.extraSmall)),
      radius - _side,
    );
    final tray = GlossSurfaceDecoration.well(c, radius: radius);
    return RawBoard<T>(
      columns: columns,
      labelOf: labelOf,
      onMove: onMove,
      canMove: canMove,
      keyOf: keyOf,
      onActivate: onActivate,
      columnWidth: columnWidth,
      columnSpacing: GlossSpacing.regular,
      itemSpacing: GlossSpacing.small,
      padding: padding,
      controller: controller,
      semanticLabel: semanticLabel,
      motion: theme.motion.panel,
      // Room for a card's shadow at the tray's foot.
      itemsPadding: const EdgeInsets.fromLTRB(
        _side,
        GlossMetrics.borderPadding,
        _side,
        GlossSpacing.medium,
      ),
      // A socket in the tray's floor, lit jade from its foot.
      slotBuilder: (context) => GlossSurface(
        decoration: glossLitFloor(c, radius: corner).copyWith(
          lift: -1,
          shade: c.wellShade,
          lip: c.lip,
          glow: glossFocusGlow(c),
        ),
      ),
      columnBuilder: (context, column, cards) => AnimatedGlossSurface(
        // The tray a card would drop in lights from inside.
        decoration: column.isTarget
            ? tray.copyWith(glow: glossFocusGlow(c))
            : tray,
        child: ClipRRect(
          borderRadius: BorderRadius.circular(radius),
          child: GlossGroundScope(
            ground: GlossGround.well,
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
          _card(context, details, corner, itemBuilder(context, item)),
    );
  }

  // The room round the cards in their tray.
  static const double _side = 8;

  // A glazed tile lying in its tray; held, it stands well clear of it.
  Widget _card(
    BuildContext context,
    RawBoardItemDetails details,
    double corner,
    Widget child,
  ) {
    final theme = GlossTheme.of(context);
    final c = theme.colors;
    final states = details.states;
    final direction = Directionality.of(context);
    final so = RawStyleOf([style, theme.boardStyle], states);
    final held = details.isDragged;
    final pressed = states.contains(WidgetState.pressed) && !held;
    final focused = states.contains(WidgetState.focused) && !pressed;
    var tile = GlossSurfaceDecoration.porcelain(c, radius: corner);
    if (so.backgroundColor case final fill?) tile = tile.glazed(fill);
    tile = tile.copyWith(
      foreground: so.foregroundColor,
      edge: so.sideColor,
      side: so.side,
      shape: glossMould(so, theme),
      depth: so.depth,
      shadows: so.shadows,
      corners: glossCornersOf(theme, so, RawCorner.medium, direction),
      lift: held
          ? 1
          : pressed
          ? 0.1
          : states.contains(WidgetState.hovered)
          ? 0.7
          : 0.35,
      focus: glossFocusOf(c, focused: focused),
      glow: focused ? glossKeyedGlow(c) : null,
    );
    return AnimatedBuilder(
      animation: details.lift,
      builder: (context, child) => Transform.scale(
        scale: rawReduceMotionOf(context)
            ? 1
            : 1 + 0.02 * details.lift.value.clamp(0.0, 1.0),
        child: child,
      ),
      child: AnimatedGlossSurface(
        decoration: tile,
        child: Padding(
          padding:
              so.padding(direction) ??
              const EdgeInsets.all(GlossSpacing.medium),
          child: SizedBox(
            width: double.infinity,
            child: IconTheme.merge(
              data: IconThemeData(color: tile.foreground),
              child: DefaultTextStyle.merge(
                style: theme.textTheme.body
                    .copyWith(color: tile.foreground)
                    .merge(so.textStyle),
                child: GlossGroundScope(
                  ground: GlossGround.glaze,
                  child: child,
                ),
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
      ..add(DoubleProperty('columnWidth', columnWidth, defaultValue: 248.0))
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
        DiagnosticsProperty<GlossStyle>('style', style, defaultValue: null),
      );
  }
}

// A tray's name, letterpressed into it, with the number of cards in it, and the
// app's own at its end.
class _Heading extends StatelessWidget {
  const _Heading({required this.details});

  final RawBoardColumnDetails<Object> details;

  @override
  Widget build(BuildContext context) {
    final theme = GlossTheme.of(context);
    final c = theme.colors;
    final column = details.column;
    return ConstrainedBox(
      constraints: BoxConstraints(minHeight: theme.controlHeight),
      child: Padding(
        // Its name stands over the words of its tiles.
        padding: const EdgeInsetsDirectional.fromSTEB(
          GlossBoard._side + GlossSpacing.medium,
          GlossSpacing.tight,
          GlossSpacing.small,
          GlossSpacing.tight,
        ),
        child: Row(
          children: [
            Expanded(
              child: Row(
                spacing: GlossSpacing.small,
                children: [
                  Flexible(
                    child: Semantics(
                      header: true,
                      child: DefaultTextStyle.merge(
                        style: glossLetterpress(
                          theme.textTheme.label.copyWith(color: c.text),
                          c,
                        ),
                        child: column.labelWidget ?? Text(column.label),
                      ),
                    ),
                  ),
                  if (column.labelWidget == null)
                    Text(
                      RawWidgetsLocalizations.of(context)
                          .formatDecimal(details.count),
                      style: theme.textTheme.secondary.copyWith(
                        color: c.textSecondary,
                        fontFeatures: const [FontFeature.tabularFigures()],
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
