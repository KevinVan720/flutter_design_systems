/// A board with columns of cards.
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

/// Cards in columns that can be dragged within a column and to another.
///
/// The board doesn't change your lists: move the card in [columns] when
/// [onMove] is called, or it goes back. A finger holds a card for a moment to
/// drag it. The board needs a height, such as from an [Expanded] or a
/// [SizedBox].
///
/// ```dart
/// SizedBox(height: 400, child: ExpressiveBoard<String>(columns: const [RawBoardColumn(id: 'todo', label: 'To do', items: ['Order paper']), RawBoardColumn(id: 'done', label: 'Done', items: [])], labelOf: (item) => item, itemBuilder: (context, item) => Text(item), onMove: (move) {}))
/// ```
class ExpressiveBoard<T extends Object> extends StatelessWidget {
  /// A board with [columns].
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

  /// The columns, in order.
  final List<RawBoardColumn<T>> columns;

  /// The name of a card, for a screen reader.
  final String Function(T item) labelOf;

  /// Builds the content of a card.
  final Widget Function(BuildContext context, T item) itemBuilder;

  /// Called when a card was moved; null means cards can't be moved.
  final ValueChanged<RawBoardMove<T>>? onMove;

  /// Whether a card can go to a place; null allows every place.
  final bool Function(RawBoardMove<T> move)? canMove;

  /// The key of a card, different for each; the item itself when null.
  final Object Function(T item)? keyOf;

  /// Called when a card is pressed; null does nothing.
  final ValueChanged<T>? onActivate;

  /// The width of a column when they don't all fit. If they do, they share the
  /// width.
  final double columnWidth;

  /// The space around the columns, which scrolls with them.
  final EdgeInsets padding;

  /// The controller for scrolling sideways; null creates one.
  final ScrollController? controller;

  /// The name for a screen reader.
  final String? semanticLabel;

  /// The style of a card, over [ExpressiveThemeData.boardTheme].
  ///
  /// A card that is held is `WidgetState.dragged`. Doesn't use `overlayColor`,
  /// `minimumSize`, `maximumSize`, `fixedSize`, `iconSize`, `iconColor`,
  /// `alignment`, `motion`, `backgroundBuilder` and `foregroundBuilder`.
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
