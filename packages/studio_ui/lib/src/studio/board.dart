/// A board with columns of cards.
library;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import 'component_themes.dart';
import 'pointer_light.dart';
import 'surface.dart';
import 'theme.dart';

export 'package:ui_core/ui_core.dart'
    show RawBoardColumn, RawBoardMove, RawBoardPlace;

/// A board: columns of cards that a user moves within a column and to another,
/// as the steps of a job. It needs a height, as from an [Expanded].
///
/// The app keeps the lists. [onMove] says where a card was put, and the board
/// shows what [columns] say then. [canMove] can refuse a place.
///
/// A mouse drags a card at once, a finger after a short hold. With the arrow
/// keys, Space picks a card up and puts it down, and Escape puts it back.
///
/// ```dart
/// SizedBox(height: 400, child: StudioBoard<String>(columns: const [RawBoardColumn(id: 'todo', label: 'To do', items: ['Order paper']), RawBoardColumn(id: 'done', label: 'Done', items: [])], labelOf: (item) => item, itemBuilder: (context, item) => Text(item), onMove: (move) {}))
/// ```
class StudioBoard<T extends Object> extends StatelessWidget {
  /// A board with [columns].
  const StudioBoard({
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

  /// The columns, in the reading direction.
  final List<RawBoardColumn<T>> columns;

  /// The name of a card, for a screen reader.
  final String Function(T item) labelOf;

  /// Builds the content of a card.
  final Widget Function(BuildContext context, T item) itemBuilder;

  /// Called with the move the user made; null keeps the cards in their places.
  final ValueChanged<RawBoardMove<T>>? onMove;

  /// Whether a card can go to a place; null allows all.
  final bool Function(RawBoardMove<T> move)? canMove;

  /// A key for each card, unique on the board; null uses the item itself.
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

  /// The style of its cards, over [StudioComponentThemes.board].
  ///
  /// Doesn't use `iconColor`, `minimumSize`, `maximumSize`, `fixedSize`,
  /// `alignment`, `iconSize`, `mouseCursor`, `backgroundBuilder` and
  /// `foregroundBuilder`.
  final StudioStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = StudioTheme.of(context);
    final c = theme.colors;
    final bay = c.recessDecoration.copyWith(radius: theme.radiusPanel);
    final lamp = c.lightInDark;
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
      columnSpacing: StudioSpacing.medium,
      itemSpacing: StudioSpacing.small,
      motion: theme.motion.move,
      // Room for a plate's shadow at the bay's foot.
      itemsPadding: const EdgeInsets.fromLTRB(
        _side,
        StudioSpacing.hair,
        _side,
        StudioSpacing.medium,
      ),
      // The plate's place in the bay, light glowing from its walls.
      slotBuilder: (context) => StudioSurface(
        decoration: StudioDecoration(
          fill: Color.lerp(bay.fill, lamp, 0.22)!,
          fillLow: Color.lerp(bay.fillLow, lamp, 0.3)!,
          depth: StudioDepth.sunk,
          radius: theme.radiusPanel - _side + StudioSpacing.hair,
          recessGlow: lamp.withValues(alpha: 0.8),
        ),
      ),
      columnBuilder: (context, column, cards) => AnimatedStudioSurface(
        motion: theme.motion.lamp,
        decoration: bay.copyWith(
          recessGlow: lamp.withValues(alpha: column.isTarget ? 0.55 : 0),
        ),
        child: RawClipRRect(
          borderRadius: BorderRadius.circular(theme.radiusPanel),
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

  // The room round the plates in their bay.
  static const double _side = StudioSpacing.small;

  // A brushed plate lying in its bay; held, it stands well clear of it.
  Widget _card(
    BuildContext context,
    RawBoardItemDetails details,
    Widget child,
  ) {
    final theme = StudioTheme.of(context);
    final c = theme.colors;
    final states = details.states;
    final so = RawStyleOf([style, theme.components.board], states);
    final held = details.isDragged;
    final ink = so.foregroundColor ?? c.legend;
    final plate = so.on(
      StudioDecoration(
        fill: c.panel,
        fillLow: c.panelLow,
        depth: StudioDepth.raised,
        radius: theme.radiusPanel - _side + StudioSpacing.hair,
        foreground: ink,
        brushed: true,
        travel: states.contains(WidgetState.pressed) && !held ? 0.6 : 0,
        focus: studioEdgeLight(c, states),
        relief: held ? 2 : null,
      ),
    );
    return AnimatedBuilder(
      animation: details.lift,
      builder: (context, child) => Transform.scale(
        scale: rawReduceMotionOf(context)
            ? 1
            : 1 + 0.02 * details.lift.value.clamp(0.0, 1.0),
        child: child,
      ),
      child: AnimatedStudioSurface(
        decoration: plate,
        child: Padding(
          padding:
              so.padding(Directionality.of(context)) ??
              const EdgeInsets.all(StudioSpacing.medium),
          child: SizedBox(
            width: double.infinity,
            child: DefaultTextStyle.merge(
              style: theme.textTheme.body
                  .copyWith(color: ink)
                  .merge(so.textStyle),
              child: StudioGroundScope(
                ground: StudioGround.plate,
                child: child,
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
        DiagnosticsProperty<StudioStyle>('style', style, defaultValue: null),
      );
  }
}

// A bay's name, engraved over it, with the number of cards in it, and the app's
// own at its end.
class _Heading extends StatelessWidget {
  const _Heading({required this.details});

  final RawBoardColumnDetails<Object> details;

  @override
  Widget build(BuildContext context) {
    final theme = StudioTheme.of(context);
    final c = theme.colors;
    final column = details.column;
    return ConstrainedBox(
      constraints: BoxConstraints(minHeight: theme.controlHeight),
      child: Padding(
        // Its name stands over the words of its cards.
        padding: const EdgeInsetsDirectional.fromSTEB(
          StudioBoard._side + StudioSpacing.medium,
          StudioSpacing.tight,
          StudioSpacing.small,
          StudioSpacing.tight,
        ),
        child: Row(
          children: [
            Expanded(
              child: Row(
                spacing: StudioSpacing.small,
                children: [
                  Flexible(
                    child: Semantics(
                      header: true,
                      child: DefaultTextStyle.merge(
                        style: theme.textTheme.label.copyWith(
                          color: c.legend,
                          shadows: theme.legend.shadows(c, c.legend),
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
                        color: c.legendMuted,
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
