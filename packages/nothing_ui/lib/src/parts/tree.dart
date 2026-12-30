import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../icons/icons.dart';
import '../theme/style.dart';
import '../theme/theme.dart';
import 'common.dart';
import 'row_face.dart';

/// The rows of a [NothingTree], with those that are open or chosen.
///
/// {@category Containers}
typedef NothingTreeController<T extends Object> = RawTreeController<T>;

/// Rows with other rows inside, such as folders. With a keyboard, the arrow
/// keys move, open and close, and a letter goes to the next row that starts
/// with it.
///
/// ```dart
/// NothingTree<Folder>(
///   controller: folders,
///   labelOf: (folder) => folder.name,
///   iconOf: (folder, {required expanded}) =>
///       const NothingIcon(NothingIcons.folder),
///   onActivate: open,
/// )
/// ```
///
/// {@category Containers}
class NothingTree<T extends Object> extends StatelessWidget {
  /// A tree of what [controller] has, with labels from [labelOf].
  const NothingTree({
    super.key,
    required this.controller,
    required this.labelOf,
    this.iconOf,
    this.onActivate,
    this.semanticLabel,
    this.style,
  });

  /// The rows.
  final NothingTreeController<T> controller;

  /// The label of a row.
  final String Function(T node) labelOf;

  /// Builds what is before the label of a row.
  final Widget? Function(T node, {required bool expanded})? iconOf;

  /// Called when a row is opened with Enter, or when one without rows inside is
  /// pressed.
  final ValueChanged<T>? onActivate;

  /// The name for a screen reader.
  final String? semanticLabel;

  /// Its style, over [NothingThemeData.treeStyle]: the background of the rows,
  /// the text, the icons, the corners, the smallest height and the mouse
  /// cursor.
  final NothingStyle? style;

  @override
  Widget build(BuildContext context) {
    final layers = [style, NothingTheme.of(context).treeStyle];
    return RawTree<T>(
      controller: controller,
      labelOf: labelOf,
      onActivate: onActivate,
      semanticLabel: semanticLabel,
      mouseCursor: NothingPart.cursor(layers),
      rowBuilder: (context, item) =>
          _row(context, NothingPart(context, layers, item.states), item),
    );
  }

  Widget _row(BuildContext context, NothingPart part, RawTreeItem<T> item) {
    final icon = iconOf?.call(item.row.node, expanded: item.expanded);
    // Room for the arrow, which grows with the words.
    final room = math.max(28.0, MediaQuery.textScalerOf(context).scale(15) + 8);
    return Padding(
      padding: const EdgeInsets.only(bottom: 2),
      child: part.surface(
        nothingRowFace(
          part,
          selected: item.selected,
          radius: math.min(11, part.corners.group),
        ),
        rim: false,
        child: ConstrainedBox(
          constraints: BoxConstraints(
            minHeight: part.look.minimumSize?.height ?? part.height,
          ),
          child: Padding(
            padding: EdgeInsetsDirectional.fromSTEB(
              4 + item.row.depth * 20,
              6,
              12,
              6,
            ),
            child: NothingTurn(
              part: part,
              on: item.selected,
              builder: (context, part, on) {
                final c = part.colors;
                final quiet = part.iconInk(on ? c.onMain : part.quietInk);
                return NothingOnFill(
                  fill: on ? part.look.backgroundColor ?? c.main : null,
                  ink: part.look.foregroundColor ?? c.onMain,
                  child: Row(
                    children: [
                      SizedBox(
                        width: room,
                        child: item.hasChildren
                            ? _arrow(item, quiet, room)
                            : null,
                      ),
                      if (icon != null) ...[
                        IconTheme.merge(
                          data: IconThemeData(
                            color: quiet,
                            size: part.look.iconSize ?? 17,
                          ),
                          child: icon,
                        ),
                        const SizedBox(width: 9),
                      ],
                      Expanded(
                        child: Text(
                          labelOf(item.row.node),
                          style: part.text(
                            part.type.body,
                            part.ink(on ? c.onMain : c.ink),
                          ),
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),
          ),
        ),
      ),
    );
  }

  // Points to the reading end, and down once its row is open.
  Widget _arrow(RawTreeItem<T> item, Color color, double room) =>
      GestureDetector(
        behavior: HitTestBehavior.opaque,
        excludeFromSemantics: true,
        onTap: item.toggle,
        child: SizedBox.square(
          dimension: room,
          child: Builder(
            builder: (context) => AnimatedRotation(
              turns: !item.expanded
                  ? 0
                  : Directionality.of(context) == TextDirection.rtl
                  ? -0.25
                  : 0.25,
              duration: rawReduceMotionOf(context)
                  ? Duration.zero
                  : const Duration(milliseconds: 160),
              child: Center(
                child: NothingIcon(
                  NothingIcons.chevronEnd,
                  size: 15,
                  color: color,
                ),
              ),
            ),
          ),
        ),
      );

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(
        DiagnosticsProperty<NothingTreeController<T>>('controller', controller),
      )
      ..add(StringProperty('semanticLabel', semanticLabel, defaultValue: null))
      ..add(
        DiagnosticsProperty<NothingStyle>('style', style, defaultValue: null),
      );
  }
}
