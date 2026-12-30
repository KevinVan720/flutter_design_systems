import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../../knobs.dart' show civicSpringOf;
import '../../parts/menu_row.dart';
import '../../theme.dart';
import 'menu.dart';

export 'package:ui_core/ui_core.dart' show RawMenuEntry;

/// A menu for [child] that opens with a right click, a long press or the menu key.
///
/// Not everybody finds it, so put its commands in another place too.
///
/// ```dart
/// CivicContextMenu(entries: [RawMenuEntry(label: 'Copy', onPressed: copy)], child: const Text('Permit 4471'))
/// ```
class CivicContextMenu extends StatelessWidget {
  /// A menu with [entries] for [child].
  const CivicContextMenu({
    super.key,
    required this.entries,
    required this.child,
    this.semanticLabel,
    this.style,
  });

  /// The commands, in order; [RawMenuEntry.divider] is a line between two groups.
  final List<RawMenuEntry> entries;

  /// What the menu is for.
  final Widget child;

  /// The name of the menu for a screen reader.
  final String? semanticLabel;

  /// Its style; see [CivicMenu.style].
  final CivicStyle? style;

  @override
  Widget build(BuildContext context) {
    final spring = civicSpringOf(context.civicTheme.motion.state);
    final glyphs = entries.any((e) => e.leading != null);
    return RawContextMenu(
      motion: RawMotion.spring(
        dampingRatio: spring.dampingRatio,
        stiffness: spring.stiffness,
      ),
      semanticLabel: semanticLabel,
      menuChildren: entries,
      itemBuilder: (context, entry, level, states) => CivicMenuRow(
        label: entry.label,
        labelWidget: entry.labelWidget,
        states: states,
        icon: entry.leading,
        glyphColumn: glyphs,
        trailing: entry.shortcut,
        checked: entry.checked ?? false,
        destructive: entry.isDestructiveAction,
        style: style,
      ),
      dividerBuilder: (context) => CivicMenuDivider(style: style),
      surfaceBuilder: (context, info, rows) => civicRise(
        animation: info.animation,
        fromAbove: info.side == RawPopoverSide.below,
        child: CivicMenuPanel(
          style: style,
          child: ConstrainedBox(
            constraints: BoxConstraints(maxHeight: info.maxSize.height),
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: rows,
              ),
            ),
          ),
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
      ..add(IntProperty('entries', entries.length))
      ..add(StringProperty('semanticLabel', semanticLabel, defaultValue: null))
      ..add(
        DiagnosticsProperty<CivicStyle>('style', style, defaultValue: null),
      );
  }
}
