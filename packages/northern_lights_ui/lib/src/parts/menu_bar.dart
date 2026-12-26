import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../light/face.dart';
import '../theme/style.dart';
import '../theme/theme.dart';
import 'common.dart';
import 'select.dart';

/// The menus of a desktop app in a row: File, Edit, View. The one that is open
/// is lit from below.
///
/// Each entry holds its own menu in `RawMenuEntry.children`; a menu can open
/// another. The arrow keys go from one to the next.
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
  /// A bar of [menus].
  const AuroraMenuBar({
    super.key,
    required this.menus,
    this.semanticLabel,
    this.style,
  });

  /// The menus, each an entry with entries of its own.
  final List<AuroraMenuEntry> menus;

  /// The bar's name for a screen reader.
  final String? semanticLabel;

  /// Its look over [AuroraThemeData.menuStyle]: the light, the menus' faces
  /// and words, the corner and the padding.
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

/// A menu for [child]: a right click opens it where the pointer is, a long
/// press under the finger, and the keyboard's menu key beside what has the
/// focus.
///
/// Nobody sees that it is there, so put what it holds somewhere else too.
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
  /// A menu of [entries] for [child].
  const AuroraContextMenu({
    super.key,
    required this.entries,
    this.semanticLabel,
    this.style,
    required this.child,
  });

  /// The menu's rows.
  final List<AuroraMenuEntry> entries;

  /// The menu's name for a screen reader.
  final String? semanticLabel;

  /// Its look over [AuroraThemeData.menuStyle]: the face, the rows' words and
  /// icons, the corner and the padding.
  final AuroraStyle? style;

  /// What it is for.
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
