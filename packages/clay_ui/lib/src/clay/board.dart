/// A board: trays with the app's own cards in them, moved from one to another.
library;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import 'fonts.dart';
import 'shared/corners.dart';
import 'shared/mound.dart';
import 'surface.dart';
import 'theme.dart';

export 'package:ui_core/ui_core.dart'
    show RawBoardColumn, RawBoardMove, RawBoardPlace;

// The room between a tray's side and its cards.
const double _side = ClaySpacing.small;

/// A board: columns of cards that move within a column and from one to another,
/// like the steps of a job. Each column is a tray pressed into the page; a card
/// is a piece of clay that comes up off its tray while it is held, and leaves a
/// dent where it will lie.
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
/// SizedBox(height: 400, child: ClayBoard<String>(columns: const [RawBoardColumn(id: 'todo', label: 'To do', items: ['Order paper']), RawBoardColumn(id: 'done', label: 'Done', items: [])], labelOf: (item) => item, itemBuilder: (context, item) => Text(item), onMove: (move) {}))
/// ```
class ClayBoard<T extends Object> extends StatelessWidget {
  /// A board of [columns].
  const ClayBoard({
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
  /// the board's width. Four of its own width fit a page.
  final double columnWidth;

  /// The space round the columns, which scrolls with them.
  final EdgeInsets padding;

  /// Scrolls the board sideways. Yours to dispose.
  final ScrollController? controller;

  /// What a screen reader calls the board.
  final String? semanticLabel;

  /// A card's own style, over [ClayThemeData.boardStyle], at each of its states
  /// (`dragged` while it is held).
  ///
  /// Reads only `fill`, `foreground`, `side`, `shape`, `borderRadius`,
  /// `corners`, `padding`, `textStyle`, `depth` and `shadows`.
  final ClayStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = ClayTheme.of(context);
    final c = theme.colors;
    final tray = ClaySurfaceDecoration.well(
      c,
      radius: theme.shapeScheme.corners.large,
    );
    final corner = clayNestedIn(
      ClaySurfaceDecoration.raised(c),
      tray,
      const EdgeInsets.all(_side),
    ).radius;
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
      motion: theme.motion.lift,
      itemsPadding: const EdgeInsets.fromLTRB(
        _side,
        ClaySpacing.hairline,
        _side,
        ClaySpacing.medium,
      ),
      slotBuilder: (context) => ClaySurface(
        decoration: clayMound(
          c,
          const {WidgetState.pressed},
          radius: corner,
          ground: c.well,
        ),
      ),
      columnBuilder: (context, column, cards) => AnimatedClaySurface(
        // The tray a card would drop in takes a little of the accent.
        decoration: column.isTarget
            ? tray.copyWith(
                color: Color.lerp(c.well, c.accent, 0.08),
                shadeOpacity: tray.shadeOpacity * 1.4,
              )
            : tray,
        child: ClayCornerClip(
          radius: tray.radius,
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
          RawMotionPolicy.of(context).reduceMotion
              ? (details.isDragged ? 1 : 0)
              : details.lift.value.clamp(0.0, 1.0),
          corner,
          child!,
        ),
        child: itemBuilder(context, item),
      ),
    );
  }

  // A card: a piece of clay in its tray, floating well over it while it is held.
  Widget _card(
    BuildContext context,
    RawBoardItemDetails details,
    double up,
    double corner,
    Widget child,
  ) {
    final theme = ClayTheme.of(context);
    final c = theme.colors;
    final states = details.states;
    final layered = RawStyleOf([style, theme.boardStyle], states);
    final fill = layered.backgroundColor ?? c.clay;
    final lying = ClaySurfaceDecoration.raised(c, color: fill, radius: corner);
    final face = clayStyledDecoration(
      ClaySurfaceDecoration.lerp(lying, lying.copyWith(elevation: 2.2), up),
      theme,
      layered,
      RawCorner.medium,
      own: corner,
    );
    return Transform.scale(
      scale: 1 + 0.03 * up,
      child: AnimatedClaySurface(
        decoration: face.copyWith(
          press: states.contains(WidgetState.pressed) && !details.isDragged
              ? 0.6
              : 0,
          lift: states.contains(WidgetState.hovered) ? 0.6 : 0,
          focus: states.contains(WidgetState.focused) ? 1 : 0,
          focusColor: c.focus,
        ),
        child: Padding(
          padding:
              layered.padding(Directionality.of(context)) ??
              const EdgeInsets.all(ClaySpacing.medium),
          child: SizedBox(
            width: double.infinity,
            child: DefaultTextStyle.merge(
              style: theme.textTheme.label
                  .copyWith(color: layered.foregroundColor ?? c.onColor(fill))
                  .merge(layered.textStyle),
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
      ..add(DoubleProperty('columnWidth', columnWidth, defaultValue: 248.0))
      ..add(StringProperty('semanticLabel', semanticLabel, defaultValue: null))
      ..add(DiagnosticsProperty<ClayStyle>('style', style, defaultValue: null));
  }
}

// A tray's name and how many cards lie in it, and the app's own at its end.
class _Heading extends StatelessWidget {
  const _Heading({required this.details});

  final RawBoardColumnDetails<Object> details;

  @override
  Widget build(BuildContext context) {
    final theme = ClayTheme.of(context);
    final c = theme.colors;
    final column = details.column;
    return ConstrainedBox(
      constraints: const BoxConstraints(minHeight: 48),
      child: Padding(
        padding: const EdgeInsetsDirectional.fromSTEB(
          ClaySpacing.regular,
          ClaySpacing.tight,
          ClaySpacing.small,
          ClaySpacing.tight,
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
                        style: theme.textTheme.label.copyWith(
                          color: c.text,
                          fontWeight: FontWeight.w600,
                          fontVariations: clayWeight(FontWeight.w600),
                        ),
                        child: column.labelWidget ?? Text(column.label),
                      ),
                    ),
                  ),
                  if (column.labelWidget == null) ...[
                    const SizedBox(width: ClaySpacing.small),
                    Text(
                      RawWidgetsLocalizations.of(context)
                          .formatDecimal(details.count),
                      style: theme.textTheme.secondary.copyWith(
                        fontFeatures: const [FontFeature.tabularFigures()],
                      ),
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
