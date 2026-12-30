import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../light/face.dart';
import '../theme/style.dart';
import '../theme/theme.dart';
import 'common.dart';
import 'select.dart';

/// The menus of a desktop app in a row, such as File, Edit and View. For a menu
/// inside a menu, use `RawMenuEntry.children`.
///
/// ```dart
/// AuroraMenuBar(
///   menus: [
///     AuroraMenuEntry(label: 'File', children: [
///       AuroraMenuEntry(label: 'New task', shortcut: 'N', onPressed: add),
///     ]),
///   ],
/// )
/// ```
///
/// {@category Navigation}
class AuroraMenuBar extends StatelessWidget {
  /// A bar with [menus].
  const AuroraMenuBar({
    super.key,
    required this.menus,
    this.semanticLabel,
    this.style,
  });

  /// The menus, each with its entries.
  final List<AuroraMenuEntry> menus;

  /// The name for a screen reader.
  final String? semanticLabel;

  /// Its style, over [AuroraThemeData.menuStyle]: the light, the background and
  /// the text of the menus, the corners and the space inside.
  final AuroraStyle? style;

  @override
  Widget build(BuildContext context) => RawMenuBar(
    semanticLabel: semanticLabel,
    menus: menus,
    barBuilder: (context, items) => Wrap(spacing: 2, children: items),
    itemBuilder: (context, entry, level, states) => level == RawMenuLevel.bar
        ? _place(context, entry, states)
        : auroraMenuEntryRow(entry, states, icons: false, style: style),
    dividerBuilder: (context) => const AuroraMenuLine(),
    surfaceBuilder: (context, info, items) =>
        auroraMenuList(info, items, style: style),
  );

  Widget _place(
    BuildContext context,
    AuroraMenuEntry entry,
    Set<WidgetState> states,
  ) {
    final part = AuroraPart(context, [
      for (final layer in [style, AuroraTheme.of(context).menuStyle])
        auroraItemStyle(layer),
    ], states);
    final c = part.colors;
    final open = states.contains(WidgetState.selected) && !part.isDisabled;
    return AuroraPressable(
      minSize: Size(0, RawTapTargets.of(context).sizeOn().height),
      child: part.surface(
        AuroraFace(
          fill: open && part.isPlain
              ? c.chosen
              : part.isOver
              ? part.raisedOver
              : c.raised,
          radius: 11,
          opacity: open || part.isOver || part.isFocused ? 1 : 0,
          flare: open && !part.isPlain
              ? const AuroraFlare(strength: 0.62, width: 0.7, height: 14)
              : null,
        ),
        child: ConstrainedBox(
          constraints: BoxConstraints(minHeight: part.isTouch ? 40 : 30),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
            child: Center(
              widthFactor: 1,
              heightFactor: 1,
              child: auroraWords(
                entry.labelWidget ?? Text(entry.label),
                style: part.text(part.theme.textTheme.label, part.ink(c.ink)),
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
        DiagnosticsProperty<AuroraStyle>('style', style, defaultValue: null),
      );
  }
}

/// A menu for [child] that opens with a right click, a long press, or the menu
/// key of a keyboard. Nobody can see that it is there, so offer its actions
/// elsewhere too.
///
/// ```dart
/// AuroraContextMenu(
///   entries: [
///     AuroraMenuEntry(label: 'Duplicate', onPressed: duplicate),
///     AuroraMenuEntry(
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
class AuroraContextMenu extends StatelessWidget {
  /// A menu with [entries] for [child].
  const AuroraContextMenu({
    super.key,
    required this.entries,
    this.semanticLabel,
    this.style,
    required this.child,
  });

  /// The entries of the menu.
  final List<AuroraMenuEntry> entries;

  /// The name for a screen reader.
  final String? semanticLabel;

  /// Its style, over [AuroraThemeData.menuStyle]: the background, the text and
  /// the icons of the entries, the corners and the space inside.
  final AuroraStyle? style;

  /// What the menu is for.
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final icons = entries.any((entry) => entry.leading != null);
    return RawContextMenu(
      menuChildren: entries,
      semanticLabel: semanticLabel,
      motion: auroraOpeningMotion,
      itemBuilder: (context, entry, level, states) => auroraMenuEntryRow(
        entry,
        states,
        icons: icons && level == RawMenuLevel.menu,
        style: style,
      ),
      dividerBuilder: (context) => const AuroraMenuLine(),
      surfaceBuilder: (context, info, items) =>
          auroraMenuList(info, items, style: style, lit: false),
      child: child,
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(IntProperty('entries', entries.length))
      ..add(
        DiagnosticsProperty<AuroraStyle>('style', style, defaultValue: null),
      );
  }
}
