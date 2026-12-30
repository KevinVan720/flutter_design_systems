import 'package:flutter/foundation.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../material/dressed.dart';
import '../material/moulding.dart';
import '../material/item.dart';
import '../material/relief.dart';
import '../material/surface.dart';
import '../theme/theme.dart';
import '../theme/style.dart';
import 'common.dart';
import 'field.dart';

export 'package:ui_core/ui_core.dart' show RawPopoverAlign;

/// An entry of a [PolariscopeMenuBar], a [PolariscopeMenu] or a
/// [PolariscopeContextMenu].
///
/// {@category Overlays}
@immutable
class PolariscopeMenuEntry {
  /// An entry with [label]: a command with [onPressed], or a menu with
  /// [children].
  const PolariscopeMenuEntry({
    required this.label,
    this.labelWidget,
    this.onPressed,
    this.children,
    this.icon,
    this.checked,
    this.shortcut,
    this.isDestructiveAction = false,
  }) : divider = false;

  /// A line between two groups of entries.
  const PolariscopeMenuEntry.divider()
    : label = '',
      labelWidget = null,
      onPressed = null,
      children = null,
      icon = null,
      checked = null,
      shortcut = null,
      isDestructiveAction = false,
      divider = true;

  /// The label.
  final String label;

  /// Shown instead of [label], which stays its name for a screen reader.
  final Widget? labelWidget;

  /// Called when it is chosen; null disables it, unless it has [children].
  final VoidCallback? onPressed;

  /// The entries of the menu that it opens; null for a command.
  final List<PolariscopeMenuEntry>? children;

  /// An icon before the label.
  final Widget? icon;

  /// Whether it is checked; null for an entry that can't be.
  final bool? checked;

  /// Its keyboard shortcut, such as "Ctrl+S", shown at the end. Your app sets
  /// up the shortcut itself.
  final String? shortcut;

  /// Whether the action destroys something, such as deleting. It then has the
  /// colour of errors.
  final bool isDestructiveAction;

  /// Whether it is a line between two groups.
  final bool divider;

  RawMenuEntry _entry() => divider
      ? const RawMenuEntry.divider()
      : RawMenuEntry(
          label: label,
          labelWidget: labelWidget,
          leading: icon,
          onPressed: onPressed,
          checked: checked,
          shortcut: shortcut,
          isDestructiveAction: isDestructiveAction,
          children: children?.map((e) => e._entry()).toList(),
        );
}

/// A row of menus for a desktop window. The arrow keys move along the bar and
/// through the menus.
///
/// ```dart
/// PolariscopeMenuBar(
///   menus: [
///     PolariscopeMenuEntry(
///       label: 'File',
///       children: [
///         PolariscopeMenuEntry(label: 'New task', onPressed: () {}),
///       ],
///     ),
///   ],
/// )
/// ```
///
/// {@category Navigation}
class PolariscopeMenuBar extends StatelessWidget {
  /// A menu bar with [menus].
  const PolariscopeMenuBar({
    super.key,
    required this.menus,
    this.semanticLabel,
    this.style,
  });

  /// The menus, in order.
  final List<PolariscopeMenuEntry> menus;

  /// The name for a screen reader.
  final String? semanticLabel;

  /// Its style, over [PolariscopeThemeData.menuBarStyle].
  ///
  /// Uses `backgroundColor`, `foregroundColor`, `textStyle` and `borderRadius`,
  /// and [PolariscopeBands] and [PolariscopeEffects].
  final PolariscopeStyle? style;

  @override
  Widget build(BuildContext context) => dressed(
    context,
    [style, PolariscopeTheme.of(context).menuBarStyle],
    _build,
    ground: DressedGround.plate,
  );

