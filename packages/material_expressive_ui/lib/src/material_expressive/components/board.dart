/// A board: columns of the app's own cards, moved from one to another.
library;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../component_themes.dart';
import '../elevation.dart';
import '../internal/tokens/reorder_list_tokens.g.dart';
import '../motion.dart';
import '../parts/change.dart';
import '../parts/part_style.dart';
import '../parts/state_container.dart';
import '../spacing.dart';
import '../states.dart' show ExpressiveFocusRing;
import '../theme.dart';

export 'package:ui_core/ui_core.dart'
    show RawBoardColumn, RawBoardMove, RawBoardPlace;

// How far over the first card its focus ring reaches: the cards scroll in a box
// that begins there.
const double _ringRoom =
    ExpressiveFocusRing.offset + ExpressiveFocusRing.thickness;

/// A board: columns of cards that move within a column and from one to another,
/// like the steps of a job. A column is a container with its name and
/// its count at its head; a card that is held comes up as a list's dragged item
/// does, and a place in the primary container opens where it would lie.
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
/// SizedBox(height: 400, child: ExpressiveBoard<String>(columns: const [RawBoardColumn(id: 'todo', label: 'To do', items: ['Order paper']), RawBoardColumn(id: 'done', label: 'Done', items: [])], labelOf: (item) => item, itemBuilder: (context, item) => Text(item), onMove: (move) {}))
/// ```
class ExpressiveBoard<T extends Object> extends StatelessWidget {
  /// A board of [columns].
  const ExpressiveBoard({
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

  /// The name for a screen reader.
  final String? semanticLabel;

  /// A card's style, over [ExpressiveThemeData.boardTheme], at each of its states (`dragged`
  /// while it is held).
  ///
  /// Doesn't use `overlayColor`, `minimumSize`, `iconSize`, `iconColor`,
  /// `maximumSize`, `fixedSize`, `alignment`, `motion`, `backgroundBuilder` and
  /// `foregroundBuilder`.
  final ExpressiveComponentThemeData? style;

  @override
  Widget build(BuildContext context) {
    final t = context.expressiveTheme;
    final c = t.colors;
    return RawBoard<T>(
      columns: columns,
      labelOf: labelOf,
      onMove: onMove,
      canMove: canMove,
      keyOf: keyOf,
      onActivate: onActivate,
      columnWidth: columnWidth,
      columnSpacing: ExpressiveSpacing.s12,
      itemSpacing: ExpressiveSpacing.s8,
      padding: padding,
      controller: controller,
      semanticLabel: semanticLabel,
      motion: expressiveMotionOf(context, ExpressiveMotionKey.fastSpatial),
      itemsPadding: const EdgeInsets.fromLTRB(
        ExpressiveSpacing.s8,
        _ringRoom,
        ExpressiveSpacing.s8,
        ExpressiveSpacing.s12,
      ),
      slotBuilder: (context) => DecoratedBox(
        decoration: ShapeDecoration(
          color: c.primaryContainer,
          shape:
              ExpressivePartStyle(t.boardTheme, style, const {}).shape ??
              t.shapes.large,
        ),
      ),
      columnBuilder: (context, column, cards) => ExpressiveSpringColor(
        value: column.isTarget ? c.surfaceContainerHighest : c.surfaceContainer,
        motion: ExpressiveMotionKey.fastEffects,
        child: ClipPath(
          clipper: ShapeBorderClipper(
            shape: t.shapes.extraLarge,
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
        builder: (context, color, child) => DecoratedBox(
          decoration: ShapeDecoration(color: color, shape: t.shapes.extraLarge),
          child: child,
        ),
      ),
      itemBuilder: (context, item, details) =>
          _card(context, details, itemBuilder(context, item)),
    );
  }

  // A card, which takes the dragged list item's container, corners and
  // elevation while it is held.
  Widget _card(
    BuildContext context,
    RawBoardItemDetails details,
    Widget child,
  ) {
    final t = context.expressiveTheme;
    final c = t.colors;
    final states = details.states;
    final held = details.isDragged;
    final own = ExpressivePartStyle(t.boardTheme, style, states);
    final ink =
        own.foreground ??
        (held
            ? c.role(ExpressiveReorderListTokens.itemLabelTextColor)
            : c.onSurface);
    return SizedBox(
      width: double.infinity,
      child: ExpressiveStateContainer(
        states: held
            ? states.intersection(const {WidgetState.focused})
            : states,
        shape:
            own.shape ??
            (held
                ? t.shapes.of(ExpressiveReorderListTokens.itemShape)
                : states.contains(WidgetState.pressed)
                ? t.shapes.extraLarge
                : t.shapes.large),
        side:
            own.side ??
            (own.outline == null
                ? BorderSide.none
                : BorderSide(color: own.outline!)),
        color:
            own.background ??
            (held
                ? c.role(ExpressiveReorderListTokens.itemContainerColor)
                : t.brightness == Brightness.dark
                ? c.surfaceContainerHighest
                : c.surfaceContainerLowest),
        contentColor: ink,
        componentStyle: ExpressiveComponentThemeData(
          elevation: WidgetStatePropertyAll(
            own.elevation ?? (held ? ExpressiveElevationLevel.level4.dp : 0),
          ),
          shadows: own.layered.shadows,
        ),
        padding: own.padding ?? const EdgeInsets.all(ExpressiveSpacing.s12),
        child: DefaultTextStyle.merge(
          style: t.type.bodyMedium.merge(own.textStyle).copyWith(color: ink),
          child: child,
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
        DiagnosticsProperty<ExpressiveComponentThemeData>(
          'style',
          style,
          defaultValue: null,
        ),
      );
  }
}

// A column's name and how many cards are in it, and the app's own at its end.
class _Heading extends StatelessWidget {
  const _Heading({required this.details});

  final RawBoardColumnDetails<Object> details;

  @override
  Widget build(BuildContext context) {
    final t = context.expressiveTheme;
    final c = t.colors;
    final column = details.column;
    return ConstrainedBox(
      // With the cards' room, the first card stands [ExpressiveSpacing.s4] under
      // [ExpressiveSpacing.s48].
      constraints: const BoxConstraints(
        minHeight: ExpressiveSpacing.s48 + ExpressiveSpacing.s4 - _ringRoom,
      ),
      child: Padding(
        padding: const EdgeInsetsDirectional.only(
          start: ExpressiveSpacing.s20,
          end: ExpressiveSpacing.s8,
          top: _ringRoom,
        ),
        child: Row(
          children: [
            Expanded(
              child: Row(
                spacing: ExpressiveSpacing.s8,
                children: [
                  Flexible(
                    child: Semantics(
                      header: true,
                      child: DefaultTextStyle.merge(
                        style: t.type.titleSmallEmphasized.copyWith(
                          color: c.onSurface,
                        ),
                        child: column.labelWidget ?? Text(column.label),
                      ),
                    ),
                  ),
                  if (column.labelWidget == null)
                    Text(
                      RawWidgetsLocalizations.of(context)
                          .formatDecimal(details.count),
                      style: t.type.labelLarge.copyWith(
                        color: c.onSurfaceVariant,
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
