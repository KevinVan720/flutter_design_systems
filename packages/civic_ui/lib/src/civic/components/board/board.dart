/// A board with cards in columns.
library;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../../parts/content.dart';
import '../../parts/corners.dart';
import '../../parts/focus_frame.dart';
import '../../parts/paint.dart';
import '../../parts/spring.dart';
import '../../theme.dart';

export 'package:ui_core/ui_core.dart'
    show RawBoardColumn, RawBoardMove, RawBoardPlace;

/// Cards in columns that can be dragged within a column and to another.
///
/// The board doesn't change your lists: move the card in [columns] when
/// [onMove] is called, or it goes back. A finger holds a card for a moment to
/// drag it.
///
/// It needs a height, such as from an [Expanded] or a [SizedBox].
///
/// ```dart
/// SizedBox(height: 400, child: CivicBoard<String>(columns: const [RawBoardColumn(id: 'todo', label: 'To do', items: ['Order paper']), RawBoardColumn(id: 'done', label: 'Done', items: [])], labelOf: (item) => item, itemBuilder: (context, item) => Text(item), onMove: (move) {}))
/// ```
class CivicBoard<T extends Object> extends StatelessWidget {
  /// A board with [columns].
  const CivicBoard({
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

  /// The columns, in order.
  final List<RawBoardColumn<T>> columns;

  /// The name of a card, for a screen reader.
  final String Function(T item) labelOf;

  /// Builds the content of a card.
  final Widget Function(BuildContext context, T item) itemBuilder;

  /// Called when a card was moved; null means cards can't be moved.
  final ValueChanged<RawBoardMove<T>>? onMove;

  /// Whether a card can go to a place; anywhere when null.
  final bool Function(RawBoardMove<T> move)? canMove;

  /// The key of a card, different for each; the item itself when null.
  final Object Function(T item)? keyOf;

  /// Called when a card is pressed; null does nothing.
  final ValueChanged<T>? onActivate;

  /// The width of a column when they don't all fit; else they share the width.
  final double columnWidth;

  /// The space around the columns, which scrolls with them.
  final EdgeInsets padding;

  /// The controller for scrolling sideways; null creates one.
  final ScrollController? controller;

  /// The name for a screen reader.
  final String? semanticLabel;

  /// The style of a card, over [CivicThemeData.boardStyle]; its state is
  /// `dragged` while it is moved.
  ///
  /// Doesn't use `minimumSize`, `maximumSize`, `fixedSize` and `iconSize`. Also
  /// uses `depth`.
  final CivicStyle? style;

  @override
  Widget build(BuildContext context) {
    final t = context.civicTheme;
    final shape = t.shapeScheme.corners.border(RawCorner.medium);
    return RawBoard<T>(
      columns: columns,
      labelOf: labelOf,
      onMove: onMove,
      canMove: canMove,
      keyOf: keyOf,
      onActivate: onActivate,
      columnWidth: columnWidth,
      columnSpacing: CivicSpacing.s16,
      itemSpacing: CivicSpacing.s8,
      padding: padding,
      controller: controller,
      semanticLabel: semanticLabel,
      motion: t.motion.panel,
      itemsPadding: const EdgeInsets.fromLTRB(
        CivicSpacing.s8,
        CivicSpacing.s8,
        CivicSpacing.s8,
        CivicSpacing.s12,
      ),
      // A place to fill in: a dashed line, as on a form.
      slotBuilder: (context) => CustomPaint(
        painter: _DashedPlace(
          color: t.action,
          fill: t.action.withValues(alpha: t.isDark ? .18 : .08),
          shape: shape,
          textDirection: Directionality.of(context),
        ),
      ),
      columnBuilder: (context, column, cards) => CivicSpringValue(
        value: column.isTarget ? 1 : 0,
        role: CivicMotionRole.press,
        effects: true,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _Heading(details: column),
            Expanded(child: cards),
          ],
        ),
        // The page's band under a heavy rule, which takes the action's colour
        // over the column a card would go to.
        builder: (context, target, child) => DecoratedBox(
          decoration: BoxDecoration(
            color: t.surface,
            border: Border(
              top: BorderSide(
                color: Color.lerp(t.border, t.action, target.clamp(0.0, 1.0))!,
                width: CivicMetrics.bar,
              ),
            ),
          ),
          child: child,
        ),
      ),
      itemBuilder: (context, item, details) => AnimatedBuilder(
        animation: details.lift,
        builder: (context, child) => _card(
          context,
          details,
          rawReduceMotionOf(context)
              ? (details.isDragged ? 1 : 0)
              : details.lift.value.clamp(0.0, 1.0),
          child!,
        ),
        child: itemBuilder(context, item),
      ),
    );
  }

