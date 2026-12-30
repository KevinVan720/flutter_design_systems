import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../icons/icons.dart';
import '../surface/face.dart';
import '../theme/shape.dart';
import '../theme/style.dart';
import '../theme/theme.dart';
import 'common.dart';

/// A list whose rows the user can put in another order: with the handle, with a
/// long press on a row, or with Alt and the arrow keys.
///
/// It doesn't change your list: do that in [onReorder].
///
/// ```dart
/// AntReorderableList<Stop>(
///   items: stops,
///   labelOf: (stop) => stop.name,
///   onReorder: (from, to) =>
///       setState(() => stops.insert(to, stops.removeAt(from))),
/// )
/// ```
///
/// {@category Data}
class AntReorderableList<T extends Object> extends StatelessWidget {
  /// A list of [items].
  const AntReorderableList({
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

  /// The items, in order.
  final List<T> items;

  /// Called to move the item at `from` to `to`. Remove it from your list first,
  /// then insert it at `to`.
  final void Function(int from, int to) onReorder;

  /// The label of an item, for its row and for a screen reader.
  final String Function(T item) labelOf;

  /// Builds the content of a row; the label when null.
  final Widget Function(BuildContext context, T item)? itemBuilder;

  /// The key of an item, different for each; the item itself when null.
  final Object Function(T item)? keyOf;

  /// Whether a long press on a row moves it. Else only the handle does.
  final bool longPressToDrag;

  /// Whether it is as tall as its rows; when false, it fills its parent and
  /// scrolls.
  final bool shrinkWrap;

  /// The controller for scrolling; null creates one.
  final ScrollController? controller;

  /// Its style, over [AntThemeData.reorderableListStyle]. `backgroundColor`,
  /// the border, `borderRadius` and `shadows` are for the row that is moved and
  /// for the handles.
  final AntStyle? style;

  @override
  Widget build(BuildContext context) {
    final layers = [style, AntTheme.of(context).reorderableListStyle];
    final part = AntPart(context, layers, const {});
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
      proxyDecorator: (child, index, animation) => part.surface(
        AntFace(
          fill: c.elevated,
          radius: part.corners.base,
          shadows: AntElevation.floating.shadows(isDark: c.isDark),
        ),
        child: child,
      ),
      itemBuilder: (context, item, reorder) => DecoratedBox(
        decoration: BoxDecoration(
          border: reorder.index == reorder.count - 1
              ? null
              : Border(bottom: BorderSide(color: c.split)),
        ),
        child: ConstrainedBox(
          constraints: BoxConstraints(
            minHeight: part.look.minimumSize?.height ?? 0,
          ),
          child: Padding(
            padding: part.padding(
              EdgeInsetsDirectional.fromSTEB(
                part.metrics.sm,
                part.metrics.xs,
                part.metrics.sm,
                part.metrics.xs,
              ),
            ),
            child: Row(
              // A finger's handle has room behind its grip already.
              spacing: part.isMobile ? 0 : part.metrics.xs,
              children: [
                reorder.buildHandle(
                  (context, states, _) =>
                      _handle(AntPart(context, layers, states)),
                ),
                Expanded(
                  child: DefaultTextStyle(
                    style: part.text(part.type.base, part.ink(c.text)),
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

  Widget _handle(AntPart part) {
    final c = part.colors;
    final active = part.isHovered || part.isPressed;
    final box = part.isMobile ? 32.0 : part.metrics.controlHeightSmall;
    final grip = part.look.iconSize ?? part.type.base.fontSize!;
    final over = math.max(0.0, (box - grip) / 2);
    return AntPressable(
      alignment: AlignmentDirectional.centerStart,
      // The grip begins where the row's room ends, on the line of what stands
      // over the list; its ground runs past that.
      child: Transform.translate(
        offset: Offset(
          Directionality.of(part.context) == TextDirection.ltr ? -over : over,
          0,
        ),
        child: part.surface(
          AntFace(
            fill: c.fillTertiary.withValues(alpha: active ? null : 0),
            radius: part.corners.sm,
          ),
          child: SizedBox.square(
            dimension: box,
            child: Center(
              child: AntIcon(
                AntIcons.holderOutlined,
                size: grip,
                color: part.iconInk(active ? c.text : c.textTertiary),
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
      ..add(IntProperty('items', items.length))
      ..add(DiagnosticsProperty<AntStyle>('style', style, defaultValue: null));
  }
}
