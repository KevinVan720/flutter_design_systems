import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../../icons.dart';
import '../../styled.dart';
import '../../theme.dart';
import '../pressable/pressable.dart';
import '../icon/icon.dart';
import '../../parts/words.dart';
import '../../parts/subtle.dart';

/// The height of a tree's rows.
enum Fluent2TreeSize {
  /// 24 tall, with small text.
  small,

  /// 32 tall, the default.
  medium,
}

/// An item of a [Fluent2Tree]. With [children] it can be opened.
///
/// ```dart
/// Fluent2TreeItem('design', 'Design', icon: Fluent2Icon(Fluent2Icons.folder), openIcon: Fluent2Icon(Fluent2Icons.folderFilled), children: [Fluent2TreeItem('brand', 'Brand guidelines.pdf', icon: Fluent2Icon(Fluent2Icons.documentText))])
/// ```
@immutable
class Fluent2TreeItem<T> {
  /// An item for [value] with [label].
  const Fluent2TreeItem(
    this.value,
    this.label, {
    this.labelWidget,
    this.icon,
    this.openIcon,
    this.aside,
    this.children = const [],
  });

  /// The value it stands for.
  final T value;

  /// The label.
  final String label;

  /// Shown instead of [label], which still names it for a screen reader.
  final Widget? labelWidget;

  /// An icon before [label].
  final Widget? icon;

  /// The icon while the item is open; [icon] when null.
  final Widget? openIcon;

  /// A small text at the end, such as a count.
  final String? aside;

  /// The items inside it.
  final List<Fluent2TreeItem<T>> children;

  /// Whether it has [children].
  bool get isBranch => children.isNotEmpty;
}

/// A list of items inside items, such as folders with files. A press opens or
/// closes an item with children; only items without children can be selected.
///
/// ```dart
/// Fluent2Tree<String>(items: [Fluent2TreeItem('design', 'Design', children: [Fluent2TreeItem('brand', 'Brand guidelines.pdf')])], value: 'brand', initiallyExpanded: const {'design'}, onChanged: open)
/// ```
class Fluent2Tree<T> extends StatefulWidget {
  /// A tree of [items].
  const Fluent2Tree({
    required this.items,
    this.value,
    this.onChanged,
    this.initiallyExpanded,
    this.size = Fluent2TreeSize.medium,
    this.semanticLabel,
    this.style,
    super.key,
  });

  /// The items at the top, in order.
  final List<Fluent2TreeItem<T>> items;

  /// The value of the selected item.
  final T? value;

  /// Called with the value of a pressed item without children; null disables
  /// those.
  final ValueChanged<T>? onChanged;

  /// The values of the items that are open at first. After that the tree
  /// remembers what is open.
  final Set<T>? initiallyExpanded;

  /// The height of the rows.
  final Fluent2TreeSize size;

  /// The name for a screen reader.
  final String? semanticLabel;

  /// Its style, over [Fluent2ComponentThemes.tree], around the whole component;
  /// see [Fluent2Styled].
  final Fluent2Style? style;

  @override
  State<Fluent2Tree<T>> createState() => _Fluent2TreeState<T>();

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(
      DiagnosticsProperty<Fluent2Style>('style', style, defaultValue: null),
    );
    properties
      ..add(IterableProperty<Fluent2TreeItem<T>>('items', items))
      ..add(DiagnosticsProperty<T>('value', value, defaultValue: null))
      ..add(ObjectFlagProperty<ValueChanged<T>?>.has('onChanged', onChanged))
      ..add(
        IterableProperty<T>(
          'initiallyExpanded',
          initiallyExpanded,
          defaultValue: null,
        ),
      )
      ..add(
        EnumProperty<Fluent2TreeSize>(
          'size',
          size,
          defaultValue: Fluent2TreeSize.medium,
        ),
      )
      ..add(StringProperty('semanticLabel', semanticLabel, defaultValue: null));
  }
}

// The tree's behaviour is ui_core's RawTree: the arrows walk and open
// it, Home and End jump, Enter activates, Space selects, `*` opens a level, one
// row is the tab stop, and each row says its level, place, expanded and
// selected state. Fluent 2 paints the rows.
class _Fluent2TreeState<T> extends State<Fluent2Tree<T>> {
  late RawTreeController<Fluent2TreeItem<T>> _tree = _controller(
    widget.initiallyExpanded ?? const {},
  );

  RawTreeController<Fluent2TreeItem<T>> _controller(Set<T> open) {
    final expanded = <Fluent2TreeItem<T>>[];
    void walk(List<Fluent2TreeItem<T>> items) {
      for (final item in items) {
        if (item.isBranch && open.contains(item.value)) expanded.add(item);
        walk(item.children);
      }
    }

    walk(widget.items);
    return RawTreeController<Fluent2TreeItem<T>>(
      roots: widget.items,
      childrenOf: (item) => item.children,
      expanded: expanded,
    );
  }

  // The values of the branches open now, so new items keep them open.
  Set<T> _openValues() {
    final open = <T>{};
    void walk(List<Fluent2TreeItem<T>> items) {
      for (final item in items) {
        if (_tree.isExpanded(item)) open.add(item.value);
        walk(item.children);
      }
    }

    walk(_tree.roots);
    return open;
  }