  // A card stands on a thin edge; held, it stands up on a deeper one.
  Widget _card(
    BuildContext context,
    RawBoardItemDetails details,
    double up,
    Widget child,
  ) {
    final t = context.civicTheme;
    final states = details.states;
    final so = RawStyleOf([style, t.boardStyle], states);
    final shape = civicShape(t, so, RawCorner.medium);
    final face =
        so.backgroundColor ??
        (t.isDark
            ? Color.lerp(t.background, t.textPrimary, .08)!
            : t.background);
    final wash = details.isDragged
        ? 0.0
        : states.contains(WidgetState.pressed)
        ? 1.0
        : states.contains(WidgetState.hovered)
        ? 0.5
        : 0.0;
    final depth = so.depth ?? t.edge.depth;
    return CivicSpringValue(
      value: wash,
      role: CivicMotionRole.press,
      effects: true,
      child: child,
      builder: (context, w, child) => Transform.translate(
        offset: Offset(0, -depth * up),
        child: CivicFocusFrame(
          shown: states.contains(WidgetState.focused),
          shape: shape,
          child: DecoratedBox(
            decoration: RawShapeDecoration(
              color: Color.lerp(face, t.surface, .6 * w.clamp(0.0, 1.0)),
              shape: shape.copyWith(
                side: so.side ?? BorderSide(color: so.sideColor ?? t.rule),
              ),
              shadows: [
                BoxShadow(
                  color: Color.lerp(t.rule, t.border, up)!,
                  offset: Offset(0, 1 + depth * up),
                ),
                ...?so.shadows,
              ],
            ),
            child: SizedBox(
              width: double.infinity,
              child: Padding(
                padding:
                    so.padding(Directionality.of(context)) ??
                    const EdgeInsets.all(CivicSpacing.s12),
                child: DefaultTextStyle.merge(
                  style: context.civicText.body
                      .merge(so.textStyle)
                      .copyWith(color: so.foregroundColor ?? t.textPrimary),
                  child: child!,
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
      ..add(DoubleProperty('columnWidth', columnWidth, defaultValue: 272.0))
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
        DiagnosticsProperty<CivicStyle>('style', style, defaultValue: null),
      );
  }
}

// A column's name and how many cards are in it, and the app's own at its end.
class _Heading extends StatelessWidget {
  const _Heading({required this.details});

  final RawBoardColumnDetails<Object> details;

  @override
  Widget build(BuildContext context) {
    final t = context.civicTheme;
    final text = context.civicText;
    final column = details.column;
    return ConstrainedBox(
      constraints: BoxConstraints(minHeight: t.controlHeight),
      child: Padding(
        padding: const EdgeInsetsDirectional.only(
          start: CivicSpacing.s12,
          end: CivicSpacing.s4,
          top: CivicSpacing.s4,
        ),
        child: Row(
          children: [
            Expanded(
              child: Row(
                spacing: CivicSpacing.s8,
                children: [
                  Flexible(
                    child: Semantics(
                      header: true,
                      child: civicText(
                        column.labelWidget ?? Text(column.label),
                        text.headingS.copyWith(color: t.textPrimary),
                      ),
                    ),
                  ),
                  if (column.labelWidget == null)
                    Text(
                      RawWidgetsLocalizations.of(context)
                          .formatDecimal(details.count),
                      style: text.body.copyWith(color: t.textSecondary),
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

// The place a card would go to.
class _DashedPlace extends CustomPainter {
  const _DashedPlace({
    required this.color,
    required this.fill,
    required this.shape,
    required this.textDirection,
  });

  final Color color, fill;
  final OutlinedBorder shape;
  final TextDirection textDirection;

  @override
  void paint(Canvas canvas, Size size) {
    final outline = shape.getOuterPath(
      (Offset.zero & size).deflate(CivicMetrics.edge / 2),
      textDirection: textDirection,
    );
    final line = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = CivicMetrics.edge;
    canvas.drawPath(outline, Paint()..color = fill);
    for (final part in outline.computeMetrics()) {
      // Whole dashes only, so that the first and the last don't meet.
      final step = part.length / (part.length / 10).ceil();
      for (var at = 0.0; at < part.length - .5; at += step) {
        canvas.drawPath(part.extractPath(at, at + step * .6), line);
      }
    }
  }

  @override
  bool shouldRepaint(_DashedPlace old) =>
      old.color != color ||
      old.fill != fill ||
      old.shape != shape ||
      old.textDirection != textDirection;
}
