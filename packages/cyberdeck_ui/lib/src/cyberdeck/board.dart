/// A board: columns of cards that can be moved.
library;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import 'cut.dart';
import 'hud_marks.dart';
import 'label.dart';
import 'theme.dart';
import 'touched.dart';

export 'package:ui_core/ui_core.dart'
    show RawBoardColumn, RawBoardMove, RawBoardPlace;

/// Columns of cards that can be moved within a column and to another, such as the steps of a job.
///
/// You keep the lists: change them in [onMove], or the card goes back. A mouse drags a card at once, a finger after a
/// short hold. With a keyboard, Space picks up a card and puts it down, the arrow keys move it, and Escape puts it
/// back. It needs a height, as from an [Expanded].
///
/// ```dart
/// SizedBox(height: 400, child: CyberdeckBoard<String>(columns: const [RawBoardColumn(id: 'todo', label: 'To do', items: ['Order paper']), RawBoardColumn(id: 'done', label: 'Done', items: [])], labelOf: (item) => item, itemBuilder: (context, item) => Text(item), onMove: (move) {}))
/// ```
class CyberdeckBoard<T extends Object> extends StatelessWidget {
  /// A board of [columns].
  const CyberdeckBoard({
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

  /// The columns with their cards.
  final List<RawBoardColumn<T>> columns;

  /// The name of a card, for a screen reader.
  final String Function(T item) labelOf;

  /// Builds what is on a card.
  final Widget Function(BuildContext context, T item) itemBuilder;

  /// Called with the card, the column and the place it was moved to; null: cards can't be moved.
  final ValueChanged<RawBoardMove<T>>? onMove;

  /// Whether a card may be moved to a place; null allows all.
  final bool Function(RawBoardMove<T> move)? canMove;

  /// What identifies a card; null takes the item itself.
  final Object Function(T item)? keyOf;

  /// Called when a card is pressed; null: a press does nothing.
  final ValueChanged<T>? onActivate;

  /// The width of a column where they don't all fit. Where they do, they share the width of the board.
  final double columnWidth;

  /// The space around the columns. It scrolls with them.
  final EdgeInsets padding;

  /// Scrolls the board sideways. Dispose it yourself.
  final ScrollController? controller;

  /// The name for a screen reader.
  final String? semanticLabel;

  /// The style of the cards, over [CyberdeckThemeData.boardStyle] and [CyberdeckThemeData.cardStyle]. Doesn't use
  /// `minimumSize`, `maximumSize` and `fixedSize`.
  final CyberdeckStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = CyberdeckTheme.of(context);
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
      columnSpacing: CyberdeckSpacing.regular,
      itemSpacing: CyberdeckSpacing.small,
      motion: CyberdeckMotion.of(context).travel,
      itemsPadding: const EdgeInsets.fromLTRB(
        CyberdeckSpacing.small,
        CyberdeckSpacing.small,
        CyberdeckSpacing.small,
        CyberdeckSpacing.medium,
      ),
      slotBuilder: (context) => CustomPaint(
        painter: CyberdeckDashedBevelPainter(
          border: _cutOf(
            theme,
            RawStyleOf([style, theme.boardStyle, theme.cardStyle], const {}),
          ),
          color: _litOf(c),
          strokeWidth: theme.stroke * 1.5,
          direction: Directionality.of(context),
        ),
        child: const SizedBox.expand(),
      ),
      columnBuilder: (context, column, cards) =>
          _Column(details: column, child: cards),
      itemBuilder: (context, item, details) =>
          _card(context, details, itemBuilder(context, item)),
    );
  }

  static OutlinedBorder _cutOf(CyberdeckThemeData theme, RawStyleOf layered) =>
      cyberdeckBorder(
        theme,
        RawCorner.small,
        corners: layered.corners,
        shape: layered.shape,
        borderRadius: layered.borderRadius,
      );

