import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../face/face.dart';
import '../theme/motion.dart';
import '../theme/style.dart';
import '../theme/theme.dart';
import 'common.dart';
import 'select.dart';

/// The menus of a desktop app in a row: File, Edit, View. The one that is open
/// is grey.
///
/// Each entry holds its own menu in `RawMenuEntry.children`; a menu can open
/// another. The arrow keys go from one to the next.
///
/// ```dart
/// HyperMenuBar(
///   menus: [
///     HyperMenuEntry(label: 'File', children: [
///       HyperMenuEntry(label: 'New task', shortcut: 'N', onPressed: add),
///     ]),
///   ],
/// )
/// ```
///
/// {@category Navigation}
class HyperMenuBar extends StatelessWidget {
  /// A bar of [menus].
  const HyperMenuBar({
    super.key,
    required this.menus,
    this.semanticLabel,
    this.style,
  });

  /// The menus, each an entry with entries of its own.
  final List<HyperMenuEntry> menus;

  /// The bar's name for a screen reader.
  final String? semanticLabel;

  /// Its look over [HyperThemeData.menuStyle]: the levers, the menus'
  /// faces and words, the corner and the padding.
  final HyperStyle? style;

  @override
  Widget build(BuildContext context) => RawMenuBar(
    semanticLabel: semanticLabel,
    menus: menus,
    barBuilder: (context, items) => Wrap(spacing: 2, children: items),
    itemBuilder: (context, entry, level, states) => level == RawMenuLevel.bar
        ? _place(context, entry, states)
        : hyperMenuEntryRow(entry, states, icons: false, style: style),
    dividerBuilder: (context) => const HyperMenuLine(),
    surfaceBuilder: (context, info, items) =>
        hyperMenuList(info, items, style: style),
  );

  Widget _place(
    BuildContext context,
    HyperMenuEntry entry,
    Set<WidgetState> states,
  ) {
    final part = HyperPart(context, [
      for (final layer in [style, HyperTheme.of(context).menuStyle])
        hyperItemStyle(layer),
    ], states);
    final c = part.colors;
    final open = states.contains(WidgetState.selected) && !part.isDisabled;
    return HyperPressable(
      minSize: Size(0, RawTapTargets.of(context).sizeOn().height),
      child: part.surface(
        HyperFace(
          fill: c.wash.withValues(alpha: open ? 0.06 : 0),
          radius: 12,
          smooth: HyperFace.soft,
        ),
        child: ConstrainedBox(
          constraints: BoxConstraints(minHeight: part.height(36)),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
            child: Center(
              widthFactor: 1,
              heightFactor: 1,
              child: hyperWords(
                entry.labelWidget ?? Text(entry.label),
                style: part.text(part.theme.textTheme.control, part.ink(c.ink)),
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
        DiagnosticsProperty<HyperStyle>('style', style, defaultValue: null),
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
/// HyperContextMenu(
///   entries: [
///     HyperMenuEntry(label: 'Duplicate', onPressed: duplicate),
///     HyperMenuEntry(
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
class HyperContextMenu extends StatelessWidget {
  /// A menu of [entries] for [child].
  const HyperContextMenu({
    super.key,
    required this.entries,
    this.semanticLabel,
    this.style,
    required this.child,
  });

  /// The menu's rows.
  final List<HyperMenuEntry> entries;

  /// The menu's name for a screen reader.
  final String? semanticLabel;

  /// Its look over [HyperThemeData.menuStyle]: the face, the rows' words and
  /// icons, the corner and the padding.
  final HyperStyle? style;

  /// What it is for.
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final icons = entries.any((entry) => entry.leading != null);
    return RawContextMenu(
      menuChildren: entries,
      semanticLabel: semanticLabel,
      motion: HyperMotion.menu,
      closeMotion: HyperMotion.menuOut,
      // A tap beside it closes it and does nothing else.
      consumeOutsideTaps: true,
      itemBuilder: (context, entry, level, states) => hyperMenuEntryRow(
        entry,
        states,
        icons: icons && level == RawMenuLevel.menu,
        style: style,
      ),
      dividerBuilder: (context) => const HyperMenuLine(),
      surfaceBuilder: (context, info, items) =>
          hyperMenuList(info, items, style: style),
      child: child,
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(IntProperty('entries', entries.length))
      ..add(
        DiagnosticsProperty<HyperStyle>('style', style, defaultValue: null),
      );
  }
}
