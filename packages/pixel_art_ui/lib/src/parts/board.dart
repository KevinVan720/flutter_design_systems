import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../grid/canvas.dart';
import '../grid/grid.dart';
import '../grid/shape.dart';
import '../theme/colors.dart';
import '../theme/materials.dart';
import '../theme/style.dart';
import '../theme/theme.dart';
import 'common.dart';
import 'focus.dart';

export 'package:ui_core/ui_core.dart'
    show RawBoardColumn, RawBoardMove, RawBoardPlace;

/// A board: columns of cards that move within a column and from one to another,
/// like the steps of a job. Each column is a flat plate sunk in the page, with
/// windows lying on it. A card that is held stands higher and goes a few pixels
/// at a time, as a sprite does; where it will lie there is a dotted box of its
/// size.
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
/// SizedBox(
///   height: 400,
///   child: PixelBoard<String>(
///     columns: const [
///       RawBoardColumn(id: 'todo', label: 'To do', items: ['Order paper']),
///       RawBoardColumn(id: 'done', label: 'Done', items: []),
///     ],
///     labelOf: (item) => item,
///     itemBuilder: (context, item) => PixelText(item),
///     onMove: (move) {},
///   ),
/// )
/// ```
///
/// {@category Containers}
class PixelBoard<T extends Object> extends StatelessWidget {
  /// A board of [columns].
  const PixelBoard({
    super.key,
    required this.columns,
    required this.labelOf,
    required this.itemBuilder,
    this.onMove,
    this.canMove,
    this.keyOf,
    this.onActivate,
    this.columnWidth = 252,
    this.padding = EdgeInsets.zero,
    this.controller,
    this.semanticLabel,
    this.style,
  });

  /// The columns, from the start of the reading direction.
  final List<RawBoardColumn<T>> columns;

  /// A card's name, for a screen reader's messages.
  final String Function(T item) labelOf;

  /// Builds what is on a card. Set its words with [PixelText], which keeps them
  /// on the grid.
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

  /// Overrides, over [PixelThemeData.boardStyle], for a card in each state: its
  /// face (`backgroundColor`, or a whole `PixelStyleSlots.ramp`), its frame
  /// (`sideColor`), its words (`foregroundColor`, `textStyle`), its corners
  /// (`corners`), the room inside (`padding`, 5 art pixels of its own) and the
  /// drop under it (`depth`).
  ///
  /// Reads only `backgroundColor`, `foregroundColor`, `sideColor`, `corners`,
  /// `padding`, `textStyle`, `depth` and `slots`.
  final PixelStyle? style;

  // Between a column's edge and its cards, in art pixels, and the pixels a held
  // card goes at a time.
  static const int _inset = 4, _step = 2;

  @override
  Widget build(BuildContext context) {
    final theme = PixelTheme.of(context);
    final c = theme.colors;
    final grid = PixelGrid.of(context);
    final base = PixelStyleOf([style, theme.boardStyle], const {});
    final drop = base.band(base.relief(theme.relief).drop);
    return RawBoard<T>(
      columns: columns,
      labelOf: labelOf,
      onMove: onMove,
      canMove: canMove,
      keyOf: keyOf,
      onActivate: onActivate,
      columnWidth: columnWidth,
      columnSpacing: grid.art(5),
      itemSpacing: grid.art(3),
      padding: padding,
      controller: controller,
      semanticLabel: semanticLabel,
      moveStep: Size.square(grid.art(_step)),
      motion: theme.motion.travel(3),
      itemsPadding: EdgeInsets.fromLTRB(
        grid.art(_inset),
        grid.art(2),
        grid.art(_inset),
        grid.art(_inset),
      ),
      slotBuilder: (context) => PixelPaint(
        painter: (canvas) => _paintSlot(canvas, c, drop),
        child: const SizedBox.expand(),
      ),
      columnBuilder: (context, column, cards) => PixelPaint(
        painter: (canvas) => _paintColumn(canvas, c, isTarget: column.isTarget),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: EdgeInsetsDirectional.fromSTEB(
                grid.art(_inset + 3),
                grid.art(3),
                grid.art(_inset),
                grid.art(1),
              ),
              child: _Heading(column),
            ),
            // A card that scrolls out ends above the column's lower edge.
            Expanded(
              child: Padding(
                padding: EdgeInsets.only(bottom: grid.art(1)),
                child: cards,
              ),
            ),
          ],
        ),
      ),
      itemBuilder: (context, item, details) => _Card(
        look: PixelStyleOf([style, theme.boardStyle], details.states),
        held: details.isDragged,
        drop: drop,
        child: itemBuilder(context, item),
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
      ..add(ObjectFlagProperty.has('onMove', onMove))
      ..add(ObjectFlagProperty.has('canMove', canMove))
      ..add(ObjectFlagProperty.has('keyOf', keyOf))
      ..add(ObjectFlagProperty.has('onActivate', onActivate))
      ..add(DoubleProperty('columnWidth', columnWidth, defaultValue: 252))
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
        DiagnosticsProperty<PixelStyle>('style', style, defaultValue: null),
      );
  }
}

