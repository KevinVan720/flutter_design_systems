import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../icons/icons.dart';
import '../face/face.dart';
import '../face/surface.dart';
import '../theme/style.dart';
import '../theme/theme.dart';
import 'common.dart';
import 'row_face.dart';

/// Rows the reader puts in order: by the handle, by a long press on a row, or
/// with Alt and the arrow keys. The row that is held lies over the others.
///
/// ```dart
/// HyperReorderableList<Stop>(
///   items: stops,
///   labelOf: (stop) => stop.name,
///   onReorder: (from, to) =>
///       setState(() => stops.insert(to, stops.removeAt(from))),
/// )
/// ```
///
/// {@category Containers}
class HyperReorderableList<T extends Object> extends StatelessWidget {
  /// [items] in order, each row from [itemBuilder] or its [labelOf].
  const HyperReorderableList({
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

  /// Its look over [HyperThemeData.reorderableListStyle]: the levers, the face
  /// of the row that is held, the words, the handle's colour, the padding and
  /// the least height of a row, and the cursor.
  final HyperStyle? style;

  @override
  Widget build(BuildContext context) {
    final layers = [style, HyperTheme.of(context).reorderableListStyle];
    final part = HyperPart(context, layers, const {});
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
      proxyDecorator: (child, index, animation) => HyperSurface(
        feel: part.feel,
        face: part.face(
          HyperFace(
            fill: c.menu,
            material: HyperMaterial.glass,
            radius: 16,
            lift: HyperLift.low,
          ),
        ),
        child: child,
      ),
      itemBuilder: (context, item, reorder) => ConstrainedBox(
        constraints: BoxConstraints(
          minHeight: part.look.minimumSize?.height ?? part.height(56),
        ),
        child: Padding(
          padding: part.padding(
            const EdgeInsetsDirectional.fromSTEB(16, 6, 8, 6),
          ),
          child: Row(
            children: [
              Expanded(
                child: DefaultTextStyle(
                  style: part.text(
                    part.theme.textTheme.bodyStrong,
                    part.ink(c.ink),
                  ),
                  child:
                      itemBuilder?.call(context, item) ?? Text(labelOf(item)),
                ),
              ),
              const SizedBox(width: 8),
              reorder.buildHandle(
                (context, states, _) =>
                    _handle(HyperPart(context, layers, states)),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _handle(HyperPart part) {
    final c = part.colors;
    return HyperPressable(
      child: part.surface(
        hyperRowFace(part, radius: 12).copyWith(lineGap: -2),
        rim: false,
        child: SizedBox.square(
          dimension: 40,
          child: Center(
            child: HyperIcon(
              HyperIcons.dragHandle,
              size: part.look.iconSize ?? 20,
              applyTextScaling: false,
              color: part.iconInk(part.isOver ? c.inkMuted : c.mark),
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
        DiagnosticsProperty<HyperStyle>('style', style, defaultValue: null),
      );
  }
}
