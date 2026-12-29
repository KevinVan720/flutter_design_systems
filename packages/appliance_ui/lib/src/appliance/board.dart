/// A board: columns of the app's own cards, moved from one to another.
library;

import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import 'material.dart';
import 'shared/control_light.dart';
import 'shared/corners.dart';
import 'theme.dart';

export 'package:ui_core/ui_core.dart'
    show RawBoardColumn, RawBoardMove, RawBoardPlace;

/// A board: columns of cards that move within a column and from one to another,
/// like the steps of a job. Each column is a bay of drawers under
/// its name and count, each card a drawer front with a pull; the bay a card would go
/// in lights its lamp.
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
/// SizedBox(height: 400, child: ApplianceBoard<String>(columns: const [RawBoardColumn(id: 'todo', label: 'To do', items: ['Order paper']), RawBoardColumn(id: 'done', label: 'Done', items: [])], labelOf: (item) => item, itemBuilder: (context, item) => Text(item), onMove: (move) {}))
/// ```
class ApplianceBoard<T extends Object> extends StatelessWidget {
  /// A board of [columns].
  const ApplianceBoard({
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

  /// This part's style, over [ApplianceThemeData.boardStyle]: `fill`, `foreground`, `edge`,
  /// `side`, `shape`, `borderRadius`, `corners`, `padding` and `textStyle`, for the
  /// drawer fronts.
  final ApplianceStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = ApplianceTheme.of(context);
    final c = theme.colors;
    final drawer = _front(theme, _layers(theme, const {}));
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
      columnSpacing: ApplianceSpacing.medium,
      itemSpacing: ApplianceSpacing.small,
      motion: theme.motion.release,
      itemsPadding: const EdgeInsets.fromLTRB(
        ApplianceSpacing.small,
        ApplianceSpacing.tight,
        ApplianceSpacing.small,
        ApplianceSpacing.medium,
      ),
      // Where a drawer would go: its empty place, a shallow well of its shape in
      // the bay's own material.
      slotBuilder: (context) => ApplianceSurface(
        decoration:
            ApplianceSurfaceDecoration.well(
              c,
              fill: c.brightness == Brightness.light ? c.keyDownTop : c.slot,
              radius: theme.radiusKey,
            ).copyWith(
              corners: drawer.corners,
              borderRadius: drawer.borderRadius,
              shape: drawer.shape,
            ),
        child: const SizedBox.expand(),
      ),
      columnBuilder: (context, column, cards) =>
          _Bay(details: column, child: cards),
      itemBuilder: (context, item, details) =>
          _drawer(context, details, itemBuilder(context, item)),
    );
  }

  RawStyleOf _layers(ApplianceThemeData theme, Set<WidgetState> states) =>
      RawStyleOf([style, theme.boardStyle], states);

  // A drawer front in its style's shape.
  ApplianceSurfaceDecoration _front(
    ApplianceThemeData theme,
    RawStyleOf layered,
  ) => layered.borderOn(
    applianceCornersOn(
      ApplianceSurfaceDecoration.key(theme.colors, radius: theme.radiusKey),
      layered,
    ),
  );

  // A drawer front with its pull. Held it is out of the bay: its shadow falls farther
  // away.
  Widget _drawer(
    BuildContext context,
    RawBoardItemDetails details,
    Widget child,
  ) {
    final theme = ApplianceTheme.of(context);
    final c = theme.colors;
    final states = details.states;
    final layered = _layers(theme, states);
    final ink = layered.foregroundColor ?? c.text;
    var face = _front(theme, layered);
    if (layered.backgroundColor case final fill?) {
      face = face.copyWith(top: fill, bottom: fill);
    }
    if (details.isDragged) {
      face = face.copyWith(
        shadows: [
          BoxShadow(
            color: c.shade.withValues(
              alpha: c.brightness == Brightness.light ? .28 : .6,
            ),
            blurRadius: 18,
            offset: const Offset(0, 10),
          ),
        ],
      );
    }
    return AnimatedApplianceSurface(
      decoration: face.copyWith(
        foreground: ink,
        focus: c.focus.withValues(alpha: applianceControlLight(states)),
      ),
      child: SizedBox(
        width: double.infinity,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding:
                  layered.padding(Directionality.of(context)) ??
                  const EdgeInsets.fromLTRB(
                    ApplianceSpacing.medium,
                    ApplianceSpacing.medium,
                    ApplianceSpacing.medium,
                    ApplianceSpacing.small,
                  ),
              child: DefaultTextStyle(
                style: layered.text(theme.textTheme.body).copyWith(color: ink),
                child: child,
              ),
            ),
            Padding(
              padding: const EdgeInsets.only(bottom: ApplianceSpacing.small),
              child: Center(
                child: SizedBox(
                  width: 44,
                  height: 6,
                  child: AnimatedApplianceSurface(
                    // A groove in the drawer's own material, clear while a
                    // pointer is on the drawer or it is held.
                    decoration: ApplianceSurfaceDecoration.well(
                      c,
                      fill:
                          details.isDragged ||
                              states.contains(WidgetState.hovered)
                          ? c.slot
                          : c.keyDownTop,
                      radius: 3,
                    ),
                    child: const SizedBox.expand(),
                  ),
                ),
              ),
            ),
          ],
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
        DiagnosticsProperty<ApplianceStyle>('style', style, defaultValue: null),
      );
  }
}

// A bay of the board: its lamp, name and count, and the drawers.
class _Bay extends StatelessWidget {
  const _Bay({required this.details, required this.child});

  final RawBoardColumnDetails<Object> details;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final theme = ApplianceTheme.of(context);
    final c = theme.colors;
    final column = details.column;
    return ApplianceSurface(
      decoration: ApplianceSurfaceDecoration.well(
        c,
        fill: c.trough,
        radius: theme.radiusTrough,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 48),
            child: Padding(
              // Over the words of its drawers, from their start to their end; a
              // key at its end has room of its own.
              padding: EdgeInsetsDirectional.only(
                start: ApplianceSpacing.small + ApplianceSpacing.medium,
                end: column.trailing == null
                    ? ApplianceSpacing.small + ApplianceSpacing.medium
                    : ApplianceSpacing.small,
                top: ApplianceSpacing.tight,
                bottom: ApplianceSpacing.tight,
              ),
              child: Row(
                spacing: ApplianceSpacing.small,
                children: [
                  ApplianceLamp(lit: details.isTarget, size: 8),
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
          Expanded(
            // A drawer that scrolls out goes round the bay's corners, inside its
            // edge.
            child: Padding(
              padding: const EdgeInsets.only(bottom: 1),
              child: ClipRRect(
                borderRadius: BorderRadius.vertical(
                  bottom: Radius.circular(math.max(0, theme.radiusTrough - 1)),
                ),
                child: child,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
