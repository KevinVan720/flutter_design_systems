import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart' show RawBoxDecoration;

import '../surface/face.dart';
import '../surface/surface.dart';
import '../theme/style.dart';
import '../theme/theme.dart';
import 'common.dart';
import 'ground.dart';
import 'page.dart' show weIsPhone;
import 'row_ground.dart';
import 'row_place.dart';
import 'section_header.dart';

/// Rows that belong together, with a thin line between them. A name stands
/// over them and a note under them.
///
/// On a phone they are white from edge to edge of the page; in a wider window,
/// or with [inset], a block with round corners.
///
/// ```dart
/// WeListGroup(
///   header: const Text('Reminders'),
///   footer: const Text('Sent at nine in the morning.'),
///   children: [
///     for (final day in days)
///       WeListTile(title: Text(day.name), onTap: () => choose(day)),
///   ],
/// )
/// ```
///
/// {@category Containers}
class WeListGroup extends StatelessWidget {
  /// A group of [children].
  const WeListGroup({
    super.key,
    required this.children,
    this.header,
    this.footer,
    this.inset,
    this.style,
  });

  /// The rows, from the top.
  final List<Widget> children;

  /// The group's name, over the rows.
  final Widget? header;

  /// A note under the rows.
  final Widget? footer;

  /// Whether it is a block with round corners rather than white from edge to
  /// edge; when null, by the window's width.
  final bool? inset;

  /// Its look over [WeThemeData.listGroupStyle]: the ground, the lines, the
  /// group's corners and the padding round the rows.
  final WeStyle? style;

  @override
  Widget build(BuildContext context) {
    final part = WePart(context, [
      style,
      WeTheme.of(context).listGroupStyle,
    ], const {});
    final head = header;
    final foot = footer;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (head != null)
          Padding(
            padding: const EdgeInsets.fromLTRB(weSide, 0, weSide, 3),
            child: Semantics(
              container: true,
              header: true,
              child: DefaultTextStyle(style: weSectionWords(part), child: head),
            ),
          ),
        WePanel(part: part, inset: inset, children: children),
        if (foot != null)
          Padding(
            padding: const EdgeInsets.fromLTRB(weSide, 8, weSide, 0),
            child: Semantics(
              container: true,
              child: DefaultTextStyle(style: part.type.secondary, child: foot),
            ),
          ),
      ],
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(IntProperty('children', children.length))
      ..add(DiagnosticsProperty<bool>('inset', inset, defaultValue: null))
      ..add(DiagnosticsProperty<WeStyle>('style', style, defaultValue: null));
  }
}

/// A [WeListGroup] for a long list in a [CustomScrollView]: only the rows
/// in view are built.
///
/// ```dart
/// WeSliverListGroup(
///   itemCount: tasks.length,
///   itemBuilder: (context, index) =>
///       WeListTile(title: Text(tasks[index].name)),
/// )
/// ```
///
/// {@category Containers}
class WeSliverListGroup extends StatelessWidget {
  /// A group of [itemCount] rows.
  const WeSliverListGroup({
    super.key,
    required this.itemCount,
    required this.itemBuilder,
    this.findChildIndexCallback,
    this.inset,
    this.style,
  });

  /// How many rows there are.
  final int itemCount;

  /// Builds the row at an index.
  final IndexedWidgetBuilder itemBuilder;

  /// Where the row with a key stands now, so that a row keeps its state when
  /// the list changes round it.
  final int? Function(Key key)? findChildIndexCallback;

  /// Whether it is a block with round corners rather than white from edge to
  /// edge; when null, by the window's width.
  final bool? inset;

  /// Its look over [WeThemeData.listGroupStyle].
  final WeStyle? style;

  @override
  Widget build(BuildContext context) {
    final part = WePart(context, [
      style,
      WeTheme.of(context).listGroupStyle,
    ], const {});
    final find = findChildIndexCallback;
    final look = _lookOf(context, part, inset);
    final rows = SliverList.builder(
      itemCount: itemCount,
      findChildIndexCallback: find == null
          ? null
          : (key) => switch (key) {
              ValueKey<Key>(:final value) => find(value),
              _ => null,
            },
      itemBuilder: (context, index) {
        final row = itemBuilder(context, index);
        final key = row.key;
        final piece = _Piece(
          key: key == null ? null : ValueKey<Key>(key),
          look: look,
          part: part,
          first: index == 0,
          last: index == itemCount - 1,
          child: row,
        );
        return WeGround.card(key: piece.key, child: piece);
      },
    );
    final rim = look.rim;
    final ruled = rim == null
        ? rows
        : DecoratedSliver(
            position: DecorationPosition.foreground,
            decoration: BoxDecoration(
              border: Border.fromBorderSide(rim),
              borderRadius: look.corners,
            ),
            sliver: rows,
          );
    return look.shadows == null
        ? ruled
        : DecoratedSliver(
            decoration: RawBoxDecoration(
              boxShadow: look.shadows,
              borderRadius: look.corners,
            ),
            sliver: ruled,
          );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(IntProperty('itemCount', itemCount))
      ..add(DiagnosticsProperty<bool>('inset', inset, defaultValue: null))
      ..add(DiagnosticsProperty<WeStyle>('style', style, defaultValue: null));
  }
}