// The name, how many cards the column has, and the app's own button.
class _Heading extends StatelessWidget {
  const _Heading(this.details);

  final RawBoardColumnDetails<Object> details;

  @override
  Widget build(BuildContext context) {
    final theme = PixelTheme.of(context);
    final c = theme.colors;
    final column = details.column;
    return ConstrainedBox(
      constraints: BoxConstraints(minHeight: PixelGrid.of(context).art(16)),
      child: Row(
        children: [
          Expanded(
            child: Row(
              children: [
                Flexible(
                  child: Semantics(
                    header: true,
                    child: pixelLabel(
                      column.labelWidget ?? Text(column.label),
                      style: theme.textTheme.label,
                      color: c.text,
                      maxLines: 2,
                    ),
                  ),
                ),
                if (column.labelWidget == null) ...[
                  const PixelGapX(4),
                  pixelLabel(
                    Text(
                      RawWidgetsLocalizations.of(context)
                          .formatDecimal(details.count),
                    ),
                    style: theme.textTheme.caption,
                    color: c.text,
                  ),
                ],
              ],
            ),
          ),
          ?column.trailing,
        ],
      ),
    );
  }
}

// A window on its drop. Held, it stands two pixels higher; its place in the
// column stays as large.
class _Card extends StatelessWidget {
  const _Card({
    required this.look,
    required this.held,
    required this.drop,
    required this.child,
  });

  final PixelStyleOf look;
  final bool held;
  final int drop;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final theme = PixelTheme.of(context);
    final c = theme.colors;
    final grid = PixelGrid.of(context);
    final u = grid.unit;
    final ramp = look.ramp(c.surface);
    final relief = look.relief(theme.relief);
    final pressed = look.states.contains(WidgetState.pressed) && !held;
    final hovered = look.states.contains(WidgetState.hovered);
    final sink = pressed ? drop : 0;
    final lift = held ? 2 : 0;
    final room =
        look.artPadding(grid, Directionality.of(context)) ??
        pixelRoom(theme, (left: 5, top: 5, right: 5, bottom: 5));
    return PixelFocusMark(
      shown: look.states.contains(WidgetState.focused),
      gap: 0,
      insets: EdgeInsets.only(top: sink.toDouble(), bottom: drop.toDouble()),
      child: PixelPaint(
        minSize: (0, 20 + drop),
        painter: (canvas) => canvas.window(
          colors: c,
          effects: PixelRelief(
            band: relief.band,
            bevels: relief.bevels,
            light: relief.light,
            drop: drop + lift,
          ),
          ramp: ramp,
          edge: look.sideColor,
          corner: look.cornerSteps(PixelCorners.medium, height: canvas.height),
          state: pressed
              ? PixelKeyState.pressed
              : (hovered || held ? PixelKeyState.hover : PixelKeyState.rest),
          lightDepth: 14,
          y: -lift,
          h: canvas.height + lift,
        ),
        child: Padding(
          padding: EdgeInsets.fromLTRB(
            room.left * u,
            (room.top + sink) * u,
            room.right * u,
            (room.bottom + drop - sink) * u,
          ),
          child: Transform.translate(
            offset: Offset(0, -lift * u),
            child: DefaultTextStyle.merge(
              style: look
                  .text(theme.textTheme.body)
                  .copyWith(color: look.words(ramp.onFace)),
              child: IconTheme.merge(
                data: IconThemeData(color: look.words(ramp.onFace)),
                child: child,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

// A plate sunk one pixel in the page: no outline, so that the cards' own stand
// out. The one a card would go to is dithered in the fill colour.
void _paintColumn(PixelCanvas canvas, PixelColors c, {required bool isTarget}) {
  final s = PixelShape.box(canvas.width, canvas.height, PixelCorners.large);
  final (light, shade) = s.bevel(rtl: canvas.rtl);
  canvas.shape(s, _floor(c));
  if (isTarget) {
    canvas.ditherShape(s, Color.lerp(_floor(c), c.fill.face, .22)!, 8);
  }
  canvas
    ..runs(light, Color.lerp(_floor(c), c.shadow, c.isDark ? .7 : .55)!)
    ..runs(shade, Color.lerp(_floor(c), c.surface.light, c.isDark ? .3 : .8)!);
}

Color _floor(PixelColors c) => c.isDark
    ? Color.lerp(c.background, c.surface.face, .3)!
    : Color.lerp(c.background, c.shadow, .3)!;

// The place a held card would go to: a dotted box.
void _paintSlot(PixelCanvas canvas, PixelColors c, int drop) {
  final w = canvas.width, h = canvas.height - drop;
  canvas.dither(1, 1, w - 2, h - 2, c.textFaint, 2);
  for (var x = 0; x < w; x += 3) {
    canvas
      ..rect(x, 0, 2, 1, c.textMuted)
      ..rect(x, h - 1, 2, 1, c.textMuted);
  }
  for (var y = 0; y < h; y += 3) {
    canvas
      ..rect(0, y, 1, 2, c.textMuted)
      ..rect(w - 1, y, 1, 2, c.textMuted);
  }
}
