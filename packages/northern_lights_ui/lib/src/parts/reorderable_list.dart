import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../icons/icons.dart';
import '../light/face.dart';
import '../light/surface.dart';
import '../theme/style.dart';
import '../theme/theme.dart';
import 'common.dart';
import 'row_face.dart';

/// A list whose rows can be put in another order: with a handle, with a long
/// press, or with Alt and the arrow keys.
///
/// ```dart
/// AuroraReorderableList<Stop>(
///   items: stops,
///   labelOf: (stop) => stop.name,
///   onReorder: (from, to) =>
///       setState(() => stops.insert(to, stops.removeAt(from))),
/// )
/// ```
///
/// {@category Containers}
class AuroraReorderableList<T extends Object> extends StatelessWidget {
  /// A list of [items], with rows from [itemBuilder] or [labelOf].
  const AuroraReorderableList({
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

  /// The items in their order.
  final List<T> items;

  /// Called to move the item at `from` to `to`, which counts without that item.
  final void Function(int from, int to) onReorder;

  /// The text of an item, for its row and for a screen reader.
  final String Function(T item) labelOf;

  /// Builds what is in a row; null shows the [labelOf] text.
  final Widget Function(BuildContext context, T item)? itemBuilder;

  /// What identifies an item; null takes the item itself.
  final Object Function(T item)? keyOf;

  /// Whether a long press on a row picks it up.
  final bool longPressToDrag;

  /// Whether the list is as high as its rows, and doesn't scroll by itself.
  final bool shrinkWrap;

  /// The scroll controller.
  final ScrollController? controller;

  /// Its style, over [AuroraThemeData.reorderableListStyle]: the background and
  /// the light of the row that is moved, the text, the colour of the handle,
  /// the space inside and the smallest height of a row, and the mouse cursor.
  final AuroraStyle? style;

  @override
  Widget build(BuildContext context) {
    final layers = [style, AuroraTheme.of(context).reorderableListStyle];
    final part = AuroraPart(context, layers, const {});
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
      proxyDecorator: (child, index, animation) => AuroraSurface(
        effects: part.effects,
        face: part.face(
          AuroraFace(
            fill: part.isPlain ? c.chosen : c.float,
            hairline: 0.12,
            radius: 13,
            lift: 10,
            flare: const AuroraFlare(strength: 0.8, width: 0.5, height: 17),
          ),
        ),
        child: child,
      ),
      itemBuilder: (context, item, reorder) => DecoratedBox(
        decoration: BoxDecoration(
          border: reorder.index == reorder.count - 1
              ? null
              : Border(bottom: BorderSide(color: c.rule)),
        ),
        child: ConstrainedBox(
          constraints: BoxConstraints(
            minHeight: part.look.minimumSize?.height ?? 52,
          ),
          child: Padding(
            padding: part.padding(
              const EdgeInsetsDirectional.fromSTEB(10, 6, 2, 6),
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
                      _handle(AuroraPart(context, layers, states)),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _handle(AuroraPart part) {
    final c = part.colors;
    return AuroraPressable(
      child: part.surface(
        // The row it belongs to is what is lit.
        auroraRowFace(part, radius: 10).copyWith(reach: 0),
        rim: false,
        child: SizedBox.square(
          dimension: 34,
          child: Center(
            child: AuroraIcon(
              AuroraIcons.dragHandle,
              size: part.look.iconSize ?? 18,
              applyTextScaling: false,
              color: part.iconInk(part.isOver ? c.ink : c.inkMuted),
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
        DiagnosticsProperty<AuroraStyle>('style', style, defaultValue: null),
      );
  }
}
