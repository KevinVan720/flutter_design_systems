/// [BrutalMenu] and [BrutalContextMenu], with [BrutalMenuPanel] and
/// [BrutalMenuRow], from which other lists are made too.
///
/// The pointer takes the keyboard focus with it, so that only one row is
/// highlighted. After a tap no row is, until the pointer moves onto one or a
/// key is pressed.
library;

import 'package:flutter/foundation.dart';
import 'package:flutter/gestures.dart' show PointerDeviceKind;
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import 'shared/glyph_slot.dart';
import 'shared/keep_in_view.dart';
import 'shared/keyed_row.dart';
import 'shared/type_ahead.dart';
import 'surface.dart';
import 'theme.dart';
import 'shared/on_ink.dart';
import 'shared/slot.dart';

/// An item of a [BrutalMenu].
///
/// ```dart
/// BrutalMenuItem(label: Text('Share'), icon: const Icon(LucideIcons.share2), onPressed: share)
/// ```
@immutable
class BrutalMenuItem {
  /// An item with a [label].
  const BrutalMenuItem({
    required this.label,
    required this.onPressed,
    this.icon,
    this.checked,
    this.shortcut,
    this.activator,
    this.isDestructiveAction = false,
  });

  /// The label.
  final Widget label;

  /// Called when the item is chosen; null disables it.
  final VoidCallback? onPressed;

  /// Whether the item is the current choice; its text is then bold, with a mark
  /// at the end. Null for an item that is no choice.
  final bool? checked;

  /// An icon before the label.
  final Widget? icon;

  /// The shortcut shown at the end, as a text such as `⌘S`. See [activator].
  final String? shortcut;

  /// The shortcut shown at the end when there is no [shortcut], as the platform
  /// writes it: `⌘S` on a Mac and `Ctrl+S` elsewhere. The menu only shows it;
  /// your app has to react to it.
  final MenuSerializableShortcut? activator;

  /// The shortcut as text: [shortcut], or else [activator].
  String? shortcutLabel(BuildContext context) {
    final keys = activator;
    return shortcut ?? (keys == null ? null : rawShortcutLabel(context, keys));
  }

  /// Whether the item destroys something. Its text then has the danger colour.
  final bool isDestructiveAction;
}

/// The box of a menu, with a hard shadow and lines between its rows. It scrolls
/// when it is higher than [maxHeight].
///
/// ```dart
/// BrutalMenuPanel(children: [for (final item in items) row(item)])
/// ```
class BrutalMenuPanel extends StatelessWidget {
  /// A box with [children].
  const BrutalMenuPanel({
    super.key,
    required this.children,
    this.maxHeight = 360,
    this.minWidth = 200,
    this.style,
  });

  /// The rows, from the top.
  final List<Widget> children;

  /// The greatest height, above which the box scrolls.
  final double maxHeight;

  /// The least width.
  final double minWidth;