  Widget _build(BuildContext context) {
    final theme = PolariscopeTheme.of(context);
    final c = theme.colors;
    return RawMenuBar(
      semanticLabel: semanticLabel,
      menus: [for (final m in menus) m._entry()],
      barBuilder: (context, items) => Moulding(
        kind: PolariscopeMenuBar,
        mould: Mould(ground: c.plate, radius: theme.shapes.control),
        child: Padding(
          padding: const EdgeInsets.all(4),
          child: Row(mainAxisSize: MainAxisSize.min, children: items),
        ),
      ),
      itemBuilder: (context, entry, level, states) {
        if (level == RawMenuLevel.bar) {
          // An entry is plastic of its own on the bar: loaded under the
          // pointer, tinted for the keyboard, printed while its menu is open.
          final off = disabledIn(states);
          final open = states.contains(WidgetState.selected) && !off;
          final face = open
              ? c.key
              : focusedIn(states) && !off
              ? polariscopeTintedFace(c.plate, opticsOf(context), 1)
              : c.plate;
          return RawTapTargetPadding(
            minSize: Size(0, RawTapTargets.of(context).sizeOn().height),
            child: MouldedItem(
              states: states,
              selected: open,
              inset: 0,
              child: Relief(
                ground: face,
                printed: open,
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 8,
                  ),
                  child: ReliefText(
                    entry.label,
                    style: theme.textTheme.label.copyWith(
                      color: off
                          ? c.inkFaint
                          : open
                          ? c.onKey
                          : c.ink,
                    ),
                  ),
                ),
              ),
            ),
          );
        }
        return _row(entry, states);
      },
      dividerBuilder: (context) => const _MenuRule(),
      surfaceBuilder: (context, info, items) => AppContent(
        child: _MenuPlate(info: info, items: items),
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(IntProperty('menus', menus.length));
  }
}

/// A row for [entry].
Widget _row(RawMenuEntry entry, Set<WidgetState> states) => PolariscopeMenuItem(
  label: entry.label,
  labelWidget: entry.labelWidget,
  states: {
    ...states,
    if (entry.onPressed == null && entry.children == null) WidgetState.disabled,
  },
  chosen: entry.checked ?? false,
  icon: entry.leading,
  shortcut: entry.shortcut,
  submenu: entry.children != null,
  destructive: entry.isDestructiveAction,
);

/// The panel of a menu with [items].
class _MenuPlate extends StatelessWidget {
  const _MenuPlate({required this.info, required this.items, this.style});

  /// The style of the menu itself.
  final PolariscopeStyle? style;

  final RawPopoverInfo info;
  final List<Widget> items;

  @override
  Widget build(BuildContext context) => PolariscopeMenuSurface(
    animation: info.animation,
    style: style,
    child: ConstrainedBox(
      constraints: BoxConstraints(
        maxWidth: 320,
        maxHeight: info.maxSize.height,
      ),
      child: IntrinsicWidth(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(5),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: items,
          ),
        ),
      ),
    ),
  );
}

/// A menu of actions that opens from a button.
///
/// [builder] builds the button and opens the menu with `anchor.toggle`.
///
/// ```dart
/// PolariscopeMenu(
///   entries: [
///     PolariscopeMenuEntry(label: 'Rename', onPressed: () {}),
///     PolariscopeMenuEntry(
///       label: 'Delete',
///       isDestructiveAction: true,
///       onPressed: () {},
///     ),
///   ],
///   builder: (context, anchor) => PolariscopeIconButton(
///     icon: const PolariscopeIcon(PolariscopeIcons.more),
///     semanticLabel: 'More',
///     onPressed: anchor.toggle,
///   ),
/// )
/// ```
///
/// {@category Overlays}
class PolariscopeMenu extends StatelessWidget {
  /// A menu with [entries].
  const PolariscopeMenu({
    super.key,
    required this.entries,
    required this.builder,
    this.semanticLabel,
    this.align = RawPopoverAlign.start,
    this.style,
  });

  /// The entries, in order. They can't have `children`; for those take a
  /// [PolariscopeMenuBar] or a [PolariscopeContextMenu].
  final List<PolariscopeMenuEntry> entries;

