import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../face/face.dart';
import '../theme/motion.dart';
import '../theme/style.dart';
import '../theme/theme.dart';
import 'common.dart';
import 'select.dart';

/// The menus of a desktop app in a row, such as File, Edit and View. For a menu
/// inside a menu, use `RawMenuEntry.children`.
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
  /// A bar with [menus].
  const HyperMenuBar({
    super.key,
    required this.menus,
    this.semanticLabel,
    this.style,
  });

  /// The menus, each with its entries.
  final List<HyperMenuEntry> menus;

  /// The name for a screen reader.
  final String? semanticLabel;

  /// Its style, over [HyperThemeData.menuStyle]: the background and the text of
  /// the menus, the corners and the space inside.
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

/// A menu for [child] that opens with a right click, a long press, or the menu
/// key of a keyboard. Nobody can see that it is there, so offer its actions
/// elsewhere too.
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
  /// A menu with [entries] for [child].
  const HyperContextMenu({
    super.key,
    required this.entries,
    this.semanticLabel,
    this.style,
    required this.child,
  });

  /// The entries of the menu.
  final List<HyperMenuEntry> entries;

  /// The name for a screen reader.
  final String? semanticLabel;

  /// Its style, over [HyperThemeData.menuStyle]: the background, the text and
  /// the icons of the entries, the corners and the space inside.
  final HyperStyle? style;

  /// What the menu is for.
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
