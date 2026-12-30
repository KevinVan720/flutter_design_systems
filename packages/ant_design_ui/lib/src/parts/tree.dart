import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../icons/icons.dart';
import '../surface/face.dart';
import '../surface/surface.dart';
import '../theme/style.dart';
import '../theme/theme.dart';
import 'choices.dart';
import 'common.dart';

/// The items of an [AntTree], and which of them are open and selected.
///
/// {@category Data}
typedef AntTreeController<T extends Object> = RawTreeController<T>;

/// A list of items inside items, such as folders and files, which can be opened
/// and closed.
///
/// ```dart
/// AntTree<Folder>(
///   controller: folders,
///   labelOf: (folder) => folder.name,
///   iconOf: (folder, {required expanded}) =>
///       const AntIcon(AntIcons.folderOutlined),
/// )
/// ```
///
/// {@category Data}
class AntTree<T extends Object> extends StatelessWidget {
  /// A tree of the items in [controller].
  const AntTree({
    super.key,
    required this.controller,
    required this.labelOf,
    this.iconOf,
    this.showLine = false,
    this.checked,
    this.onCheckedChanged,
    this.onActivate,
    this.semanticLabel,
    this.style,
  });

  /// The items, and which of them are open and selected.
  final AntTreeController<T> controller;

  /// The label of an item.
  final String Function(T node) labelOf;

  /// The icon of an item; null for none.
  final Widget? Function(T node, {required bool expanded})? iconOf;

  /// Whether lines connect the items.
  final bool showLine;

  /// The checked items, without those that have items inside them.
  ///
  /// When set, every row has a check box. That of an item with items inside it
  /// is checked when all of them are.
  final Set<T>? checked;

  /// Called with the new checked items.
  final ValueChanged<Set<T>>? onCheckedChanged;

  /// Called when an item without items inside it is pressed, and for any item
  /// with Enter.
  ///
  /// When null, this checks the item in a tree with check boxes. In another
  /// tree, Enter opens and closes it.
  final ValueChanged<T>? onActivate;

  /// The name for a screen reader.
  final String? semanticLabel;

  /// The style of the rows, over [AntThemeData.treeStyle].
  ///
  /// Doesn't use `minimumSize`.
  final AntStyle? style;

  @override
  Widget build(BuildContext context) {
    final layers = [style, AntTheme.of(context).treeStyle];
    return ListenableBuilder(
      listenable: controller,
      builder: (context, _) {
        final going = showLine ? _goingOn() : const <Object, List<bool>>{};
        return RawTree<T>(
          controller: controller,
          labelOf: (node) => _heard(context, node),
          onActivate:
              onActivate ??
              (checked == null || onCheckedChanged == null ? null : _tick),
          semanticLabel: semanticLabel,
          mouseCursor: AntPart.cursor(layers),
          rowBuilder: (context, item) => _row(
            AntPart(context, layers, {
              ...item.states,
              if (item.selected) WidgetState.selected,
            }),
            item,
            going[item.row.node] ?? const [],
          ),
        );
      },
    );
  }

  // For each row, whether the line of each level above it goes on under it.
  Map<Object, List<bool>> _goingOn() {
    final all = <Object, List<bool>>{};
    final now = <bool>[];
    for (final row in controller.rows) {
      now
        ..length = math.min(now.length, row.depth)
        ..add(row.position + 1 < row.siblingCount);
      all[row.node] = [...now];
    }
    return all;
  }

  Iterable<T> _leaves(T node) {
    final children = controller.childrenOf(node);
    return children.isEmpty ? [node] : children.expand(_leaves);
  }

