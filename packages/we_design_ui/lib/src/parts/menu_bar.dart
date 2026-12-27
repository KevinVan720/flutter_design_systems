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
/// has a grey ground.
///
/// Each entry holds its own menu in `RawMenuEntry.children`; a menu can open
/// another. The arrow keys go from one to the next.
///
/// ```dart
/// WeMenuBar(
///   menus: [
///     WeMenuEntry(label: 'File', children: [
///       WeMenuEntry(label: 'New task', shortcut: 'N', onPressed: add),
///     ]),
///   ],
/// )
/// ```
///
/// {@category Navigation}
class WeMenuBar extends StatelessWidget {
  /// A bar of [menus].
  const WeMenuBar({
    super.key,
    required this.menus,
    this.semanticLabel,
    this.style,
  });

  /// The menus, each an entry with entries of its own.
  final List<WeMenuEntry> menus;

  /// The bar's name for a screen reader.
  final String? semanticLabel;

  /// Its look over [WeThemeData.menuStyle]: the menus' ground and
  /// words, the corner and the padding.
  final WeStyle? style;

  @override
  Widget build(BuildContext context) {
    final lined = {
      for (final menu in menus) ...weLinedEntries(menu.children ?? const []),
    };
    return RawMenuBar(
      semanticLabel: semanticLabel,
      menus: menus,
      barBuilder: (context, items) => Wrap(spacing: 2, children: items),
      itemBuilder: (context, entry, level, states) => level == RawMenuLevel.bar
          ? _place(context, entry, states)
          : weMenuEntryRow(
              entry,
              states,
              lined: lined.contains(entry),
              style: style,
            ),
      dividerBuilder: (context) => const WeMenuLine(),
      surfaceBuilder: (context, info, items) =>
          weMenuList(info, items, style: style),
    );
  }

  Widget _place(
    BuildContext context,
    WeMenuEntry entry,
    Set<WidgetState> states,
  ) {
    final part = WePart(context, [
      for (final layer in [style, WeTheme.of(context).menuStyle])
        weItemStyle(layer),
    ], states);
    final c = part.colors;
    final open = states.contains(WidgetState.selected) && !part.isDisabled;
    return WePressable(
      minSize: Size(0, RawTapTargets.of(context).sizeOn().height),
      child: part.surface(
        WeFace(
          fill: open ? c.fill : const Color(0x00000000),
          veil: part.veil,
          radius: part.corners.small,
        ),
        child: ConstrainedBox(
          constraints: BoxConstraints(minHeight: part.smallHeight),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
            child: Center(
              widthFactor: 1,
              heightFactor: 1,
              child: weWords(
                entry.labelWidget ?? Text(entry.label),
                style: part.text(
                  part.type.reading.copyWith(height: 1.4),
                  part.ink(c.ink),
                ),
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
      ..add(DiagnosticsProperty<WeStyle>('style', style, defaultValue: null));
  }
}

/// A menu for [child]: a right click opens it where the pointer is, a long
/// press under the finger, and the keyboard's menu key beside what has the
/// focus.
///
/// Nobody sees that it is there, so put what it holds somewhere else too.
///
/// ```dart
/// WeContextMenu(
///   entries: [
///     WeMenuEntry(label: 'Duplicate', onPressed: duplicate),
///     WeMenuEntry(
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
class WeContextMenu extends StatelessWidget {
  /// A menu of [entries] for [child].
  const WeContextMenu({
    super.key,
    required this.entries,
    this.semanticLabel,
    this.style,
    required this.child,
  });

  /// The menu's rows.
  final List<WeMenuEntry> entries;

  /// The menu's name for a screen reader.
  final String? semanticLabel;

  /// Its look over [WeThemeData.menuStyle]: the ground, the rows' words and
  /// icons, the corner and the padding.
  final WeStyle? style;

  /// What it is for.
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final lined = weLinedEntries(entries);
    return RawContextMenu(
      menuChildren: entries,
      semanticLabel: semanticLabel,
      motion: weOpeningMotion,
      itemBuilder: (context, entry, level, states) => weMenuEntryRow(
        entry,
        states,
        lined: lined.contains(entry),
        style: style,
      ),
      dividerBuilder: (context) => const WeMenuLine(),
      surfaceBuilder: (context, info, items) =>
          weMenuList(info, items, style: style),
      child: child,
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(IntProperty('entries', entries.length))
      ..add(DiagnosticsProperty<WeStyle>('style', style, defaultValue: null));
  }
}
