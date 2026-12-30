/// The context menu.
library;

import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import 'action_rows.dart' show comicRaisedSurface;
import 'knobs.dart' show ComicSpace;
import 'parts/menu_rows.dart';
import 'theme.dart';

export 'package:ui_core/ui_core.dart' show RawMenuEntry;

/// A menu for [child] that opens with a right click, a long press or the menu
/// key.
///
/// Not everybody finds it, so put its actions in another place too.
///
/// ```dart
/// ComicContextMenu(entries: [RawMenuEntry(label: 'Copy', onPressed: copy)], child: bubble)
/// ```
class ComicContextMenu extends StatelessWidget {
  /// A menu with [entries] for [child].
  const ComicContextMenu({
    super.key,
    required this.entries,
    required this.child,
    this.semanticLabel,
  });

  /// The entries, in order. [RawMenuEntry.divider] is a line between two of
  /// them.
  final List<RawMenuEntry> entries;

  /// What the menu is for.
  final Widget child;

  /// The name for a screen reader.
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final t = ComicTheme.of(context);
    return RawContextMenu(
      semanticLabel: semanticLabel,
      menuChildren: entries,
      itemBuilder: (context, entry, level, states) =>
          comicMenuEntryRow(entry, entries, states),
      dividerBuilder: (context) => Padding(
        padding: const EdgeInsets.symmetric(vertical: ComicSpace.tight),
        child: SizedBox(
          height: t.rule(),
          child: ColoredBox(color: t.colors.divider),
        ),
      ),
      surfaceBuilder: (context, info, rows) => comicRaisedSurface(
        context,
        info.animation,
        info.maxSize,
        rows,
        width: 280,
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
      ..add(StringProperty('semanticLabel', semanticLabel, defaultValue: null));
  }
}
