import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../icons/icons.dart';
import '../icons/marks.dart';
import '../surface/face.dart';
import '../theme/style.dart';
import '../theme/theme.dart';
import 'common.dart';
import 'table.dart';

/// The items of a [SpectrumTree], and which of them are open and selected.
///
/// {@category Data}
typedef SpectrumTreeController<T extends Object> = RawTreeController<T>;

/// A list of items inside items, such as folders and files, which can be opened
/// and closed.
///
/// ```dart
/// SpectrumTree<Folder>(
///   controller: folders,
///   labelOf: (folder) => folder.name,
///   iconOf: (folder, {required expanded}) =>
///       const SpectrumIcon(SpectrumIcons.folder),
/// )
/// ```
///
/// {@category Data}
class SpectrumTree<T extends Object> extends StatelessWidget {
  /// A tree of the items in [controller].
  const SpectrumTree({
    super.key,
    required this.controller,
    required this.labelOf,
    this.iconOf,
    this.onActivate,
    this.semanticLabel,
    this.style,
  });

  /// The items, and which of them are open and selected.
  final SpectrumTreeController<T> controller;

  /// The label of an item.
  final String Function(T node) labelOf;

  /// The icon of an item; null for none.
  final Widget? Function(T node, {required bool expanded})? iconOf;

  /// Called when an item without items inside it is pressed, and for any item
  /// with Enter. When null, Enter opens and closes an item.
  final ValueChanged<T>? onActivate;

  /// The name for a screen reader.
  final String? semanticLabel;

  /// The style of the rows, over [SpectrumThemeData.treeStyle].
  ///
  /// Doesn't use `padding`.
  final SpectrumStyle? style;

  @override
  Widget build(BuildContext context) {
    final layers = [style, SpectrumTheme.of(context).treeStyle];
    return RawTree<T>(
      controller: controller,
      labelOf: labelOf,
      onActivate: onActivate,
      semanticLabel: semanticLabel,
      mouseCursor: SpectrumPart.cursor(layers),
      rowBuilder: (context, item) => _row(
        SpectrumPart(context, layers, {
          ...item.states,
          if (item.selected) WidgetState.selected,
        }),
        item,
      ),
    );
  }

  Widget _row(SpectrumPart part, RawTreeItem<T> item) {
    final c = part.colors;
    final icon = iconOf?.call(item.row.node, expanded: item.expanded);
    final ink = part.ink(
      part.isSelected || part.isDisabled
          ? part.inkOwn
          : part.isActive
          ? c.body
          : c.subdued,
    );
    return part.surface(
      SpectrumFace(
        fill: spectrumRowFill(part),
        radius: part.corners.box,
        focusGap: -2,
      ),
      sinks: false,
      fades: false,
      child: ConstrainedBox(
        constraints: BoxConstraints(
          minHeight: part.look.minimumSize?.height ?? part.px(40),
        ),
        child: Padding(
          padding: EdgeInsetsDirectional.fromSTEB(
            part.px(4 + item.row.depth * 16),
            6,
            part.px(12),
            6,
          ),
          child: SpectrumWords(
            style: part.text(part.words, ink),
            icon: part.iconInk(ink),
            iconSize: part.look.iconSize ?? part.line,
            child: Row(
              children: [
                SizedBox(
                  width: part.px(40),
                  child: item.hasChildren
                      ? _arrow(part, item, part.iconInk(ink))
                      : null,
                ),
                if (icon != null) ...[icon, SizedBox(width: part.gap)],
                Expanded(child: Text(labelOf(item.row.node))),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // Points to the reading end, and down once its row is open.
  Widget _arrow(SpectrumPart part, RawTreeItem<T> item, Color color) {
    final ltr = part.direction == TextDirection.ltr;
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      excludeFromSemantics: true,
      onTap: item.toggle,
      child: Center(
        child: Builder(
          builder: (context) => TweenAnimationBuilder<double>(
            tween: Tween(end: item.expanded ? 1 : 0),
            duration: rawReduceMotionOf(context)
                ? Duration.zero
                : const Duration(milliseconds: 150),
            builder: (context, open, mark) => Transform.rotate(
              angle: ltr ? open * math.pi / 2 : math.pi - open * math.pi / 2,
              child: mark,
            ),
            child: SpectrumMark(
              SpectrumMarks.chevron100,
              width: part.px(10),
              color: color,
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
      ..add(ObjectFlagProperty<ValueChanged<T>>.has('onActivate', onActivate))
      ..add(StringProperty('semanticLabel', semanticLabel, defaultValue: null))
      ..add(
        DiagnosticsProperty<SpectrumStyle>('style', style, defaultValue: null),
      );
  }
}