  Widget _row(AntPart part, RawTreeItem<T> item, List<bool> going) {
    final c = part.colors;
    final phone = part.isMobile;
    final node = item.row.node;
    final icon = iconOf?.call(node, expanded: item.expanded);
    final ink = part.ink(part.inkOwn);
    final height = MediaQuery.textScalerOf(part.context)
        .scale(phone ? 32 : part.metrics.controlHeightSmall);
    final step = phone ? 24.0 : part.metrics.controlHeightSmall;
    final active = !part.isDisabled && (part.isHovered || part.isPressed);
    final Color fill;
    if (part.isSelected) {
      fill = part.isDisabled ? c.fill : c.primary.bg;
    } else {
      fill = c.fillTertiary.withValues(alpha: active ? null : 0);
    }
    final ticks = checked;
    final row = Padding(
      padding: EdgeInsets.only(bottom: phone ? 8 : part.metrics.xs / 2),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(width: step * item.row.depth),
          SizedBox(
            width: step,
            height: height,
            child: item.hasChildren ? _switcher(part, item) : null,
          ),
          const SizedBox(width: 4),
          if (ticks != null)
            SizedBox(
              width: 16 + (phone ? 4 : part.metrics.xs / 2),
              height: height,
              child: Align(
                alignment: AlignmentDirectional.centerStart,
                child: OverflowBox(
                  maxWidth: 40,
                  maxHeight: 40,
                  alignment: AlignmentDirectional.centerStart,
                  child: _box(node, ticks),
                ),
              ),
            ),
          Flexible(
            child: part.surface(
              AntFace(fill: fill, radius: part.corners.base),
              child: ConstrainedBox(
                constraints: BoxConstraints(minHeight: height),
                child: Padding(
                  padding: part.padding(
                    EdgeInsets.symmetric(horizontal: part.metrics.xs),
                  ),
                  child: AntWords(
                    style: part.text(part.type.base, ink),
                    icon: part.iconInk(ink),
                    iconSize: part.look.iconSize,
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      spacing: part.metrics.xs,
                      children: [
                        ?icon,
                        Flexible(child: Text(labelOf(node))),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
    if (!showLine) return row;
    return CustomPaint(
      painter: _Lines(
        going: going,
        isLeaf: !item.hasChildren,
        height: height,
        step: step,
        color: c.border,
        leftToRight: part.direction == TextDirection.ltr,
      ),
      child: row,
    );
  }

  // What a screen reader calls a row: its name, and how much of it is checked.
  String _heard(BuildContext context, T node) {
    final name = labelOf(node), ticks = checked;
    if (ticks == null) return name;
    final leaves = _leaves(node).toSet();
    final on = leaves.where(ticks.contains).length;
    if (on == 0) return name;
    final words = RawWidgetsLocalizations.of(context);
    return on == leaves.length
        ? '$name, ${words.selectedLabel}'
        : '$name, ${words.selectedLabel}: '
              '${words.positionLabel(on, leaves.length)}';
  }

  // Checks all that is in [node], or takes the checks away.
  void _tick(T node) {
    final leaves = _leaves(node).toSet(), ticks = checked!;
    onCheckedChanged!(
      ticks.containsAll(leaves)
          ? ticks.difference(leaves)
          : ticks.union(leaves),
    );
  }

  Widget _box(T node, Set<T> ticks) {
    final leaves = _leaves(node).toSet();
    final on = leaves.where(ticks.contains).length;
    return AntCheckbox(
      value: on == 0
          ? false
          : on == leaves.length
          ? true
          : null,
      tristate: true,
      semanticLabel: labelOf(node),
      onChanged: onCheckedChanged == null ? null : (_) => _tick(node),
    );
  }

  // Points down while its row is open, and to the reading end while it is not.
  Widget _switcher(AntPart part, RawTreeItem<T> item) {
    final c = part.colors;
    final ltr = part.direction == TextDirection.ltr;
    return _Switcher(
      onTap: item.toggle,
      child: showLine
          ? ColoredBox(
              color: c.container,
              child: AntIcon(
                item.expanded
                    ? AntIcons.minusSquareOutlined
                    : AntIcons.plusSquareOutlined,
                size: part.isMobile ? 14 : part.type.base.fontSize,
                color: c.text,
              ),
            )
          : AnimatedRotation(
              turns: item.expanded ? 0 : (ltr ? -0.25 : 0.25),
              duration: rawReduceMotionOf(part.context)
                  ? Duration.zero
                  : antSlow,
              child: AntIcon(AntIcons.caretDownFilled, size: 10, color: c.text),
            ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(FlagProperty('showLine', value: showLine, ifTrue: 'with lines'))
      ..add(StringProperty('semanticLabel', semanticLabel, defaultValue: null))
      ..add(DiagnosticsProperty<AntStyle>('style', style, defaultValue: null));
  }
}

class _Switcher extends StatefulWidget {
  const _Switcher({required this.onTap, required this.child});

  final VoidCallback onTap;
  final Widget child;

  @override
  State<_Switcher> createState() => _SwitcherState();
}

class _SwitcherState extends State<_Switcher> {
  bool _over = false;

  @override
  Widget build(BuildContext context) {
    final theme = AntTheme.of(context);
    final fill = theme.colors.fillSecondary;
    return MouseRegion(
      cursor: SystemMouseCursors.click,
      onEnter: (_) => setState(() => _over = true),
      onExit: (_) => setState(() => _over = false),
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        excludeFromSemantics: true,
        onTap: widget.onTap,
        child: AntSurface(
          duration: antSlow,
          face: AntFace(
            fill: _over ? fill : fill.withValues(alpha: 0),
            radius: theme.corners.base,
          ),
          child: Center(child: widget.child),
        ),
      ),
    );
  }
}

class _Lines extends CustomPainter {
  const _Lines({
    required this.going,
    required this.isLeaf,
    required this.height,
    required this.step,
    required this.color,
    required this.leftToRight,
  });

  final List<bool> going;
  final bool isLeaf, leftToRight;
  final double height, step;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    if (!leftToRight) {
      canvas
        ..translate(size.width, 0)
        ..scale(-1, 1);
    }
    final paint = Paint()..color = color;
    for (final (i, goes) in going.indexed) {
      final x = step * i + step / 2 - 1;
      final own = i == going.length - 1;
      if (own && !isLeaf) break;
      if (goes) {
        canvas.drawRect(Rect.fromLTWH(x, 0, 1, size.height), paint);
      } else if (own) {
        canvas.drawRect(Rect.fromLTWH(x, 0, 1, height / 2), paint);
      }
      if (own) {
        canvas.drawRect(Rect.fromLTWH(x, height / 2 - 1, 10.6, 1), paint);
      }
    }
  }

  @override
  bool shouldRepaint(_Lines old) =>
      !listEquals(old.going, going) ||
      old.isLeaf != isLeaf ||
      old.height != height ||
      old.step != step ||
      old.color != color ||
      old.leftToRight != leftToRight;
}