  /// Builds the button. Call `toggle` of the anchor when it is pressed.
  final Widget Function(BuildContext context, RawOverlayAnchor anchor) builder;

  /// The name for a screen reader.
  final String? semanticLabel;

  /// Whether it is aligned with the start, the middle or the end of the button.
  final RawPopoverAlign align;

  /// Its style, over [PolariscopeThemeData.menuStyle], as in
  /// [PolariscopeMenuSurface.style].
  final PolariscopeStyle? style;

  @override
  Widget build(BuildContext context) {
    assert(
      entries.every((e) => e.children == null),
      'A PolariscopeMenu opens no submenus: give them to a '
      'PolariscopeContextMenu or a PolariscopeMenuBar.',
    );
    // The choice in force, which the keys start on.
    final chosen = entries
        .where((e) => (e.checked ?? false) && e.onPressed != null)
        .firstOrNull;
    return RawPopover(
      arrowKeyNavigation: true,
      semanticLabel: semanticLabel,
      role: SemanticsRole.menu,
      placement: RawPopoverPlacement(
        align: align,
        gap: 6,
        margin: 12,
        matchAnchorWidth: false,
        maxWidth: 320,
      ),
      anchorBuilder: builder,
      overlayBuilder: (context, info) => _MenuPlate(
        info: info,
        style: style,
        items: [
          for (final entry in entries)
            if (entry.divider)
              const _MenuRule()
            else
              RawButton(
                onPressed: switch (entry.onPressed) {
                  final run? => () {
                    info.closeFor(RawOpenChangeReason.itemPress);
                    run();
                  },
                  null => null,
                },
                autofocus: identical(entry, chosen),
                role: entry.checked == null
                    ? RawButtonRole.menuItem
                    : RawButtonRole.button,
                checked: entry.checked,
                semanticLabel: entry.label,
                excludeSemantics: true,
                builder: (context, states, _) => _row(entry._entry(), states),
              ),
        ],
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(IntProperty('entries', entries.length));
  }
}

/// A menu for [child] that opens at the pointer with a right click or a long
/// press.
///
/// Not everybody finds it, so put its actions in another place too.
///
/// ```dart
/// PolariscopeContextMenu(
///   entries: [
///     PolariscopeMenuEntry(label: 'Copy', shortcut: 'Ctrl+C', onPressed: () {}),
///   ],
///   child: const PolariscopeCard(child: Text('Field guide')),
/// )
/// ```
///
/// {@category Overlays}
class PolariscopeContextMenu extends StatelessWidget {
  /// [child] with a menu of [entries].
  const PolariscopeContextMenu({
    super.key,
    required this.entries,
    required this.child,
    this.semanticLabel,
    this.style,
  });

  /// The items.
  final List<PolariscopeMenuEntry> entries;

  /// What the menu is for.
  final Widget child;

  /// The name for a screen reader.
  final String? semanticLabel;

  /// Its style, over [PolariscopeThemeData.menuStyle], as in
  /// [PolariscopeMenuSurface.style].
  final PolariscopeStyle? style;

  @override
  Widget build(BuildContext context) => RawContextMenu(
    menuChildren: [for (final e in entries) e._entry()],
    semanticLabel: semanticLabel,
    itemBuilder: (context, entry, level, states) => _row(entry, states),
    dividerBuilder: (context) => const _MenuRule(),
    surfaceBuilder: (context, info, items) =>
        _MenuPlate(info: info, items: items, style: style),
    child: MouseRegion(cursor: SystemMouseCursors.contextMenu, child: child),
  );

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(IntProperty('entries', entries.length));
  }
}

/// A line between two groups of menu rows.
class _MenuRule extends StatelessWidget {
  const _MenuRule();

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 4, horizontal: 8),
    child: SizedBox(
      height: 1,
      child: ColoredBox(color: PolariscopeTheme.of(context).colors.rule),
    ),
  );
}