  // A cut block. Held, its line is lit and brackets stand at its corners.
  Widget _card(
    BuildContext context,
    RawBoardItemDetails details,
    Widget child,
  ) {
    final theme = CyberdeckTheme.of(context);
    final c = theme.colors;
    final direction = Directionality.of(context);
    final states = details.states;
    final held = details.isDragged;
    final layered = RawStyleOf([
      style,
      theme.boardStyle,
      theme.cardStyle,
    ], states);
    final (:border, :defaultCut) = cyberdeckCut(
      theme,
      RawCorner.small,
      corners: layered.corners,
      shape: layered.shape,
      borderRadius: layered.borderRadius,
    );
    final ground = layered.backgroundColor ?? c.surface;
    final ink = layered.foregroundColor ?? c.text;
    return CyberdeckPips(
      shown: held || states.contains(WidgetState.focused),
      color: held ? _litOf(c) : c.focusMark,
      border: border,
      spec: CyberdeckPipSpec.cut(defaultCut),
      child: CyberdeckSurface(
        style: layered,
        border: border,
        fill: held
            ? cyberdeckOver(ground, _litOf(c), .12)
            : cyberdeckTouchedFill(c, states, ground),
        edge: held ? _litOf(c) : cyberdeckStateEdge(layered, c.edge),
        width: layered.side?.width ?? theme.stroke,
        foreground: ink,
        builder: (context, ink) => Padding(
          padding:
              layered.padding(direction) ??
              const EdgeInsets.all(CyberdeckSpacing.medium),
          child: SizedBox(
            width: double.infinity,
            child: DefaultTextStyle(
              style: cyberdeckTextOf(
                theme.textTheme.body.copyWith(color: ink),
                layered.textStyle,
              ),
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
        DiagnosticsProperty<CyberdeckStyle>('style', style, defaultValue: null),
      );
  }
}

Color _litOf(CyberdeckColors c) =>
    c.brightness == Brightness.dark ? c.fill : c.fillEdge;

// A channel of the board: its name and count on a rule, and the cards. Where a card
// would come in, the rule is lit.
class _Column extends StatelessWidget {
  const _Column({required this.details, required this.child});

  final RawBoardColumnDetails<Object> details;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final theme = CyberdeckTheme.of(context);
    final c = theme.colors;
    final column = details.column;
    final lit = _litOf(c);
    final border = cyberdeckBorder(theme, RawCorner.medium);
    return DecoratedBox(
      decoration: ShapeDecoration(color: c.well, shape: border),
      child: ClipPath(
        clipper: ShapeBorderClipper(
          shape: border,
          textDirection: Directionality.of(context),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            AnimatedContainer(
              duration: RawMotion.durationOf(CyberdeckMotion.of(context).state),
              constraints: const BoxConstraints(minHeight: 44),
              padding: const EdgeInsetsDirectional.only(
                start: CyberdeckSpacing.regular,
                end: CyberdeckSpacing.small,
                top: CyberdeckSpacing.small,
                bottom: CyberdeckSpacing.small,
              ),
              decoration: BoxDecoration(
                color: lit.withValues(alpha: details.isTarget ? .22 : 0),
                border: Border(
                  bottom: BorderSide(
                    color: details.isTarget ? lit : c.edge,
                    width: theme.stroke * 2,
                  ),
                ),
              ),
              child: Row(
                spacing: CyberdeckSpacing.small,
                children: [
                  Expanded(
                    child: Semantics(
                      header: true,
                      child:
                          column.labelWidget ??
                          Text(
                            cyberdeckLettered(
                              theme,
                              column.label,
                              Localizations.maybeLocaleOf(context),
                            ),
                            semanticsLabel: column.label,
                            style: cyberdeckLabelStyle(
                              context,
                              theme.textTheme.label.copyWith(color: c.text),
                            ),
                          ),
                    ),
                  ),
                  if (column.labelWidget == null)
                    Text(
                      RawWidgetsLocalizations.of(context)
                          .formatDecimal(details.count),
                      style: theme.textTheme.mono.copyWith(color: c.textMuted),
                    ),
                  ?column.trailing,
                ],
              ),
            ),
            Expanded(child: child),
          ],
        ),
      ),
    );
  }
}
