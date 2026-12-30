/// Columns of cards that a user can move from one to another.
library;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import 'cap.dart';
import 'parts/backlight.dart';
import 'theme.dart';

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
/// SizedBox(height: 400, child: KeycapBoard<String>(columns: const [RawBoardColumn(id: 'todo', label: 'To do', items: ['Order paper']), RawBoardColumn(id: 'done', label: 'Done', items: [])], labelOf: (item) => item, itemBuilder: (context, item) => Text(item), onMove: (move) {}))
/// ```
class KeycapBoard<T extends Object> extends StatelessWidget {
  /// A board of [columns].
  const KeycapBoard({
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

  /// The style; it overrides [KeycapThemeData.boardStyle]. It is for the cards. Doesn't use `minimumSize`,
  /// `maximumSize`, `fixedSize` and `iconSize`.
  final KeycapStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = KeycapTheme.of(context);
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
      columnSpacing: KeycapSpacing.medium,
      itemSpacing: KeycapSpacing.small,
      motion: theme.motion.release,
      itemsPadding: const EdgeInsets.fromLTRB(
        KeycapSpacing.small,
        KeycapSpacing.tight,
        KeycapSpacing.small,
        KeycapSpacing.medium,
      ),
      // Where the card goes: a hollow of its size.
      slotBuilder: (context) => KeycapWell(
        radius: BorderRadius.circular(theme.radius(RawCorner.small)),
        child: const SizedBox.expand(),
      ),
      columnBuilder: (context, column, cards) =>
          _Column(details: column, child: cards),
      itemBuilder: (context, item, details) =>
          _card(context, details, itemBuilder(context, item)),
    );
  }

  // A cap as wide as the column. Held, it is off its switch: its shadow falls
  // farther away.
  Widget _card(
    BuildContext context,
    RawBoardItemDetails details,
    Widget child,
  ) {
    final theme = KeycapTheme.of(context);
    final c = theme.colors;
    final states = details.states;
    final held = details.isDragged;
    final layered = RawStyleOf([style, theme.boardStyle], states);
    final strength = keycapStrengthOf(theme, layered);
    var face = layered.on(
      keycapKeyDecoration(
        theme,
        KeycapKind.alpha,
        {...states}..remove(WidgetState.pressed),
        strength: strength,
      ),
      theme.shapeScheme.corners,
    );
    if (layered.depth case final deep?) face = face.copyWith(depth: deep);
    if (held) {
      face = face.copyWith(
        shadows: [
          BoxShadow(
            color: c.shadow.withValues(
              alpha: c.brightness == Brightness.light ? .3 : .7,
            ),
            blurRadius: 14,
            offset: const Offset(0, 9),
          ),
        ],
      );
    } else if (layered.shadows case final cast?) {
      face = face.copyWith(shadows: cast);
    }
    return AnimatedKeycapCap(
      decoration: face,
      walls: keycapWalls(theme, 40, strength),
      seated: false,
      child: Padding(
        padding:
            layered.padding(Directionality.of(context)) ??
            const EdgeInsets.symmetric(
              horizontal: KeycapSpacing.medium,
              vertical: 10,
            ),
        child: SizedBox(
          width: double.infinity,
          child: DefaultTextStyle(
            style: theme.textTheme.body
                .merge(layered.textStyle)
                .copyWith(color: face.legend),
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
        DiagnosticsProperty<KeycapStyle>('style', style, defaultValue: null),
      );
  }
}

// A well of the board: its name and count, and the caps. Where a card would come in,
// the floor is lit.
class _Column extends StatelessWidget {
  const _Column({required this.details, required this.child});

  final RawBoardColumnDetails<Object> details;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final theme = KeycapTheme.of(context);
    final c = theme.colors;
    final column = details.column;
    return KeycapWell(
      child: KeycapLit(
        lit: details.isTarget,
        light: KeycapLight.floor,
        color: c.accent.top,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            ConstrainedBox(
              constraints: const BoxConstraints(minHeight: 48),
              child: Padding(
                padding: const EdgeInsetsDirectional.only(
                  start: KeycapSpacing.regular,
                  end: KeycapSpacing.small,
                  top: KeycapSpacing.tight,
                  bottom: KeycapSpacing.tight,
                ),
                child: Row(
                  spacing: KeycapSpacing.small,
                  children: [
                    Expanded(
                      child: Semantics(
                        header: true,
                        child:
                            column.labelWidget ??
                            Text(
                              column.label,
                              style: theme.textTheme.label.copyWith(
                                color: c.text,
                              ),
                            ),
                      ),
                    ),
                    if (column.labelWidget == null)
                      Text(
                        RawWidgetsLocalizations.of(context)
                            .formatDecimal(details.count),
                        style: theme.textTheme.figure.copyWith(
                          color: c.textMuted,
                        ),
                      ),
                    ?column.trailing,
                  ],
                ),
              ),
            ),
            Expanded(child: child),
          ],
        ),
      ),
    );
  }
}
