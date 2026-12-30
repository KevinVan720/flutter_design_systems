import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../surface/face.dart';
import '../theme/style.dart';
import '../theme/theme.dart';
import 'common.dart';
import 'opening.dart';
import 'select.dart';

/// The menus of a desktop app in a row, such as File, Edit and View. For a menu
/// inside a menu, use `RawMenuEntry.children`.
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
  /// A bar with [menus].
  const NothingMenuBar({
    super.key,
    required this.menus,
    this.semanticLabel,
    this.style,
  });

  /// The menus, each with its entries.
  final List<NothingMenuEntry> menus;

  /// The name for a screen reader.
  final String? semanticLabel;

  /// Its style, over [NothingThemeData.menuStyle]: the background and the text
  /// of the menus, the corners and the space inside.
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

/// A menu for [child] that opens with a right click, a long press, or the menu
/// key of a keyboard. Nobody can see that it is there, so offer its actions
/// elsewhere too.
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
  /// A menu with [entries] for [child].
  const NothingContextMenu({
    super.key,
    required this.entries,
    this.semanticLabel,
    this.style,
    required this.child,
  });

  /// The entries of the menu.
  final List<NothingMenuEntry> entries;

  /// The name for a screen reader.
  final String? semanticLabel;

  /// Its style, over [NothingThemeData.menuStyle]: the background, the text and
  /// the icons of the entries, the corners and the space inside.
  final NothingStyle? style;

  /// What the menu is for.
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
