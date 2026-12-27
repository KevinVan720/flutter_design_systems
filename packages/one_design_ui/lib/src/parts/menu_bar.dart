import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../face/face.dart';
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
/// OneMenuBar(
///   menus: [
///     OneMenuEntry(label: 'File', children: [
///       OneMenuEntry(label: 'New task', shortcut: 'N', onPressed: add),
///     ]),
///   ],
/// )
/// ```
///
/// {@category Navigation}
class OneMenuBar extends StatelessWidget {
  /// A bar of [menus].
  const OneMenuBar({
    super.key,
    required this.menus,
    this.semanticLabel,
    this.style,
  });

  /// The menus, each an entry with entries of its own.
  final List<OneMenuEntry> menus;

  /// The bar's name for a screen reader.
  final String? semanticLabel;

  /// Its look over [OneThemeData.menuStyle]: the levers, the menus'
  /// faces and words, the corner and the padding.
  final OneStyle? style;

  @override
  Widget build(BuildContext context) => RawMenuBar(
    semanticLabel: semanticLabel,
    menus: menus,
    barBuilder: (context, items) => Wrap(spacing: 2, children: items),
    itemBuilder: (context, entry, level, states) => level == RawMenuLevel.bar
        ? _place(context, entry, states)
        : oneMenuEntryRow(entry, states, icons: false, style: style),
    dividerBuilder: (context) => const OneMenuLine(),
    surfaceBuilder: (context, info, items) =>
        oneMenuList(info, items, style: style),
  );

  Widget _place(
    BuildContext context,
    OneMenuEntry entry,
    Set<WidgetState> states,
  ) {
    final part = OnePart(context, [
      for (final layer in [style, OneTheme.of(context).menuStyle])
        oneItemStyle(layer),
    ], states);
    final c = part.colors;
    final open = states.contains(WidgetState.selected) && !part.isDisabled;
    return OnePressable(
      minSize: Size(0, RawTapTargets.of(context).sizeOn().height),
      child: part.surface(
        OneFace(
          fill: c.wash.withValues(alpha: open ? 0.06 : 0),
          radius: 12,
          smooth: OneFace.running,
        ),
        child: ConstrainedBox(
          constraints: BoxConstraints(minHeight: part.height(36)),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
            child: Center(
              widthFactor: 1,
              heightFactor: 1,
              child: oneWords(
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
      ..add(DiagnosticsProperty<OneStyle>('style', style, defaultValue: null));
  }
}

/// A menu for [child]: a right click opens it where the pointer is, a long
/// press under the finger, and the keyboard's menu key beside what has the
/// focus.
///
/// Nobody sees that it is there, so put what it holds somewhere else too.
///
/// ```dart
/// OneContextMenu(
///   entries: [
///     OneMenuEntry(label: 'Duplicate', onPressed: duplicate),
///     OneMenuEntry(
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
class OneContextMenu extends StatelessWidget {
  /// A menu of [entries] for [child].
  const OneContextMenu({
    super.key,
    required this.entries,
    this.semanticLabel,
    this.style,
    required this.child,
  });

  /// The menu's rows.
  final List<OneMenuEntry> entries;

  /// The menu's name for a screen reader.
  final String? semanticLabel;

  /// Its look over [OneThemeData.menuStyle]: the face, the rows' words and
  /// icons, the corner and the padding.
  final OneStyle? style;

  /// What it is for.
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final icons = entries.any((entry) => entry.leading != null);
    return RawContextMenu(
      menuChildren: entries,
      semanticLabel: semanticLabel,
      motion: oneOpeningMotion,
      itemBuilder: (context, entry, level, states) => oneMenuEntryRow(
        entry,
        states,
        icons: icons && level == RawMenuLevel.menu,
        style: style,
      ),
      dividerBuilder: (context) => const OneMenuLine(),
      surfaceBuilder: (context, info, items) =>
          oneMenuList(info, items, style: style),
      child: child,
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(IntProperty('entries', entries.length))
      ..add(DiagnosticsProperty<OneStyle>('style', style, defaultValue: null));
  }
}
