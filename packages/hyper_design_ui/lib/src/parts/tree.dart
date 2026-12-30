import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../icons/icons.dart';
import '../face/touch.dart';
import '../theme/style.dart';
import '../theme/theme.dart';
import 'common.dart';
import 'row_face.dart';

/// The rows of a [HyperTree], with those that are open or chosen.
///
/// {@category Containers}
typedef HyperTreeController<T extends Object> = RawTreeController<T>;

/// Rows with other rows inside, such as folders. With a keyboard, the arrow
/// keys move, open and close, and a letter goes to the next row that starts
/// with it.
///
/// ```dart
/// HyperTree<Folder>(
///   controller: folders,
///   labelOf: (folder) => folder.name,
///   iconOf: (folder, {required expanded}) =>
///       const HyperIcon(HyperIcons.folder),
///   onActivate: open,
/// )
/// ```
///
/// {@category Containers}
class HyperTree<T extends Object> extends StatelessWidget {
  /// A tree of what [controller] has, with labels from [labelOf].
  const HyperTree({
    super.key,
    required this.controller,
    required this.labelOf,
    this.iconOf,
    this.onActivate,
    this.semanticLabel,
    this.style,
  });

  /// The rows.
  final HyperTreeController<T> controller;

  /// The label of a row.
  final String Function(T node) labelOf;

  /// Builds what is before the label of a row.
  final Widget? Function(T node, {required bool expanded})? iconOf;

  /// Called when a row is opened with Enter, or when one without rows inside is
  /// pressed.
  final ValueChanged<T>? onActivate;

  /// The name for a screen reader.
  final String? semanticLabel;

  /// Its style, over [HyperThemeData.treeStyle]: the background of the rows,
  /// the text, the icons, the corners, the smallest height and the mouse
  /// cursor.
  final HyperStyle? style;

  @override
  Widget build(BuildContext context) {
    final layers = [style, HyperTheme.of(context).treeStyle];
    return RawTree<T>(
      controller: controller,
      labelOf: labelOf,
      onActivate: onActivate,
      semanticLabel: semanticLabel,
      mouseCursor: HyperPart.cursor(layers),
      rowBuilder: (context, item) =>
          _row(HyperPart(context, layers, item.states), item),
    );
  }

  Widget _row(HyperPart part, RawTreeItem<T> item) {
    final c = part.colors;
    final type = part.theme.textTheme;
    final icon = iconOf?.call(item.row.node, expanded: item.expanded);
    final quiet = part.iconInk(c.inkMuted);
    return Padding(
      padding: const EdgeInsets.only(bottom: 2),
      child: HyperTouch(
        child: part.surface(
          hyperRowFace(part, selected: item.selected, radius: 14),
          rim: false,
          hoverBy: hyperRowHover,
          child: ConstrainedBox(
            constraints: BoxConstraints(
              minHeight: part.look.minimumSize?.height ?? part.height(48),
            ),
            child: Padding(
              padding: EdgeInsetsDirectional.fromSTEB(
                6 + item.row.depth * 22,
                6,
                12,
                6,
              ),
              child: Row(
                children: [
                  SizedBox(
                    width: 28,
                    child: item.hasChildren ? _arrow(item, quiet) : null,
                  ),
                  if (icon != null) ...[
                    IconTheme.merge(
                      data: IconThemeData(
                        color: quiet,
                        size: part.look.iconSize ?? 22,
                      ),
                      child: icon,
                    ),
                    const SizedBox(width: 12),
                  ],
                  Expanded(
                    child: Text(
                      labelOf(item.row.node),
                      style: part.text(type.bodyStrong, part.ink(c.ink)),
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
  Widget _arrow(RawTreeItem<T> item, Color color) => GestureDetector(
    behavior: HitTestBehavior.opaque,
    excludeFromSemantics: true,
    onTap: item.toggle,
    child: SizedBox.square(
      dimension: 28,
      child: Builder(
        builder: (context) => AnimatedRotation(
          turns: !item.expanded
              ? 0
              : Directionality.of(context) == TextDirection.rtl
              ? -0.25
              : 0.25,
          duration: rawReduceMotionOf(context)
              ? Duration.zero
              : const Duration(milliseconds: 200),
          child: Center(
            child: HyperIcon(
              HyperIcons.chevronEnd,
              size: 16,
              color: color,
              applyTextScaling: false,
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
        DiagnosticsProperty<HyperTreeController<T>>('controller', controller),
      )
      ..add(StringProperty('semanticLabel', semanticLabel, defaultValue: null))
      ..add(
        DiagnosticsProperty<HyperStyle>('style', style, defaultValue: null),
      );
  }
}
