import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../material/dressed.dart';
import '../material/metal.dart';
import '../material/paint.dart';
import '../material/part.dart';
import '../theme/style.dart';
import '../theme/theme.dart';
import 'common.dart';

export 'package:ui_core/ui_core.dart'
    show RawBoardColumn, RawBoardMove, RawBoardPlace;

// Between a tray's edge and its cards, and a card's corner.
const double _inset = 9, _corner = 13;

// A tray's metal edge.
const double _rim = 1.4;

/// A board: columns of cards that move within a column and from one to another,
/// like the steps of a job. Each column is a shallow tray cut in the page, with
/// enamel plates in chrome rims lying in it. The plate held is lit from behind,
/// and where it will lie the tray has a recess of its size.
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
///   child: StreamlineBoard<String>(
///     columns: const [
///       RawBoardColumn(id: 'todo', label: 'To do', items: ['Order paper']),
///       RawBoardColumn(id: 'done', label: 'Done', items: []),
///     ],
///     labelOf: (item) => item,
///     itemBuilder: (context, item) => Text(item),
///     onMove: (move) {},
///   ),
/// )
/// ```
///
/// {@category Lists}
class StreamlineBoard<T extends Object> extends StatelessWidget {
  /// A board of [columns].
  const StreamlineBoard({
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

  /// A card's style over [StreamlineThemeData.boardStyle]: `backgroundColor`
  /// (its enamel), `foregroundColor` and `textStyle` (its words),
  /// `borderRadius`, `padding`, and its own light
  /// ([StreamlineFinishStyle.asStyle], [StreamlineEffects.asStyle]).
  final StreamlineStyle? style;

  @override
  Widget build(BuildContext context) {
    final m = Metal.of(context);
    final onEnamel = streamlineOnEnamel(context);
    final ground = onEnamel ? m.enamel : m.colors.page;
    final look = RawStyleOf([style, m.theme.boardStyle], const {});
    final corner =
        radiusOf(look, Directionality.of(context)) ?? m.corner(_corner);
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
      motion: const RawMotion.spring(dampingRatio: 0.86, stiffness: 520),
      itemsPadding: const EdgeInsets.fromLTRB(_inset, 2, _inset, _inset + 3),
      slotBuilder: (context) => StreamlinePaint(
        painter: _RecessPainter(m, _floorOf(m, ground), corner),
      ),
      columnBuilder: (context, column, cards) => MetalPart(
        states: const {},
        reactive: false,
        on: column.isTarget ? 1 : 0,
        onCurve: Curves.easeOut,
        paint: (c, s, v) {
          final floor = m.seat(
            c,
            rr(Offset.zero & s, m.corner(_corner + _inset)),
            depth: _depth,
            ground: ground,
          );
          // The tray a card would go to is lit from its foot.
          m.pool(c, floor, 0, lamp: v.on);
        },
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _Heading(details: column),
            Expanded(
              // A card that scrolls out goes round the column's corners, inside
              // its metal edge.
              child: Padding(
                padding: const EdgeInsets.only(bottom: _rim),
                child: ClipRRect(
                  borderRadius: BorderRadius.vertical(
                    bottom: Radius.circular(
                      math.max(0, m.corner(_corner + _inset) - _rim),
                    ),
                  ),
                  child: cards,
                ),
              ),
            ),
          ],
        ),
      ),
      itemBuilder: (context, item, details) => dressed(
        context,
        [style, m.theme.boardStyle],
        (context) => _Plate(
          states: details.states,
          held: details.isDragged,
          corner: corner,
          look: RawStyleOf([style, m.theme.boardStyle], details.states),
          child: itemBuilder(context, item),
        ),
        ground: DressedGround.plate,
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
      ..add(ObjectFlagProperty.has('onMove', onMove))
      ..add(ObjectFlagProperty.has('onActivate', onActivate))
      ..add(DoubleProperty('columnWidth', columnWidth, defaultValue: 252.0))
      ..add(StringProperty('semanticLabel', semanticLabel, defaultValue: null))
      ..add(
        DiagnosticsProperty<StreamlineStyle>(
          'style',
          style,
          defaultValue: null,
        ),
      )
      ..add(ObjectFlagProperty.has('labelOf', labelOf))
      ..add(ObjectFlagProperty.has('itemBuilder', itemBuilder))
      ..add(ObjectFlagProperty.has('canMove', canMove))
      ..add(ObjectFlagProperty.has('keyOf', keyOf))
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
      );
  }
}

