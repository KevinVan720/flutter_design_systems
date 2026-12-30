/// Gloss's context menu: [GlossContextMenu].
library;

import 'package:flutter/foundation.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:ui_core/ui_core.dart';

import 'parts/glyph.dart' show GlossRoleIcon;
import 'parts/menu_parts.dart' show glossIconColumn, glossMenuOf;
import 'popovers.dart' show GlossMenuPanel, GlossMenuRow, glossPanelArrival;
import 'surface.dart' show GlossEngravedLine;
import 'theme.dart';

export 'package:ui_core/ui_core.dart' show RawMenuEntry;

/// A menu for [child], opened with a right click, a long press, Shift+F10 or
/// the menu key.
///
/// ```dart
/// GlossContextMenu(entries: [RawMenuEntry(label: 'Copy', onPressed: copy)], child: bubble)
/// ```
class GlossContextMenu extends StatelessWidget {
  /// A menu of [entries] for [child].
  const GlossContextMenu({
    super.key,
    required this.entries,
    required this.child,
    this.semanticLabel,
  });

  /// The rows, in order; [RawMenuEntry.divider] is a line between them.
  final List<RawMenuEntry> entries;

  /// What the menu is for.
  final Widget child;

  /// The name for a screen reader.
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) => RawContextMenu(
    semanticLabel: semanticLabel,
    menuChildren: entries,
    motion: RawMotion.spring(
      dampingRatio: GlossTheme.of(context).motion.panelSpring.dampingRatio,
      stiffness: GlossTheme.of(context).motion.panelSpring.stiffness,
    ),
    itemBuilder: (context, entry, level, states) => GlossMenuRow(
      label: entry.labelWidget ?? Text(entry.label),
      states: {...states, if (!entry.enabled) WidgetState.disabled},
      icon: glossIconColumn(entry.leading, [
        for (final other in glossMenuOf(entry, entries)) other.leading,
      ]),
      trailing: entry.isSubmenu
          ? const GlossRoleIcon(
              LucideIcons.chevronRight,
              role: RawGlyph.chevronEnd,
            )
          : entry.shortcut == null
          ? null
          : Text(entry.shortcut!),
      isDestructiveAction: entry.isDestructiveAction,
      checked: entry.checked ?? false,
    ),
    dividerBuilder: (context) => const Padding(
      padding: EdgeInsets.symmetric(vertical: GlossSpacing.tight),
      child: GlossEngravedLine(),
    ),
    surfaceBuilder: (context, info, rows) => glossPanelArrival(
      info,
      GlossMenuPanel(
        maxHeight: info.maxSize.height.clamp(120.0, 360.0),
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

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(IterableProperty<RawMenuEntry>('entries', entries))
      ..add(StringProperty('semanticLabel', semanticLabel, defaultValue: null));
  }
}
