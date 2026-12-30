/// A board: columns of the app's own cards, moved from one to another.
library;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../../parts/corners.dart';
import '../../parts/relief.dart';
import '../../parts/windows.dart';
import '../../styled.dart';
import '../../theme.dart';
import '../pressable/pressable.dart';

export 'package:ui_core/ui_core.dart'
    show RawBoardColumn, RawBoardMove, RawBoardPlace;

/// A board: columns of cards that move within a column and from one to another,
/// like the steps of a job. A column is a quiet strip with its name and its
/// count over it; a card comes up as it is held, and a place in the brand's tint
/// opens where it would lie.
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
/// SizedBox(height: 400, child: Fluent2Board<String>(columns: const [RawBoardColumn(id: 'todo', label: 'To do', items: ['Order paper']), RawBoardColumn(id: 'done', label: 'Done', items: [])], labelOf: (item) => item, itemBuilder: (context, item) => Text(item), onMove: (move) {}))
/// ```
class Fluent2Board<T extends Object> extends StatelessWidget {
  /// A board of [columns].
  const Fluent2Board({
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

  /// What a screen reader calls the board.
  final String? semanticLabel;

  /// A card's style, over `components.board`, at each of its states (`dragged`
  /// while it is held).
  /// It reads `fill`, `foreground`, `edge`, `side`, `shape`, `borderRadius`,
  /// `corners`, `padding`, `textStyle`, `depth` and `shadows`.
  final Fluent2Style? style;

  @override
  Widget build(BuildContext context) {
    final t = context.fluent2Theme;
    final c = t.colors;
    final slot = _outline(t, _look(t, const {}));
    return RawBoard<T>(
      columns: columns,
      labelOf: labelOf,
      onMove: onMove,
      canMove: canMove,
      keyOf: keyOf,
      onActivate: onActivate,
      columnWidth: columnWidth,
      columnSpacing: t.spacing.m,
      itemSpacing: t.spacing.s,
      padding: padding,
      controller: controller,
      semanticLabel: semanticLabel,
      motion: RawMotion.timed(
        duration: t.motion.normal,
        curve: t.motion.decelerateMid,
      ),
      itemsPadding: EdgeInsets.fromLTRB(
        t.spacing.s,
        t.spacing.xxs,
        t.spacing.s,
        t.spacing.s,
      ),
      slotBuilder: (context) => DecoratedBox(
        decoration: ShapeDecoration(
          color: c.brandBackground2,
          shape: slot.copyWith(side: BorderSide(color: c.brandStroke2)),
        ),
      ),
      columnBuilder: (context, column, cards) => AnimatedContainer(
        duration: Fluent2Motion.of(context, t.motion.faster),
        curve: t.motion.easyEase,
        decoration: BoxDecoration(
          color: _columnFill(t, target: column.isTarget),
          borderRadius: BorderRadius.circular(t.radiusLarge),
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(t.radiusLarge),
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
          Fluent2Motion.on(context)
              ? details.lift.value.clamp(0.0, 1.0)
              : (details.isDragged ? 1 : 0),
          child!,
        ),
        child: itemBuilder(context, item),
      ),
    );
  }

  Fluent2StyleOf _look(Fluent2ThemeData t, Set<WidgetState> states) =>
      Fluent2StyleOf([style, t.components.board, t.components.card], states);

  // A card's outline, and that of the place that opens for it.
  OutlinedBorder _outline(Fluent2ThemeData t, Fluent2StyleOf look) =>
      look.outline(t, RawCorner.small) ??
      t.shapeScheme.corners.border(RawCorner.small);

  // A card, which comes up over all of them while it is held.
  Widget _card(
    BuildContext context,
    RawBoardItemDetails details,
    double up,
    Widget child,
  ) {
    final t = context.fluent2Theme;
    final c = t.colors;
    final states = details.states;
    final look = _look(t, states);
    final outline = _outline(t, look);
    // Held, it is what it was; the board under it moves.
    final press = details.isDragged ? Fluent2Press.rest : states.press;
    final windows = fluent2OnWindows(t);
    final fill =
        look.backgroundColor ??
        (windows
            ? Color.alphaBlend(
                fluent2WinCardFill(t, press),
                fluent2SolidBackground(t),
              )
            : press.pick(
                c.neutralBackground1,
                c.neutralBackground1Hover,
                c.neutralBackground1Pressed,
              ));
    final rest = windows
        ? const <BoxShadow>[]
        : press == Fluent2Press.hover
        ? t.shadows.shadow8
        : t.shadows.shadow4;
    return Stack(
      fit: StackFit.passthrough,
      children: [
        AnimatedContainer(
          duration: Fluent2Motion.of(context, t.motion.faster),
          curve: t.motion.easyEase,
          width: double.infinity,
          padding: EdgeInsets.all(t.spacing.m),
          decoration: RawShapeDecoration(
            color: fill,
            shape: outline.copyWith(
              side: fluent2Border(
                t,
                look,
                windows
                    ? Fluent2WinColors.of(t).cardStrokeColorDefault
                    : c.transparentStroke,
              ),
            ),
            shadows: fluent2Shadows(
              look,
              BoxShadow.lerpList(rest, t.shadows.shadow16, up),
            ),
          ),
          child: DefaultTextStyle.merge(
            style: t.body1
                .merge(look.textStyle)
                .c(look.foregroundColor ?? c.neutralForeground1),
            child: child,
          ),
        ),
        if (states.contains(WidgetState.focused))
          Positioned.fill(
            child: IgnorePointer(child: Fluent2FocusRing(shape: outline)),
          ),
      ],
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
        DiagnosticsProperty<Fluent2Style>('style', style, defaultValue: null),
      );
  }
}

// A column's fill, a step under its cards; the column a card would go to steps
// once more.
Color _columnFill(Fluent2ThemeData t, {required bool target}) {
  if (fluent2OnWindows(t)) {
    final w = Fluent2WinColors.of(t);
    return target ? w.subtleFillColorTertiary : w.subtleFillColorSecondary;
  }
  return target
      ? t.colors.neutralBackground3Hover
      : t.colors.neutralBackground3;
}

// A column's name and how many cards are in it, and the app's own at its end.
class _Heading extends StatelessWidget {
  const _Heading({required this.details});

  final RawBoardColumnDetails<Object> details;

  @override
  Widget build(BuildContext context) {
    final t = context.fluent2Theme;
    final column = details.column;
    return ConstrainedBox(
      constraints: const BoxConstraints(minHeight: 40),
      child: Padding(
        padding: EdgeInsetsDirectional.only(
          start: t.spacing.s + t.spacing.xs,
          end: t.spacing.xs,
          top: t.spacing.xs,
          bottom: t.spacing.xs,
        ),
        child: Row(
          children: [
            Expanded(
              child: Row(
                spacing: t.spacing.s,
                children: [
                  Flexible(
                    child: Semantics(
                      header: true,
                      child: DefaultTextStyle.merge(
                        style: t.body1Strong.c(t.colors.neutralForeground1),
                        child: column.labelWidget ?? Text(column.label),
                      ),
                    ),
                  ),
                  if (column.labelWidget == null)
                    Text(
                      RawWidgetsLocalizations.of(context)
                          .formatDecimal(details.count),
                      style: t.caption1
                          .figuresIn(t)
                          .c(t.colors.neutralForeground3),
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
