import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../../chrome_metrics.dart';
import '../../parts/face.dart';
import '../../parts/styled.dart';
import '../../theme.dart';
import '../pressable/pressable.dart';
import '../swap/swap.dart';

export 'package:ui_core/ui_core.dart'
    show RawBoardColumn, RawBoardMove, RawBoardPlace;

// How much larger a card is while it is held.
const double _grown = .025;

/// A board: columns of cards that move within a column and from one to
/// another, like the steps of a job.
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
/// FrostedBoard<String>(columns: const [RawBoardColumn(id: 'todo', label: 'To do', items: ['Order paper']), RawBoardColumn(id: 'done', label: 'Done', items: [])], labelOf: (item) => item, itemBuilder: (context, item) => Text(item), onMove: move)
/// ```
class FrostedBoard<T extends Object> extends StatelessWidget {
  /// A board of [columns].
  const FrostedBoard({
    super.key,
    required this.columns,
    required this.labelOf,
    required this.itemBuilder,
    this.onMove,
    this.canMove,
    this.keyOf,
    this.onActivate,
    this.columnWidth = 272,
    this.padding = EdgeInsets.zero,
    this.controller,
    this.semanticLabel,
    this.style,
  });

  /// The columns, from the start of the reading direction.
  final List<RawBoardColumn<T>> columns;

  /// A card's name, for a screen reader's messages.
  final String Function(T item) labelOf;

  /// Builds what is in a card.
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

  /// A card's style, over the theme's `components.board`, at each of its
  /// states (`dragged` while it is held).
  ///
  /// Reads only `fill`, `foreground`, `edge`, `padding`, `borderRadius`,
  /// `shape`, `textStyle`, `depth` and `shadows`.
  final FrostedStyle? style;

  @override
  Widget build(BuildContext context) {
    final t = context.frostedTheme;
    final motion = FrostedMotion.of(context);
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
      motion: RawMotion.timed(duration: t.motion.base, curve: t.motion.curve),
      itemsPadding: const EdgeInsets.fromLTRB(8, 0, 8, 10),
      slotBuilder: (context) => DecoratedBox(
        decoration: BoxDecoration(
          color: t.glass.tint,
          borderRadius: BorderRadius.circular(_corner(t)),
        ),
      ),
      columnBuilder: (context, column, cards) => FrostedGlass(
        material: FrostedMaterial.well,
        radius: BorderRadius.circular(
          t.corner(RawCorner.large, FrostedCorners.r18),
        ),
        overlayColor: column.isTarget ? t.glass.tint : null,
        // In dark its own shade is enough: no line round it.
        ring: t.isDark
            ? t.glass.wellEdge.withValues(alpha: 0)
            : FrostedChromeMetrics.litEdge,
        clipChild: true,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            ConstrainedBox(
              constraints: const BoxConstraints(minHeight: 48),
              child: Padding(
                padding: const EdgeInsetsDirectional.fromSTEB(15, 6, 9, 6),
                child: Row(
                  spacing: FrostedSpacing.s8,
                  children: [
                    Expanded(
                      child: DefaultTextStyle.merge(
                        style: t.textTheme.titleMedium.at(14).semibold.display,
                        child: Row(
                          spacing: FrostedSpacing.s8,
                          children: [
                            Flexible(
                              child: Semantics(
                                header: true,
                                child:
                                    column.column.labelWidget ??
                                    Text(column.column.label),
                              ),
                            ),
                            if (column.column.labelWidget == null)
                              FrostedSwap<int>(
                                value: column.count,
                                builder: (context, count) => Text(
                                  RawWidgetsLocalizations.of(context)
                                      .formatDecimal(count),
                                  style: TextStyle(
                                    color: t.colorScheme.textSecondary,
                                  ).medium.tabular,
                                ),
                              ),
                          ],
                        ),
                      ),
                    ),
                    ?column.column.trailing,
                  ],
                ),
              ),
            ),
            Expanded(child: cards),
          ],
        ),
      ),
      itemBuilder: (context, item, details) => AnimatedBuilder(
        animation: details.lift,
        builder: (context, child) {
          final up = motion.moves
              ? details.lift.value.clamp(0.0, 1.0)
              : details.isDragged
              ? 1.0
              : 0.0;
          return TweenAnimationBuilder(
            tween: ColorTween(end: _pane(t, details.states)),
            duration: motion.fast,
            curve: motion.curve,
            child: child,
            builder: (context, pane, child) => Transform.scale(
              scale: 1 + _grown * up,
              child: _card(context, details, up, pane!, child!),
            ),
          );
        },
        child: itemBuilder(context, item),
      ),
    );
  }

  static double _corner(FrostedThemeData t) =>
      t.corner(RawCorner.medium, FrostedCorners.r14);

  static Color _light(FrostedThemeData t) =>
      t.isDark ? t.colorScheme.textPrimary : t.glass.plane;

  // How much of its own light a card has: under a pointer a little more, under
  // the keyboard less, so that its column shows through.
  static Color _pane(FrostedThemeData t, Set<WidgetState> states) =>
      _light(t).withValues(
        alpha: states.contains(WidgetState.focused)
            ? (t.isDark ? .04 : .4)
            : states.contains(WidgetState.hovered)
            ? (t.isDark ? .115 : .9)
            : (t.isDark ? .07 : .72),
      );

  // A card: a light pane on its column, solid and in a deep shadow while it is
  // held.
  Widget _card(
    BuildContext context,
    RawBoardItemDetails details,
    double up,
    Color pane,
    Widget child,
  ) {
    final t = context.frostedTheme;
    final s = FrostedStyleLayers(style, t.components.board, details.states, t);
    final cut = s.cut(FrostedCorners.medium);
    final corner = FrostedStyleLayers.radiusOf(cut, 0, _corner(t));
    final light = _light(t);
    final solid = t.isDark
        ? Color.alphaBlend(light.withValues(alpha: .16), t.colorScheme.surface)
        : light.withValues(alpha: 1);
    final words = s.resolveTextStyle(
      t.textTheme.titleMedium
          .at(14)
          .line(19)
          .c(s.foreground ?? t.colorScheme.textPrimary),
    );
    return FrostedFocusRing(
      shown: details.states.contains(WidgetState.focused),
      radius: corner,
      shape: cut,
      child: FrostedGlass(
        material: FrostedMaterial.paint,
        radius: BorderRadius.circular(corner),
        shape: cut,
        color: s.fill ?? Color.lerp(pane, solid, up),
        ring:
            s.edge ?? (t.isDark ? t.glass.edge : FrostedChromeMetrics.litEdge),
        shadows: s.lift(
          BoxShadow.lerpList(
                t.isDark ? const [] : t.shadows.raised,
                t.shadows.dialog,
                up,
              ) ??
              const [],
        ),
        padding:
            s.paddingIn(Directionality.of(context)) ??
            const EdgeInsetsDirectional.fromSTEB(
              13,
              12,
              13,
              11,
            ).resolve(Directionality.of(context)),
        child: SizedBox(
          width: double.infinity,
          child: DefaultTextStyle.merge(style: words, child: child),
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
      ..add(ObjectFlagProperty.has('keyOf', keyOf))
      ..add(ObjectFlagProperty.has('onMove', onMove))
      ..add(ObjectFlagProperty.has('canMove', canMove))
      ..add(ObjectFlagProperty.has('onActivate', onActivate))
      ..add(DoubleProperty('columnWidth', columnWidth, defaultValue: 272))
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
        DiagnosticsProperty<FrostedStyle>('style', style, defaultValue: null),
      );
  }
}
