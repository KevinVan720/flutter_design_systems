import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../icons/icons.dart';
import '../light/touch.dart';
import '../theme/style.dart';
import '../theme/theme.dart';
import 'common.dart';
import 'row_face.dart';

/// The nodes of an [AuroraTree], which of them are open and which are chosen.
///
/// {@category Containers}
typedef AuroraTreeController<T extends Object> = RawTreeController<T>;

/// Rows inside rows: folders, chapters, the parts of a plan. The one chosen is
/// lit from below.
///
/// The arrow keys go through the rows, and open and close them; a letter goes
/// to the next row that begins with it.
///
/// ```dart
/// AuroraTree<Folder>(
///   controller: folders,
///   labelOf: (folder) => folder.name,
///   iconOf: (folder, {required expanded}) =>
///       const AuroraIcon(AuroraIcons.folder),
///   onActivate: open,
/// )
/// ```
///
/// {@category Containers}
class AuroraTree<T extends Object> extends StatelessWidget {
  /// The tree of [controller]'s nodes, each named by [labelOf].
  const AuroraTree({
    super.key,
    required this.controller,
    required this.labelOf,
    this.iconOf,
    this.onActivate,
    this.semanticLabel,
    this.style,
  });

  /// The nodes.
  final AuroraTreeController<T> controller;

  /// A node's words.
  final String Function(T node) labelOf;

  /// What stands before a node's words.
  final Widget? Function(T node, {required bool expanded})? iconOf;

  /// Called with a node that is opened: by Enter, or a press on one that has
  /// no others in it.
  final ValueChanged<T>? onActivate;

  /// What a screen reader calls the tree.
  final String? semanticLabel;

  /// Its look over [AuroraThemeData.treeStyle]: the rows' face and light, the
  /// words, the icons, the corner, the least height and the cursor.
  final AuroraStyle? style;

  @override
  Widget build(BuildContext context) {
    final layers = [style, AuroraTheme.of(context).treeStyle];
    return RawTree<T>(
      controller: controller,
      labelOf: labelOf,
      onActivate: onActivate,
      semanticLabel: semanticLabel,
      mouseCursor: AuroraPart.cursor(layers),
      rowBuilder: (context, item) =>
          _row(context, AuroraPart(context, layers, item.states), item),
    );
  }

  Widget _row(BuildContext context, AuroraPart part, RawTreeItem<T> item) {
    final c = part.colors;
    final type = part.theme.textTheme;
    final icon = iconOf?.call(item.row.node, expanded: item.expanded);
    final quiet = part.iconInk(item.selected ? c.ink : c.inkMuted);
    // Room for the arrow, which grows with the words.
    final room = math.max(28.0, MediaQuery.textScalerOf(context).scale(15) + 8);
    return Padding(
      padding: const EdgeInsets.only(bottom: 2),
      child: AuroraTouch(
        child: part.surface(
          auroraRowFace(part, selected: item.selected, radius: 11),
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
              child: Row(
                children: [
                  SizedBox(
                    width: room,
                    child: item.hasChildren ? _arrow(item, quiet, room) : null,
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
                        item.selected ? type.bodyStrong : type.body,
                        part.ink(c.ink),
                      ),
                    ),
                  ),
                ],
              ),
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
                child: AuroraIcon(
                  AuroraIcons.chevronEnd,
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
        DiagnosticsProperty<AuroraTreeController<T>>('controller', controller),
      )
      ..add(StringProperty('semanticLabel', semanticLabel, defaultValue: null))
      ..add(
        DiagnosticsProperty<AuroraStyle>('style', style, defaultValue: null),
      );
  }
}