  @override
  void didUpdateWidget(Fluent2Tree<T> oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!identical(oldWidget.items, widget.items)) {
      final old = _tree;
      _tree = _controller(_openValues());
      WidgetsBinding.instance.addPostFrameCallback((_) => old.dispose());
    }
  }

  @override
  void dispose() {
    _tree.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Fluent2Styled(
    layers: [widget.style, context.fluent2Theme.components.tree],
    child: _buildPart(context),
  );

  Widget _buildPart(BuildContext context) {
    final change = widget.onChanged;
    return RawTree<Fluent2TreeItem<T>>(
      controller: _tree,
      semanticLabel: widget.semanticLabel,
      labelOf: (item) =>
          item.aside == null ? item.label : '${item.label}, ${item.aside}',
      onActivate: change == null
          ? null
          : (item) {
              if (!item.isBranch) change(item.value);
            },
      rowBuilder: (context, row) => Padding(
        padding: const EdgeInsets.only(bottom: Fluent2Spacing.xxs),
        child: _TreeRow<T>(
          item: row.row.node,
          depth: row.row.depth,
          open: row.expanded,
          selected:
              !row.row.node.isBranch && row.row.node.value == widget.value,
          inert: !row.row.node.isBranch && change == null,
          size: widget.size,
          states: row.states,
        ),
      ),
    );
  }
}

class _TreeRow<T> extends StatelessWidget {
  const _TreeRow({
    required this.item,
    required this.depth,
    required this.open,
    required this.selected,
    required this.inert,
    required this.size,
    required this.states,
  });

  final Fluent2TreeItem<T> item;
  final int depth;
  final bool open;
  final bool selected;

  /// Whether it is disabled.
  final bool inert;
  final Fluent2TreeSize size;
  final Set<WidgetState> states;

  @override
  Widget build(BuildContext context) {
    final t = context.fluent2Theme;
    final small = size == Fluent2TreeSize.small;
    // Fluent's 24 or 32 rows, under a finger too (the floor where an app
    // raises it past them).
    final height = Fluent2Layout.controlExtent(context, small ? 24 : 32);
    final type = small ? t.caption1 : t.body1;
    final duration = Fluent2Motion.on(context)
        ? t.motion.normal
        : Duration.zero;
    final aside = item.aside;
    final indent = (item.isBranch ? depth : depth + 1) * t.spacing.xxl;
    final press = inert ? Fluent2Press.disabled : states.press;
    final disabled = press == Fluent2Press.disabled;
    final ink = disabled
        ? t.textDisabled
        : selected
        ? t.colors.neutralForeground2Selected
        : press.pick(
            t.colors.neutralForeground2,
            t.colors.neutralForeground2Hover,
            t.colors.neutralForeground2Pressed,
          );
    final chevronInk = press.pick(
      t.colors.neutralForeground3,
      t.colors.neutralForeground3Hover,
      t.colors.neutralForeground3Pressed,
    );
    final fill = selected
        ? fluent2SubtleStep(t, t.colors.subtleBackgroundSelected)
        : disabled
        ? t.colors.subtleBackground
        : press.pick(
            t.colors.subtleBackground,
            fluent2SubtleStep(t, t.colors.subtleBackgroundHover),
            fluent2SubtleStep(t, t.colors.subtleBackgroundPressed),
          );
    final glyph = open ? (item.openIcon ?? item.icon) : item.icon;
    // The row's fill and inks ease between states, as every Fluent 2
    // surface's do.
    final face = fluent2EasedColors([fill, ink, chevronInk], (context, inks) {
      final [fill, ink, chevronInk] = inks;
      return Container(
        constraints: BoxConstraints(minHeight: height),
        padding: EdgeInsetsDirectional.only(start: indent),
        decoration: BoxDecoration(
          color: fill,
          borderRadius: BorderRadius.circular(t.radiusMedium),
        ),
        child: Row(
          children: [
            if (item.isBranch)
              SizedBox(
                width: t.spacing.xxl,
                child: AnimatedRotation(
                  // The mirrored glyph turns the other way right to left, so
                  // an open branch points down either way.
                  turns: open
                      ? (Directionality.of(context) == TextDirection.rtl
                            ? -0.25
                            : 0.25)
                      : 0,
                  duration: duration,
                  curve: t.motion.easyEaseMax,
                  child: Icon(
                    Fluent2Icons.chevronRight12,
                    size: Fluent2IconSize.i12,
                    color: chevronInk,
                  ),
                ),
              ),
            if (glyph != null)
              Padding(
                padding: EdgeInsetsDirectional.only(end: t.spacing.xs),
                child: fluent2IconSlot(
                  glyph,
                  size: Fluent2IconSize.i20,
                  color: ink,
                ),
              ),
            Expanded(
              // A label longer than the row wraps and the row grows with it,
              // as Fluent UI's TreeItemLayout lets its words wrap: no word is
              // cut short, at any text size. The words keep clear of the row's
              // edges, where its focus ring is drawn.
              child: Padding(
                padding: EdgeInsetsDirectional.only(
                  start: t.spacing.xxs,
                  end: t.spacing.s,
                  top: t.spacing.xs,
                  bottom: t.spacing.xs,
                ),
                child: fluent2Text(
                  item.labelWidget ?? Text(item.label),
                  style: (selected ? type.strong : type).c(ink),
                ),
              ),
            ),
            if (aside != null)
              Padding(
                padding: EdgeInsets.symmetric(horizontal: t.spacing.m),
                child: Text(
                  aside,
                  maxLines: 1,
                  style: t.caption1.c(t.textTertiary),
                ),
              ),
          ],
        ),
      );
    });
    if (!states.focused) return face;
    return Stack(
      fit: StackFit.passthrough,
      children: [
        face,
        const Positioned.fill(child: IgnorePointer(child: Fluent2FocusRing())),
      ],
    );
  }
}