// What the rows of a group stand on.
WeRowsLook _lookOf(BuildContext context, WePart part, bool? inset) {
  final c = part.colors;
  // In a row of another group the outer one has the ground.
  final nested = WeRowPlace.maybeOf(context) != null;
  final card = WeGround.isCard(context);
  final block = card || (inset ?? !weIsPhone(context));
  return WeRowsLook(
    fill:
        part.look.backgroundColor ??
        (nested
            ? const Color(0x00000000)
            : card
            ? c.fill
            : c.card),
    line: part.look.sideColor ?? c.line,
    corners: nested
        ? BorderRadius.zero
        : part.look.borderRadius?.resolve(part.direction) ??
              BorderRadius.circular(block ? part.corners.card : 0),
    edge: !nested && !block,
    nested: nested,
    rim: nested ? null : part.look.side,
    shadows: nested ? null : part.look.shadows,
  );
}

// The corners of a row in a group.
BorderRadius _cornersOf(
  WeRowsLook look, {
  required bool first,
  required bool last,
}) => BorderRadius.vertical(
  top: first ? look.corners.topLeft : Radius.zero,
  bottom: last ? look.corners.bottomLeft : Radius.zero,
);

/// [child] with a line over it and one under it, as a group has them that goes
/// from edge to edge. Not exported.
Widget weEdges(WePart part, Widget child) => CustomPaint(
  foregroundPainter: _Lines(
    color: part.look.sideColor ?? part.colors.line,
    over: true,
    under: true,
    inset: 0,
    direction: part.direction,
  ),
  child: child,
);

/// The rows of a group on their ground. Not exported.
class WePanel extends StatelessWidget {
  /// [part]'s ground under [children].
  const WePanel({
    super.key,
    required this.part,
    this.inset,
    this.indent = weSide,
    required this.children,
  });

  /// The part it belongs to.
  final WePart part;

  /// Whether it is a block; when null, by the window's width.
  final bool? inset;

  /// How far in the lines between the rows begin.
  final double indent;

  /// The rows.
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final look = _lookOf(context, part, inset);
    final round = WeRowPlace.of(context);
    return WeRowsGround(
      look: look,
      indent: indent,
      child: Padding(
        padding: part.padding(EdgeInsets.zero),
        child: WeGround.card(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              for (final (i, row) in children.indexed)
                WeRowSpot(
                  key: row.key == null ? null : ValueKey(row.key),
                  child: WeRowPlace(
                    corners: _cornersOf(
                      look,
                      first: i == 0,
                      last: i == children.length - 1,
                    ),
                    apart: round?.apart ?? true,
                    last: i == children.length - 1 && (round?.last ?? true),
                    child: row,
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

// One row of a long list, on its own part of the ground.
class _Piece extends StatelessWidget {
  const _Piece({
    super.key,
    required this.look,
    required this.part,
    required this.first,
    required this.last,
    required this.child,
  });

  final WeRowsLook look;
  final WePart part;
  final bool first;
  final bool last;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final corners = _cornersOf(look, first: first, last: last);
    return WeSurface(
      face: WeFace(fill: look.fill, corners: corners),
      child: CustomPaint(
        foregroundPainter: _Lines(
          color: look.line,
          over: !first || look.edge,
          under: last && look.edge,
          inset: first ? 0 : weSide,
          direction: part.direction,
        ),
        child: WeRowPlace(corners: corners, child: child),
      ),
    );
  }
}

class _Lines extends CustomPainter {
  const _Lines({
    required this.color,
    required this.over,
    required this.under,
    required this.inset,
    required this.direction,
  });

  final Color color;
  final bool over;
  final bool under;
  final double inset;
  final TextDirection direction;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..color = color;
    if (over) {
      final ltr = direction == TextDirection.ltr;
      canvas.drawRect(
        Rect.fromLTRB(
          ltr ? inset : 0,
          0,
          ltr ? size.width : size.width - inset,
          weLine,
        ),
        paint,
      );
    }
    if (under) {
      canvas.drawRect(
        Rect.fromLTRB(0, size.height - weLine, size.width, size.height),
        paint,
      );
    }
  }

  @override
  bool shouldRepaint(_Lines old) =>
      old.color != color ||
      old.over != over ||
      old.under != under ||
      old.inset != inset ||
      old.direction != direction;
}
