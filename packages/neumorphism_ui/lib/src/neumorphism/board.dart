// A board: columns pressed into the wall with the app's own cards raised in them, moved from one to another.
import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import 'component_themes.dart';
import 'controls.dart' show NeumorphicTapSurface;
import 'frames.dart';
import 'helpers/corners.dart';
import 'helpers/moulded.dart';
import 'helpers/relief.dart';
import 'helpers/slot.dart';
import 'theme.dart';
import 'helpers/inner_shade.dart' show NeumorphicOutline;

export 'package:ui_core/ui_core.dart'
    show RawBoardColumn, RawBoardMove, RawBoardPlace;

/// A board: columns of cards that a user moves within a column and to another, such as the steps of a job. It needs a
/// height, such as from an [Expanded].
///
/// Your app keeps the lists: [onMove] tells where a card was put, and you then build the board with the changed
/// [columns].
///
/// With the keyboard, the arrow keys go from card to card, Space picks one up and puts it down, and Escape puts it
/// back.
///
/// ```dart
/// SizedBox(height: 400, child: NeumorphicBoard<String>(columns: const [RawBoardColumn(id: 'todo', label: 'To do', items: ['Order paper']), RawBoardColumn(id: 'done', label: 'Done', items: [])], labelOf: (item) => item, itemBuilder: (context, item) => Text(item), onMove: (move) {}))
/// ```
class NeumorphicBoard<T extends Object> extends StatelessWidget {
  /// A board of [columns].
  const NeumorphicBoard({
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

  /// What identifies a card on the board; null uses the card's item itself.
  final Object Function(T item)? keyOf;

  /// Called when a card is pressed, or Enter with the focus on it; null does nothing.
  final ValueChanged<T>? onActivate;

  /// The width of a column when they don't all fit. Otherwise they share the width.
  final double columnWidth;

  /// The space round the columns, which scrolls with them.
  final EdgeInsets padding;

  /// The controller for scrolling sideways. You create it and dispose it.
  final ScrollController? controller;

  /// The name for a screen reader.
  final String? semanticLabel;

  /// The style; it overrides [NeumorphicThemeData.boardStyle]. It is for the cards, in each state, such as
  /// [WidgetState.dragged].
  ///
  /// Doesn't use `minimumSize`, `maximumSize`, `fixedSize` and `iconSize`.
  final NeumorphicStyle? style;

  // The floor beside the cards, which their light and shade fall on, and a card's own room round its content.
  static const double _floor = 12, _room = 14;

  @override
  Widget build(BuildContext context) {
    final t = NeumorphicTheme.of(context);
    final well = t.shapes.corner(t.shapes.well);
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
      motion: RawMotion.timed(
        duration: t.motion.raise,
        curve: t.motion.standard,
      ),
      itemSpacing: 14,
      // The first card's light ends below the heading.
      itemsPadding: const EdgeInsets.fromLTRB(_floor, 12, _floor, 18),
      slotBuilder: (context) => NeumorphicSurface(
        cast: NeumorphicSurfaceLevel.groove,
        shape: neumorphicCut(
          context,
          neumorphicStyleOf([style, t.boardStyle], const {}),
          t.shapes.corner(t.shapes.control),
        ),
      ),
      columnBuilder: (context, column, cards) => NeumorphicSurface(
        cast: NeumorphicSurfaceLevel.well,
        shape: well,
        // The well a card would drop in takes a breath of the pigment.
        live: column.isTarget,
        child: ClipPath(
          clipper: ShapeBorderClipper(
            shape: well,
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
      itemBuilder: (context, item, details) =>
          _card(context, details, itemBuilder(context, item)),
    );
  }

  // A card: a part raised in its well, and off the wall altogether while it is held.
  Widget _card(
    BuildContext context,
    RawBoardItemDetails details,
    Widget child,
  ) {
    final t = NeumorphicTheme.of(context);
    final held = details.isDragged;
    final states = held ? {WidgetState.dragged} : details.states;
    final look = neumorphicStyleOf([style, t.boardStyle], states);
    final shape = neumorphicCut(
      context,
      look,
      t.shapes.corner(t.shapes.control),
    );
    return AnimatedBuilder(
      animation: details.lift,
      builder: (context, child) => CustomPaint(
        painter: _CarriedPainter(
          colors: t.colors,
          elevation: neumorphicElevation(t, look),
          shape: shape,
          lift: details.lift.value.clamp(0.0, 1.0),
          flat: NeumorphicFlatScope.of(context),
          direction: Directionality.of(context),
        ),
        child: child,
      ),
      child: NeumorphicTapSurface(
        states: states,
        shape: shape,
        padToTarget: false,
        child: NeumorphicSurface(
          cast: NeumorphicSurfaceLevel.part,
          style: style,
          themeStyle: t.boardStyle,
          shape: shape,
          states: states,
          outlined: true,
          padding: const EdgeInsets.all(_room),
          child: SizedBox(
            width: double.infinity,
            child: DefaultTextStyle.merge(
              style: t.textTheme.body
                  .merge(look.textStyle)
                  .copyWith(color: look.foregroundColor),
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
      ..add(ObjectFlagProperty.has('labelOf', labelOf))
      ..add(ObjectFlagProperty.has('itemBuilder', itemBuilder))
      ..add(ObjectFlagProperty.has('onMove', onMove))
      ..add(ObjectFlagProperty.has('canMove', canMove))
      ..add(ObjectFlagProperty.has('keyOf', keyOf))
      ..add(ObjectFlagProperty.has('onActivate', onActivate))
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
        DiagnosticsProperty<NeumorphicStyle>(
          'style',
          style,
          defaultValue: null,
        ),
      );
  }
}

// A column's name and how many cards are in it, with the app's own at its end.
class _Heading extends StatelessWidget {
  const _Heading({required this.details});

  final RawBoardColumnDetails<Object> details;

  @override
  Widget build(BuildContext context) {
    final t = NeumorphicTheme.of(context);
    final column = details.column;
    return ConstrainedBox(
      constraints: const BoxConstraints(minHeight: 46),
      child: Padding(
        // The name starts where the cards' words do.
        padding: const EdgeInsetsDirectional.fromSTEB(
          NeumorphicBoard._floor + NeumorphicBoard._room,
          4,
          NeumorphicBoard._floor,
          0,
        ),
        child: Row(
          children: [
            Expanded(
              // Large text puts the count under the name, whose words stay whole.
              child: Wrap(
                spacing: 8,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  Semantics(
                    header: true,
                    child: neumorphicText(
                      column.labelWidget ?? Text(column.label),
                      style: t.textTheme.title,
                    ),
                  ),
                  if (column.labelWidget == null)
                    Text(
                      RawWidgetsLocalizations.of(context)
                          .formatDecimal(details.count),
                      style: t.textTheme.caption.tabular,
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

// The longer light and shade of a card that is held, under its own.
class _CarriedPainter extends CustomPainter {
  const _CarriedPainter({
    required this.colors,
    required this.elevation,
    required this.shape,
    required this.lift,
    required this.flat,
    required this.direction,
  });

  final NeumorphicColors colors;
  final NeumorphicReliefDepth elevation;
  final OutlinedBorder shape;
  final double lift;
  final bool flat;
  final TextDirection direction;

  @override
  void paint(Canvas canvas, Size size) {
    if (lift <= 0) return;
    neumorphicPaintCast(
      canvas,
      shape.neumorphicPath(Offset.zero & size, textDirection: direction),
      NeumorphicDraw.casting,
      colors,
      flat: flat,
      elevation: elevation.copyWith(
        depth: elevation.depth * lift,
        strength: elevation.strength * lift,
      ),
    );
  }

  @override
  bool shouldRepaint(_CarriedPainter old) =>
      old.colors != colors ||
      old.elevation != elevation ||
      old.shape != shape ||
      old.lift != lift ||
      old.flat != flat ||
      old.direction != direction;
}
