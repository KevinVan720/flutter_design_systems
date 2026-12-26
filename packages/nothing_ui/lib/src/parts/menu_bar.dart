import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../surface/face.dart';
import '../theme/style.dart';
import '../theme/theme.dart';
import 'common.dart';
import 'opening.dart';
import 'select.dart';

/// The menus of a desktop app in a row: File, Edit, View. The one that is open
/// has a face.
///
/// Each entry holds its own menu in `RawMenuEntry.children`; a menu can open
/// another. The arrow keys go from one to the next.
///
/// ```dart
/// NothingMenuBar(
///   menus: [
///     NothingMenuEntry(label: 'File', children: [
///       NothingMenuEntry(label: 'New task', shortcut: 'N', onPressed: add),
///     ]),
///   ],
/// )
/// ```
///
/// {@category Navigation}
class NothingMenuBar extends StatelessWidget {
  /// A bar of [menus].
  const NothingMenuBar({
    super.key,
    required this.menus,
    this.semanticLabel,
    this.style,
  });

  /// The menus, each an entry with entries of its own.
  final List<NothingMenuEntry> menus;

  /// The bar's name for a screen reader.
  final String? semanticLabel;

  /// Its look over [NothingThemeData.menuStyle]: the menus' faces and
  /// words, the corner and the padding.
  final NothingStyle? style;

  @override
  Widget build(BuildContext context) {
    final kept = {
      for (final menu in menus)
        ...nothingRowsWithRoom(menu.children ?? const []),
    };
    return RawMenuBar(
      semanticLabel: semanticLabel,
      menus: menus,
      barBuilder: (context, items) => Wrap(spacing: 2, children: items),
      itemBuilder: (context, entry, level, states) => level == RawMenuLevel.bar
          ? _place(context, entry, states)
          : nothingMenuEntryRow(
              entry,
              states,
              keepsRoom: kept.contains(entry),
              style: style,
            ),
      dividerBuilder: (context) => const NothingMenuLine(),
      surfaceBuilder: (context, info, items) =>
          nothingMenuList(info, items, style: style),
    );
  }

  Widget _place(
    BuildContext context,
    NothingMenuEntry entry,
    Set<WidgetState> states,
  ) {
    final part = NothingPart(context, [
      for (final layer in [style, NothingTheme.of(context).menuStyle])
        nothingItemStyle(layer),
    ], states);
    final c = part.colors;
    final open = states.contains(WidgetState.selected) && !part.isDisabled;
    return NothingPressable(
      minSize: Size(0, RawTapTargets.of(context).sizeOn().height),
      child: part.surface(
        NothingFace(
          fill: open ? c.disc : part.veil,
          radius: part.corners.control,
        ),
        child: ConstrainedBox(
          constraints: BoxConstraints(minHeight: part.isCompact ? 32 : 40),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 5),
            child: Center(
              widthFactor: 1,
              heightFactor: 1,
              child: nothingWords(
                entry.labelWidget ?? Text(entry.label),
                style: part.text(part.type.label, part.ink(c.ink)),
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
      ..add(IntProperty('menus', menus.length))
      ..add(
        DiagnosticsProperty<NothingStyle>('style', style, defaultValue: null),
      );
  }
}

/// A menu for [child]: a right click opens it where the pointer is, a long
/// press under the finger, and the keyboard's menu key beside what has the
/// focus.
///
/// Nobody sees that it is there, so put what it holds somewhere else too.
///
/// ```dart
/// NothingContextMenu(
///   entries: [
///     NothingMenuEntry(label: 'Duplicate', onPressed: duplicate),
///     NothingMenuEntry(
///       label: 'Delete',
///       isDestructiveAction: true,
///       onPressed: delete,
///     ),
///   ],
///   child: row,
/// )
/// ```
///
/// {@category Overlays}
class NothingContextMenu extends StatelessWidget {
  /// A menu of [entries] for [child].
  const NothingContextMenu({
    super.key,
    required this.entries,
    this.semanticLabel,
    this.style,
    required this.child,
  });

  /// The menu's rows.
  final List<NothingMenuEntry> entries;

  /// The menu's name for a screen reader.
  final String? semanticLabel;

  /// Its look over [NothingThemeData.menuStyle]: the face, the rows' words and
  /// icons, the corner and the padding.
  final NothingStyle? style;

  /// What it is for.
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final kept = nothingRowsWithRoom(entries);
    return RawContextMenu(
      menuChildren: entries,
      semanticLabel: semanticLabel,
      motion: nothingOpeningMotion,
      itemBuilder: (context, entry, level, states) => nothingMenuEntryRow(
        entry,
        states,
        keepsRoom: kept.contains(entry),
        style: style,
      ),
      dividerBuilder: (context) => const NothingMenuLine(),
      surfaceBuilder: (context, info, items) =>
          nothingMenuList(info, items, style: style),
      child: child,
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(IntProperty('entries', entries.length))
      ..add(
        DiagnosticsProperty<NothingStyle>('style', style, defaultValue: null),
      );
  }
}
