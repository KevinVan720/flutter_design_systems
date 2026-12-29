/// A board: columns of the app's own cards, moved from one to another.
library;

import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import 'component_themes.dart';
import 'frames.dart';
import 'ink.dart';
import 'knobs.dart' show ComicSpace;
import 'parts/corners.dart';
import 'parts/style_guard.dart';
import 'parts/whole_words.dart';
import 'press.dart';
import 'styled.dart';
import 'theme.dart';
import 'parts/geometry.dart';

export 'package:ui_core/ui_core.dart'
    show RawBoardColumn, RawBoardMove, RawBoardPlace;

/// A board: columns of cards that move within a column and from one to another,
/// like the steps of a job. A column is a panel with its name in a caption, and
/// the gutter runs between two; a card picked up comes off the page and leaves a
/// broken outline where it goes.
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
/// SizedBox(height: 400, child: ComicBoard<String>(columns: const [RawBoardColumn(id: 'todo', label: 'To do', items: ['Order paper']), RawBoardColumn(id: 'done', label: 'Done', items: [])], labelOf: (item) => item, itemBuilder: (context, item) => Text(item), onMove: (move) {}))
/// ```
class ComicBoard<T extends Object> extends StatelessWidget {
  /// A board of [columns].
  const ComicBoard({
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

  /// This part's style, over [ComicComponentThemes.boardStyle].
  ///
  /// Reads only `fill`, `foreground`, `edge`, `side`, `shape`,
  /// `borderRadius`, `corners`, `padding` and `textStyle`, for the cards.
  final ComicStyle? style;

  @override
  Widget build(BuildContext context) {
    final t = ComicTheme.of(context);
    final c = t.colors;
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
      columnSpacing: ComicSpace.gap,
      itemSpacing: ComicSpace.near,
      motion: RawMotion.timed(
        duration: t.motion.move,
        curve: t.motion.standard,
      ),
      itemsPadding: const EdgeInsets.fromLTRB(
        ComicSpace.near,
        ComicSpace.tight,
        ComicSpace.near,
        ComicSpace.near,
      ),
      slotBuilder: (context) => CustomPaint(
        painter: _Broken(
          comicPartShape(
            t,
            comicStyleOf([style, t.components.boardStyle], const {}),
            RawCorner.small,
          ),
          c.darkModeLine,
          t.borderWidth(2.5),
          Directionality.of(context),
        ),
        child: const SizedBox.expand(),
      ),
      columnBuilder: (context, column, cards) =>
          _Column(details: column, child: cards),
      itemBuilder: (context, item, details) =>
          _card(context, details, itemBuilder(context, item)),
    );
  }

  // A small panel. Held, it is off the page: its hard print shows under it, as
  // under a carried row.
  Widget _card(
    BuildContext context,
    RawBoardItemDetails details,
    Widget child,
  ) {
    final t = ComicTheme.of(context);
    final c = t.colors;
    final direction = Directionality.of(context);
    final states = details.states;
    final look = comicStyleOf([style, t.components.boardStyle], states);
    final shape = comicPartShape(t, look, RawCorner.small);
    final step = t.print.step(_lift * t.depth, direction);
    return AnimatedBuilder(
      animation: details.lift,
      builder: (context, child) {
        final up = details.lift.value.clamp(0.0, 1.0);
        return CustomPaint(
          painter: _Print(
            shape,
            t.print.plate ?? c.darkModeLine,
            step * (up / 2),
            direction,
          ),
          child: Transform.translate(offset: -step * (up / 2), child: child),
        );
      },
      child: ComicHighlight(
        states: details.isDragged ? const {} : states,
        shape: shape,
        child: DecoratedBox(
          decoration: ShapeDecoration(
            color: look.backgroundColor ?? c.card,
            shape: shape.copyWith(
              side: comicBorderSide(t, look, c.darkModeLine),
            ),
          ),
          child: Padding(
            padding:
                look.padding(direction) ??
                const EdgeInsets.all(ComicSpace.near),
            child: SizedBox(
              width: double.infinity,
              child: DefaultTextStyle.merge(
                style: t.type.body
                    .copyWith(color: look.foregroundColor ?? c.text)
                    .merge(look.textStyle),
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
        DiagnosticsProperty<ComicStyle>('style', style, defaultValue: null),
      );
  }
}

// How deep a held card's print shows.
const double _lift = 7;

// A panel of the board: a caption with the column's name and count, and the cards.
// Where a card would come in, the panel is printed in dots.
class _Column extends StatelessWidget {
  const _Column({required this.details, required this.child});

  final RawBoardColumnDetails<Object> details;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final t = ComicTheme.of(context);
    final c = t.colors;
    final column = details.column;
    final shape = comicPartShape(
      t,
      comicStyleOf([t.components.panelStyle], const {}),
      RawCorner.medium,
    );
    final line = BorderSide(color: c.darkModeLine, width: t.borderWidth(3));
    return DecoratedBox(
      decoration: ShapeDecoration(
        color: c.inset,
        shape: shape.copyWith(side: line),
      ),
      child: CustomPaint(
        painter: details.isTarget
            ? _Dotted(
                shape,
                c.shade,
                t.screen,
                MediaQuery.devicePixelRatioOf(context),
                Directionality.of(context),
              )
            : null,
        child: Padding(
          padding: EdgeInsets.all(line.width),
          // The cards that scroll stay inside the line, round its corners.
          child: ClipPath(
            clipper: ShapeBorderClipper(
              shape: shape,
              textDirection: Directionality.of(context),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                ConstrainedBox(
                  constraints: const BoxConstraints(minHeight: 56),
                  child: Padding(
                    // The count ends where the cards do, a key's sign further out.
                    padding: EdgeInsetsDirectional.fromSTEB(
                      ComicSpace.near,
                      ComicSpace.close,
                      column.trailing != null
                          ? ComicSpace.close
                          : column.labelWidget != null
                          ? ComicSpace.near
                          : ComicSpace.near - ComicSpace.tight,
                      ComicSpace.close,
                    ),
                    child: Row(
                      spacing: ComicSpace.close,
                      children: [
                        Expanded(
                          child: Semantics(
                            header: true,
                            child:
                                column.labelWidget ??
                                Align(
                                  alignment: AlignmentDirectional.centerStart,
                                  child: ComicWholeWords(
                                    child: ComicCaption(
                                      Text(column.label),
                                      free: true,
                                      tone: details.isTarget
                                          ? ComicSpeaker.currentUser
                                          : ComicSpeaker.narrator,
                                    ),
                                  ),
                                ),
                          ),
                        ),
                        if (column.labelWidget == null)
                          // On the panel's own colour, clear of the dots.
                          ColoredBox(
                            color: c.inset,
                            child: Padding(
                              padding: const EdgeInsets.symmetric(
                                horizontal: ComicSpace.tight,
                              ),
                              child: Text(
                                RawWidgetsLocalizations.of(context)
                                    .formatDecimal(details.count),
                                style: t.type.title.tabular,
                              ),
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
        ),
      ),
    );
  }
}

// A held card's print on the page.
class _Print extends CustomPainter {
  const _Print(this.shape, this.color, this.step, this.direction);

  final OutlinedBorder shape;
  final Color color;
  final Offset step;
  final TextDirection direction;

  @override
  void paint(Canvas canvas, Size size) {
    if (step == Offset.zero) return;
    canvas.drawPath(
      shape
          .copyWith(side: BorderSide.none)
          .getOuterPath(
            (Offset.zero & size).shift(step),
            textDirection: direction,
          ),
      comicFillPaint(color),
    );
  }

  @override
  bool? hitTest(Offset position) => false;

  @override
  bool shouldRepaint(_Print old) =>
      old.shape != shape ||
      old.color != color ||
      old.step != step ||
      old.direction != direction;
}

// Printed dots over a panel.
class _Dotted extends CustomPainter {
  const _Dotted(this.shape, this.color, this.screen, this.dpr, this.direction);

  final OutlinedBorder shape;
  final Color color;
  final ComicScreen screen;
  final double dpr;
  final TextDirection direction;

  @override
  void paint(Canvas canvas, Size size) => screen.paintPath(
    canvas,
    shape
        .copyWith(side: BorderSide.none)
        .getOuterPath(
          (Offset.zero & size).deflate(2),
          textDirection: direction,
        ),
    color,
    dpr: dpr,
    pitch: 9,
    radius: 1.6,
  );

  @override
  bool shouldRepaint(_Dotted old) =>
      old.shape != shape ||
      old.color != color ||
      old.screen != screen ||
      old.dpr != dpr ||
      old.direction != direction;
}

// Where a card would lie, as a comic draws what isn't there: a broken line.
class _Broken extends CustomPainter {
  const _Broken(this.shape, this.color, this.width, this.direction);

  final OutlinedBorder? shape;
  final Color color;
  final double width;
  final TextDirection direction;

  static const double _dash = 9;
  static const double _gap = 6;

  @override
  void paint(Canvas canvas, Size size) {
    final box = (Offset.zero & size).deflate(width / 2);
    if (box.isEmpty) return;
    final path = (shape ?? const RoundedRectangleBorder())
        .copyWith(side: BorderSide.none)
        .getOuterPath(box, textDirection: direction);
    final broken = Path();
    for (final line in path.computeMetrics()) {
      // Whole dashes all the way round.
      final count = math.max(1, (line.length / (_dash + _gap)).round());
      final part = line.length / count;
      for (var i = 0; i < count; i++) {
        broken.addPath(
          line.extractPath(i * part, i * part + part * _dash / (_dash + _gap)),
          Offset.zero,
        );
      }
    }
    canvas.drawPath(broken, comicStrokePaint(color, width));
  }

  @override
  bool shouldRepaint(_Broken old) =>
      old.shape != shape ||
      old.color != color ||
      old.width != width ||
      old.direction != direction;
}