// How deep a tray is cut, of a seat's own depth.
const double _depth = 0.34;

Color _floorOf(Metal m, Color ground) =>
    darken(ground, (m.night ? 0.45 : 0.3) * _depth);

// The recess a card will lie in.
class _RecessPainter extends CustomPainter {
  _RecessPainter(this.m, this.floor, this.corner);

  final Metal m;
  final Color floor;
  final double corner;

  @override
  void paint(Canvas c, Size s) {
    final r = rr(Offset.zero & s, corner);
    c.rrect(r, Ink(darken(floor, m.night ? 0.3 : 0.12)));
    innerShadowAll(
      c,
      r,
      3,
      Color.fromRGBO(0, 0, 0, m.night ? 0.7 : 0.34),
      dy: 1.6,
    );
  }

  @override
  bool shouldRepaint(_RecessPainter old) =>
      old.m != m || old.floor != floor || old.corner != corner;
}

// A card: an enamel plate in a thin chrome rim.
class _Plate extends StatelessWidget {
  const _Plate({
    required this.states,
    required this.held,
    required this.corner,
    required this.look,
    required this.child,
  });

  final Set<WidgetState> states;
  final bool held;
  final double corner;
  final RawStyleOf look;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final m = Metal.of(context);
    return MetalPart(
      states: states,
      on: held ? 1 : 0,
      onCurve: Curves.easeOut,
      travel: (v) => 1.2 * v.press * (1 - v.on),
      paint: (c, s, v) {
        final r = rr(Offset.zero & s, corner);
        if (v.focus > 0) m.footLamp(c, r, v.focus);
        final face = m.bezel(
          c,
          r,
          2.4,
          shadow: 0.5 + 0.6 * v.on,
          fill: m.enamel,
        );
        c.rrect(
          face,
          vgrad(face.outerRect, [
            lighten(m.enamel, m.night ? 0.03 : 0.25),
            m.enamel,
            darken(m.enamel, 0.04),
          ]),
        );
        if (v.focus > 0) m.rimLamp(c, r, face, v.focus);
        m.flush(c, face, v, lamp: v.on);
      },
      child: Padding(
        padding:
            look.padding(Directionality.of(context)) ??
            const EdgeInsets.all(13),
        child: SizedBox(
          width: double.infinity,
          child: StreamlineSeat(
            child: AppContent.inked(
              context,
              look,
              DefaultTextStyle.merge(
                style: m.theme.textTheme.body,
                child: child,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

// A column's name and how many cards are in it, with the app's own at its end.
class _Heading extends StatelessWidget {
  const _Heading({required this.details});

  final RawBoardColumnDetails<Object> details;

  @override
  Widget build(BuildContext context) {
    final theme = StreamlineTheme.of(context);
    final column = details.column;
    return ConstrainedBox(
      constraints: BoxConstraints(
        minHeight: math.max(48, theme.density.height(48)),
      ),
      child: Padding(
        padding: const EdgeInsetsDirectional.fromSTEB(20, 6, _inset, 4),
        child: Row(
          children: [
            Expanded(
              child: Row(
                children: [
                  Flexible(
                    child: Semantics(
                      header: true,
                      child: DefaultTextStyle.merge(
                        style: theme.textTheme.heading,
                        child: column.labelWidget ?? Text(column.label),
                      ),
                    ),
                  ),
                  if (column.labelWidget == null) ...[
                    const Gap(8),
                    Text(
                      RawWidgetsLocalizations.of(context)
                          .formatDecimal(details.count),
                      style: theme.textTheme.small.copyWith(
                        color: theme.colors.ink,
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
