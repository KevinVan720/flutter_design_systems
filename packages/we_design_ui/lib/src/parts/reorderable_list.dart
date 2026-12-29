import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../icons/icon_data.dart';
import '../icons/icons.dart';
import '../surface/face.dart';
import '../surface/surface.dart';
import '../theme/style.dart';
import '../theme/theme.dart';
import 'common.dart';
import 'row_face.dart';

/// Rows the reader puts in order: by the handle, by a long press on a row, or
/// with Alt and the arrow keys. The row that is held casts a shadow on the list.
///
/// The rows have no ground of their own: a [WeListGroup] round the list gives
/// them one.
///
/// ```dart
/// WeReorderableList<Stop>(
///   items: stops,
///   labelOf: (stop) => stop.name,
///   onReorder: (from, to) =>
///       setState(() => stops.insert(to, stops.removeAt(from))),
/// )
/// ```
///
/// {@category Containers}
class WeReorderableList<T extends Object> extends StatelessWidget {
  /// [items] in order, each row from [itemBuilder] or its [labelOf].
  const WeReorderableList({
    super.key,
    required this.items,
    required this.onReorder,
    required this.labelOf,
    this.itemBuilder,
    this.keyOf,
    this.longPressToDrag = true,
    this.shrinkWrap = true,
    this.controller,
    this.style,
  });

  /// The rows' items, in order.
  final List<T> items;

  /// Called to move the item at `from` to `to`, counted once it has left.
  final void Function(int from, int to) onReorder;

  /// An item's words, for its row and for a screen reader.
  final String Function(T item) labelOf;

  /// What stands in a row; its [labelOf] when null.
  final Widget Function(BuildContext context, T item)? itemBuilder;

  /// What names an item for good; the item itself when null.
  final Object Function(T item)? keyOf;

  /// Whether a long press anywhere on a row picks it up.
  final bool longPressToDrag;

  /// Whether the list is as tall as its rows; else it fills its place and
  /// scrolls.
  final bool shrinkWrap;

  /// Its scroll position.
  final ScrollController? controller;

  /// Its look over [WeThemeData.reorderableListStyle]: the ground of the
  /// row that is held, the words, the handle's colour, the padding and
  /// the least height of a row, and the cursor.
  final WeStyle? style;

  @override
  Widget build(BuildContext context) {
    final layers = [style, WeTheme.of(context).reorderableListStyle];
    final part = WePart(context, layers, const {});
    final c = part.colors;
    return RawReorderableList<T>(
      items: items,
      onReorder: onReorder,
      labelOf: labelOf,
      keyOf: keyOf,
      longPressToDrag: longPressToDrag,
      shrinkWrap: shrinkWrap,
      controller: controller,
      mouseCursor:
          part.look.mouseCursor ??
          WidgetStateMouseCursor.resolveWith(
            (states) => states.contains(WidgetState.dragged)
                ? SystemMouseCursors.grabbing
                : SystemMouseCursors.grab,
          ),
      proxyDecorator: (child, index, animation) => WeSurface(
        face: part.face(WeFace(fill: c.raised, radius: 0, lift: 1)),
        child: child,
      ),
      itemBuilder: (context, item, reorder) => _lined(
        lined: reorder.index < reorder.count - 1,
        child: ConstrainedBox(
          constraints: BoxConstraints(
            minHeight: part.look.minimumSize?.height ?? part.rowHeight,
          ),
          child: Padding(
            padding: part.padding(
              // The grip itself ends on the edge, not the room round it.
              const EdgeInsetsDirectional.fromSTEB(weSide, 6, 1, 6),
            ),
            child: Row(
              children: [
                Expanded(
                  child: DefaultTextStyle(
                    style: part.text(part.type.body, part.ink(c.ink)),
                    child:
                        itemBuilder?.call(context, item) ?? Text(labelOf(item)),
                  ),
                ),
                const SizedBox(width: 8),
                reorder.buildHandle(
                  (context, states, _) =>
                      _handle(WePart(context, layers, states)),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // A row with the line under it, from the words on.
  static Widget _lined({required bool lined, required Widget child}) => Stack(
    children: [
      child,
      if (lined)
        const PositionedDirectional(
          start: weSide,
          end: 0,
          bottom: 0,
          child: WeHairline(),
        ),
    ],
  );

  Widget _handle(WePart part) {
    final c = part.colors;
    return WePressable(
      child: part.surface(
        weRowFace(part, radius: part.corners.control),
        rim: false,
        child: SizedBox.square(
          dimension: 44,
          child: Center(
            child: WeIcon(
              WeIcons.dragHandle,
              size: part.look.iconSize ?? part.iconSize,
              applyTextScaling: false,
              color: part.iconInk(c.inkFaint),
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
      ..add(IntProperty('items', items.length))
      ..add(
        FlagProperty(
          'longPressToDrag',
          value: longPressToDrag,
          ifFalse: 'by the handle only',
        ),
      )
      ..add(DiagnosticsProperty<WeStyle>('style', style, defaultValue: null));
  }
}
