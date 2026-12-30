/// How the menus look: the same for ui_core's `RawMenuBar` and
/// `RawContextMenu`.
library;

import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../actions.dart';
import '../menus.dart';
import '../select.dart';
import '../theme.dart';
import 'glyphs.dart';

/// [own], or an empty space as wide as an icon when another row of the menu has
/// one, so that all labels begin at one line.
Widget? applianceIconColumn(Widget? own, Iterable<Widget?> icons) =>
    own ?? (icons.any((icon) => icon != null) ? const Icon(null) : null);

/// The entries of the menu or submenu that holds [entry].
List<RawMenuEntry> _menuOf(RawMenuEntry entry, List<RawMenuEntry> menu) {
  if (menu.contains(entry)) return menu;
  for (final other in menu) {
    final found = _menuOf(entry, other.children ?? const []);
    if (found.isNotEmpty) return found;
  }
  return const [];
}

/// The row of [entry] for its [states], with an arrow for a submenu, a shortcut
/// or a light for a check.
Widget applianceMenuEntryRow(
  BuildContext context,
  RawMenuEntry entry,
  List<RawMenuEntry> menu,
  Set<WidgetState> states, {
  ApplianceStyle? style,
}) {
  final c = ApplianceTheme.of(context).colors;
  return ApplianceMenuRow(
    style: style,
    label: entry.labelWidget ?? Text(entry.label),
    leading: applianceIconColumn(entry.leading, [
      for (final other in _menuOf(entry, menu)) other.leading,
    ]),
    states: states,
    enabled: entry.enabled,
    selected: entry.checked,
    isDestructiveAction: entry.isDestructiveAction,
    trailing: entry.isSubmenu
        ? _MenuChevron(color: c.textMuted)
        : entry.shortcut == null
        ? null
        : ApplianceMenuShortcut(entry.shortcut!),
  );
}

/// The panel of a menu with [items], at least [minWidth] wide. It scrolls when
/// there is little room.
Widget applianceMenuPanel(
  RawPopoverInfo info,
  List<Widget> items, {
  double minWidth = 220,
}) => ApplianceMenuReveal(
  animation: info.animation,
  below: info.side != RawPopoverSide.above,
  child: ConstrainedBox(
    constraints: BoxConstraints(minWidth: minWidth),
    child: ApplianceMenuPlate(
      maxHeight: info.maxSize.height,
      child: IntrinsicWidth(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: items,
        ),
      ),
    ),
  ),
);

/// The line between two groups of a menu.
Widget applianceMenuSeam(BuildContext context) => Container(
  height: ApplianceSpacing.hair,
  margin: const EdgeInsets.symmetric(
    vertical: ApplianceSpacing.tight,
    horizontal: ApplianceSpacing.small,
  ),
  color: ApplianceTheme.of(context).colors.seamShade,
);

/// The arrow of a submenu.
class _MenuChevron extends StatelessWidget {
  /// An arrow in [color].
  const _MenuChevron({required this.color});

  /// The colour.
  final Color color;

  @override
  Widget build(BuildContext context) =>
      applianceGlyph(context, RawGlyph.chevronEnd, size: 16, color: color);
}

/// A shortcut as small keys: two for "Ctrl+P", three for Apple's "⇧⌘N".
class ApplianceMenuShortcut extends StatelessWidget {
  /// The keys of [keys].
  const ApplianceMenuShortcut(this.keys, {super.key});

  /// The shortcut as text, as `rawShortcutLabel` writes it.
  final String keys;

  /// [keys] in its single keys.
  static List<String> capsOf(String keys) {
    if (keys.length > 1 && keys.contains('+')) {
      final parts = <String>[];
      var start = 0;
      // A `+` that is a key itself ("Ctrl++") stays a cap.
      for (var i = 1; i < keys.length; i++) {
        if (keys[i] == '+' && i > start) {
          parts.add(keys.substring(start, i));
          start = i + 1;
        }
      }
      if (start < keys.length) parts.add(keys.substring(start));
      return parts;
    }
    const apple = {'⌃', '⌥', '⇧', '⌘'};
    final runes = keys.runes.map(String.fromCharCode).toList();
    final mods = runes.takeWhile(apple.contains).toList();
    if (mods.isEmpty) return [keys];
    final rest = runes.skip(mods.length).join();
    return [...mods, if (rest.isNotEmpty) rest];
  }

  @override
  Widget build(BuildContext context) {
    final caps = capsOf(keys);
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        for (final (i, k) in caps.indexed) ...[
          if (i > 0) const SizedBox(width: ApplianceSpacing.nudge),
          ApplianceKbd(Text(k)),
        ],
      ],
    );
  }
}
