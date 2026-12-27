import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../icons/icons.dart';
import '../icons/marks.dart';
import '../surface/face.dart';
import '../surface/surface.dart';
import '../theme/shape.dart';
import '../theme/style.dart';
import '../theme/theme.dart';
import 'common.dart';

/// Rows the reader puts in order: by the handle, by a long press on a row, or
/// with Alt and the arrow keys. The row that is held is lifted off the list.
///
/// ```dart
/// SpectrumReorderableList<Stop>(
///   items: stops,
///   labelOf: (stop) => stop.name,
///   onReorder: (from, to) =>
///       setState(() => stops.insert(to, stops.removeAt(from))),
/// )
/// ```
///
/// {@category Containers}
class SpectrumReorderableList<T extends Object> extends StatelessWidget {
  /// [items] in order, each row from [itemBuilder] or its [labelOf].
  const SpectrumReorderableList({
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

  /// Its look over [SpectrumThemeData.reorderableListStyle]: the face of the
  /// row that is held, the words, the handle's colour, the padding and
  /// the least height of a row, and the cursor.
  final SpectrumStyle? style;

  @override
  Widget build(BuildContext context) {
    final layers = [style, SpectrumTheme.of(context).reorderableListStyle];
    final part = SpectrumPart(context, layers, const {});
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
      proxyDecorator: (child, index, animation) => SpectrumSurface(
        face: part.face(
          SpectrumFace(
            fill: c.layer2,
            radius: part.corners.control,
            elevation: SpectrumElevation.dragged,
          ),
        ),
        child: child,
      ),
      itemBuilder: (context, item, reorder) => DecoratedBox(
        decoration: BoxDecoration(
          border: reorder.index == reorder.count - 1
              ? null
              : Border(bottom: BorderSide(color: c.gray[200])),
        ),
        child: ConstrainedBox(
          constraints: BoxConstraints(
            minHeight: part.look.minimumSize?.height ?? part.px(40),
          ),
          child: Padding(
            padding: part.padding(
              const EdgeInsetsDirectional.fromSTEB(4, 4, 12, 4),
            ),
            child: Row(
              children: [
                reorder.buildHandle(
                  (context, states, _) =>
                      _handle(SpectrumPart(context, layers, states)),
                ),
                const SizedBox(width: 4),
                Expanded(
                  child: DefaultTextStyle(
                    style: part.text(part.type.body.s, part.ink(c.body)),
                    child:
                        itemBuilder?.call(context, item) ?? Text(labelOf(item)),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _handle(SpectrumPart part) {
    final c = part.colors;
    return SpectrumPressable(
      child: part.surface(
        // The row it belongs to is what changes.
        SpectrumFace(
          fill: c.gray[100].withValues(alpha: 0),
          radius: part.corners.control,
        ),
        child: SizedBox.square(
          dimension: part.px(32),
          child: Center(
            child: SpectrumMark(
              SpectrumMarks.dragHandle,
              width: part.look.iconSize ?? part.px(10),
              color: part.iconInk(part.isActive ? c.body : c.subdued),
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
      ..add(
        DiagnosticsProperty<SpectrumStyle>('style', style, defaultValue: null),
      );
  }
}