  /// Its style, over [BrutalThemeData.menuStyle].
  ///
  /// Uses `backgroundColor`, and `sideColor` for the border and the lines.
  /// Doesn't use `foregroundColor`, `padding` and `textStyle`.
  final BrutalStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = BrutalTheme.of(context);
    final c = theme.colors;
    final layered = RawStyleOf([style, theme.menuStyle], const {});
    final rule = layered.side?.color ?? layered.sideColor ?? theme.ruleColor;
    return _OnPanel(
      child: BrutalSurface(
        // The first and last rows' ink takes the panel's corners.
        clipBehavior: Clip.antiAlias,
        decoration: layered.form(
          BrutalSurfaceDecoration(
            fill: layered.backgroundColor ?? c.surface,
            border: rule,
            foreground: c.foreground,
            shadow: theme.shadowColor,
          ),
        ),
        child: ConstrainedBox(
          constraints: layered.boxOf(
            BoxConstraints(
              minWidth: minWidth - 2 * theme.borderWidth,
              maxHeight: maxHeight,
            ),
          ),
          child: SingleChildScrollView(
            child: IntrinsicWidth(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  for (final (i, row) in children.indexed) ...[
                    if (i > 0)
                      SizedBox(
                        height: theme.borderWidth,
                        child: ColoredBox(color: rule),
                      ),
                    row,
                  ],
                ],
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
      ..add(DoubleProperty('maxHeight', maxHeight))
      ..add(DoubleProperty('minWidth', minWidth))
      ..add(
        DiagnosticsProperty<BrutalStyle>('style', style, defaultValue: null),
      );
  }
}

// Marks a menu's panel: its rows light the keyboard's row only, as the
// pointer's move takes the keyboard there.
class _OnPanel extends InheritedWidget {
  const _OnPanel({required super.child});

  static bool on(BuildContext context) =>
      context.getInheritedWidgetOfExactType<_OnPanel>() != null;

  @override
  bool updateShouldNotify(_OnPanel oldWidget) => false;
}

/// A row of a menu, with a label, an [icon] and something at the end.
///
/// A selected or pressed row has its colours turned over, and the one with the
/// keyboard focus has a border inside.
class BrutalMenuRow extends StatelessWidget {
  /// A row with a [label] in these [states].
  const BrutalMenuRow({
    super.key,
    required this.label,
    required this.states,
    this.icon,
    this.trailing,
    this.isDestructiveAction = false,
    this.checked = false,
    this.chosen = false,
    this.style,
  });

  /// The label.
  final Widget label;

  /// The states, from the button around it.
  final Set<WidgetState> states;

  /// An icon before the label.
  final Widget? icon;

  /// A widget at the end, such as a shortcut or an arrow.
  final Widget? trailing;

  /// Whether the row destroys something.
  final bool isDestructiveAction;

  /// Whether there is a mark at the start. For the selected row of a list, put
  /// [WidgetState.selected] into [states].
  final bool checked;

  /// Whether the row is the current choice of a menu: its text is bold, with a
  /// mark at the end, so that all labels start on one line.
  final bool chosen;

  /// Its style, over [BrutalThemeData.menuStyle].
  ///
  /// Uses `backgroundColor` and `foregroundColor` for its states, `padding`,
  /// the height of `minimumSize`, `textStyle` and `iconSize`. Doesn't use
  /// `sideColor`.
  final BrutalStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = BrutalTheme.of(context);
    final c = theme.colors;
    final layered = RawStyleOf([style, theme.menuStyle], states);
    final disabled = states.contains(WidgetState.disabled);
    // Ink is the chosen row, or the one pressed on the way to choosing it;
    // where the pointer or the keyboard is, a rule round it.
    final lit =
        !disabled &&
        (states.contains(WidgetState.selected) ||
            states.contains(WidgetState.pressed));
    // On a menu's panel the pointer takes the keyboard along: one row is lit,
    // the one either of them went to last, and none in a menu opened with a
    // press until one of them goes to a row.
    final onPanel = _OnPanel.on(context);
    final here =
        !disabled &&
        (states.contains(WidgetState.focused) ||
            states.contains(WidgetState.hovered) &&
                (!onPanel ||
                    (Focus.maybeOf(context)?.hasPrimaryFocus ?? false)));
    final bar = isDestructiveAction ? c.danger : c.foreground;
    final words =
        layered.foregroundColor ??
        (disabled
            ? c.disabled
            : layered.backgroundColor != null
            ? c.onColor(layered.backgroundColor!)
            : lit
            ? (isDestructiveAction ? c.onDanger : c.paper)
            : (isDestructiveAction ? c.danger : c.foreground));
    final row = SizedBox(
      height: layered
          .sizeOf(
            Size(
              0,
              layered.minimumSize?.height ??
                  theme.controlHeight - theme.borderWidth,
            ),
          )
          .height,
      child: BrutalKeyedRow(
        // The keyboard's row is ruled round in the row's own ink, as a
        // select's list marks it: the signal stays the screen's one main
        // action.
        color: !here
            ? null
            : lit || layered.backgroundColor != null
            ? words
            : bar,
        child: AnimatedBrutalSurface(
          motion: BrutalTheme.of(context).motion.color,
          decoration: layered.formCell(
            context,
            BrutalSurfaceDecoration(
              fill:
                  layered.backgroundColor ??
                  (lit ? bar : bar.withValues(alpha: 0)),
              border: bar.withValues(alpha: 0),
              foreground: words,
              borderWidth: 0,
            ),
            own: RawStyleOf([style], states),
          ),
          child: Padding(
            padding:
                layered.padding(Directionality.of(context)) ??
                const EdgeInsets.symmetric(horizontal: BrutalSpacing.medium),
            child: Row(
              children: [
                if (checked) ...[
                  SizedBox.square(
                    dimension: 12,
                    child: ColoredBox(color: words),
                  ),
                  const SizedBox(width: BrutalSpacing.medium),
                ],
                if (icon != null) ...[
                  BrutalGlyphSlot(
                    icon!,
                    size: layered.iconSize ?? 20,
                    color: words,
                  ),
                  const SizedBox(width: BrutalSpacing.medium),
                ],
                Expanded(
                  child: brutalSlot(
                    label,
                    layered.text(
                      theme.textTheme.body.copyWith(
                        color: words,
                        fontWeight: chosen ? FontWeight.w700 : null,
                      ),
                    ),
                    (w, s) => RawCapCenter(
                      capHeightFactor: BrutalTheme.of(context).capHeightFactor,
                      child: Text(
                        w,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: s,
                      ),
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                if (trailing != null) ...[
                  const SizedBox(width: BrutalSpacing.large),
                  DefaultTextStyle(
                    style: theme.textTheme.secondary.copyWith(
                      color: lit ? words : c.textMuted,
                    ),
                    child: IconTheme.merge(
                      data: IconThemeData(size: 16, color: words),
                      child: trailing!,
                    ),
                  ),
                ],
                if (chosen) ...[
                  const SizedBox(width: BrutalSpacing.medium),
                  SizedBox.square(
                    dimension: 12,
                    child: ColoredBox(color: words),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
    if (!onPanel || disabled) return row;
    // A move, not a row scrolled under a resting pointer, takes the keyboard.
    return MouseRegion(
      onHover: (e) {
        // Not a finger's hover: the web sends one as a finger lifts, and no
        // exit follows it.
        if (e.kind == PointerDeviceKind.touch) return;
        final node = Focus.maybeOf(context, createDependency: false);
        if (node != null && node.canRequestFocus && !node.hasPrimaryFocus) {
          node.requestFocus();
        }
      },
      child: row,
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DiagnosticsProperty<Widget>('label', label))
      ..add(IterableProperty<WidgetState>('states', states))
      ..add(DiagnosticsProperty<Widget>('icon', icon, defaultValue: null))
      ..add(
        FlagProperty(
          'isDestructiveAction',
          value: isDestructiveAction,
          ifTrue: 'isDestructiveAction',
        ),
      )
      ..add(FlagProperty('checked', value: checked, ifTrue: 'checked'))
      ..add(FlagProperty('chosen', value: chosen, ifTrue: 'chosen'))
      ..add(
        DiagnosticsProperty<BrutalStyle>('style', style, defaultValue: null),
      );
  }
}

/// A menu that opens from a button. [builder] builds the button, with a
/// function that opens and closes the menu.
///
/// Enter, Space or Down opens it from the button. The arrow keys, Home, End and
/// typing move through it, and Escape closes it.
///
/// ```dart
/// BrutalMenu(items: [BrutalMenuItem(label: Text('Share'), onPressed: share), BrutalMenuItem(label: Text('Delete'), onPressed: delete, isDestructiveAction: true)], builder: (context, toggle, open) => BrutalIconButton(onPressed: toggle, tooltip: 'More', icon: const Icon(LucideIcons.ellipsis)))
/// ```
class BrutalMenu extends StatelessWidget {
  /// A menu with [items].
  const BrutalMenu({
    super.key,
    required this.items,
    required this.builder,
    this.semanticLabel,
    this.alignEnd = false,
    this.style,
  });

  /// The items, from the top.
  final List<BrutalMenuItem> items;

  /// Builds the button, with a function that opens and closes the menu and
  /// whether it is open.
  final Widget Function(BuildContext context, VoidCallback toggle, bool open)
  builder;

  /// The name for a screen reader.
  final String? semanticLabel;

  /// Whether the menu lines up with the end of the button instead of its start.
  final bool alignEnd;

  /// The style of the box and its rows, over [BrutalThemeData.menuStyle].
  ///
  /// Also uses `iconSize` and `mouseCursor`.
  final BrutalStyle? style;

  @override
  Widget build(BuildContext context) => _overlay(context);

  Widget _overlay(BuildContext context) => RawPopover(
    motion: RawMotion.spring(
      dampingRatio: BrutalTheme.of(context).motion.overlaySpring.dampingRatio,
      stiffness: BrutalTheme.of(context).motion.overlaySpring.stiffness,
    ),
    arrowKeyNavigation: true,
    semanticLabel: semanticLabel,
    placement: RawPopoverPlacement(
      align: alignEnd ? RawPopoverAlign.end : RawPopoverAlign.start,
      gap: BrutalSpacing.small,
      margin: BrutalSpacing.small,
      matchAnchorWidth: false,
    ),
    // Down on the trigger opens it too, as on every platform's menu button.
    anchorBuilder: (context, anchor) => Focus(
      canRequestFocus: false,
      skipTraversal: true,
      includeSemantics: false,
      onKeyEvent: (node, event) {
        if (event is! KeyDownEvent ||
            event.logicalKey != LogicalKeyboardKey.arrowDown ||
            anchor.isOpen) {
          return KeyEventResult.ignored;
        }
        anchor.open();
        return KeyEventResult.handled;
      },
      child: builder(context, anchor.toggle, anchor.isOpen),
    ),
    overlayBuilder: (context, info) => brutalOnPage(
      context,
      (context) => FadeTransition(
        opacity: info.animation,
        child: _MenuList(items: items, info: info, style: style),
      ),
    ),
  );

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(IntProperty('items', items.length));
  }
}

// A menu's open list: its rows, with a typed letter going to the next row
// starting with it.
class _MenuList extends StatefulWidget {
  const _MenuList({required this.items, required this.info, this.style});

  final List<BrutalMenuItem> items;
  final RawPopoverInfo info;
  final BrutalStyle? style;

  @override
  State<_MenuList> createState() => _MenuListState();
}

class _MenuListState extends State<_MenuList> {
  late final List<FocusNode> _nodes = [
    for (final item in widget.items)
      FocusNode(debugLabel: brutalTextOf(item.label)),
  ];

  @override
  void initState() {
    super.initState();
    brutalKeepInView(_nodes);
  }

  @override
  void dispose() {
    for (final node in _nodes) {
      node.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final items = widget.items;
    final info = widget.info;
    return BrutalTypeAhead(
      labels: [for (final item in items) brutalTextOf(item.label) ?? ''],
      nodes: [
        for (final (i, item) in items.indexed)
          item.onPressed == null ? null : _nodes[i],
      ],
      child: BrutalMenuPanel(
        maxHeight: info.maxSize.height - BrutalTheme.of(context).shadowReach,
        style: widget.style,
        children: [
          for (final (i, item) in items.indexed)
            RawButton(
              mouseCursor: brutalCursor([
                widget.style,
                BrutalTheme.of(context).menuStyle,
              ]),
              onPressed: item.onPressed == null
                  ? null
                  : () {
                      info.close();
                      item.onPressed!();
                    },
              focusNode: _nodes[i],
              checked: item.checked,
              semanticLabel: brutalTextOf(item.label),
              excludeSemantics: brutalTextOf(item.label) != null,
              builder: (context, states, _) => BrutalMenuRow(
                label: item.label,
                icon: item.icon,
                states: states,
                chosen: item.checked ?? false,
                isDestructiveAction: item.isDestructiveAction,
                trailing: switch (item.shortcutLabel(context)) {
                  final keys? => Text(keys),
                  null => null,
                },
                style: widget.style,
              ),
            ),
        ],
      ),
    );
  }
}

/// A menu that opens at the pointer, on a right click, a long press, or
/// Shift+F10 on [child].
///
/// ```dart
/// BrutalContextMenu(items: [BrutalMenuItem(label: Text('Copy'), onPressed: copy)], child: BrutalMessageBubble(side: RawChatSide.incoming, text: 'On my way'))
/// ```
class BrutalContextMenu extends StatelessWidget {
  /// A menu for [child].
  const BrutalContextMenu({
    super.key,
    required this.items,
    required this.child,
    this.semanticLabel,
    this.style,
  });

  /// The items, from the top.
  final List<BrutalMenuItem> items;

  /// What the menu is for.
  final Widget child;

  /// The name for a screen reader.
  final String? semanticLabel;

  /// The style of the box and its rows, over [BrutalThemeData.menuStyle], as in
  /// a [BrutalMenu].
  final BrutalStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = BrutalTheme.of(context);
    return RawContextMenu(
      motion: RawMotion.spring(
        dampingRatio: theme.motion.overlaySpring.dampingRatio,
        stiffness: theme.motion.overlaySpring.stiffness,
      ),
      semanticLabel: semanticLabel,
      menuChildren: [
        for (final item in items)
          RawMenuEntry(
            label: brutalTextOf(item.label) ?? '',
            labelWidget: item.label,
            onPressed: item.onPressed,
            shortcut: item.shortcutLabel(context),
            checked: item.checked,
            data: item,
            isDestructiveAction: item.isDestructiveAction,
          ),
      ],
      itemBuilder: (context, entry, level, states) {
        final item = entry.data as BrutalMenuItem?;
        return BrutalMenuRow(
          label: item?.label ?? Text(entry.label),
          icon: item?.icon,
          isDestructiveAction: entry.isDestructiveAction,
          states: states,
          chosen: entry.checked ?? false,
          trailing: entry.shortcut == null ? null : Text(entry.shortcut!),
          style: style,
        );
      },
      surfaceBuilder: (context, info, rows) => FadeTransition(
        opacity: info.animation,
        child: BrutalMenuPanel(
          maxHeight: info.maxSize.height - theme.shadowReach,
          style: style,
          children: rows,
        ),
      ),
      // The whole child is its target, and the pointer says a menu is there.
      child: MouseRegion(
        cursor: SystemMouseCursors.contextMenu,
        hitTestBehavior: HitTestBehavior.opaque,
        child: child,
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(IntProperty('items', items.length))
      ..add(StringProperty('semanticLabel', semanticLabel, defaultValue: null))
      ..add(
        DiagnosticsProperty<BrutalStyle>('style', style, defaultValue: null),
      );
  }
}
