import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../light/face.dart';
import '../theme/style.dart';
import '../theme/theme.dart';
import 'button.dart' show backlitChosenLamp;
import 'common.dart';
import 'select.dart';

/// The menus of a desktop app in a row: File, Edit, View. The one that is open
/// has a lamp behind it.
///
/// Each entry holds its own menu in `RawMenuEntry.children`; a menu can open
/// another. The arrow keys go from one to the next.
///
/// ```dart
/// BacklitMenuBar(
///   menus: [
///     BacklitMenuEntry(label: 'File', children: [
///       BacklitMenuEntry(label: 'New task', shortcut: 'N', onPressed: add),
///     ]),
///   ],
/// )
/// ```
///
/// {@category Navigation}
class BacklitMenuBar extends StatelessWidget {
  /// A bar of [menus].
  const BacklitMenuBar({
    super.key,
    required this.menus,
    this.semanticLabel,
    this.style,
  });

  /// The menus, each an entry with entries of its own.
  final List<BacklitMenuEntry> menus;

  /// The bar's name for a screen reader.
  final String? semanticLabel;

  /// Its look over [BacklitThemeData.menuStyle]: the light, the menus' faces
  /// and words, the corner and the padding.
  final BacklitStyle? style;

  @override
  Widget build(BuildContext context) => RawMenuBar(
    semanticLabel: semanticLabel,
    menus: menus,
    barBuilder: (context, items) => Wrap(spacing: 4, children: items),
    itemBuilder: (context, entry, level, states) => level == RawMenuLevel.bar
        ? _place(context, entry, states)
        : backlitMenuEntryRow(entry, states, icons: false, style: style),
    dividerBuilder: (context) => const BacklitMenuLine(),
    surfaceBuilder: (context, info, items) =>
        backlitMenuList(info, items, style: style),
  );

  Widget _place(
    BuildContext context,
    BacklitMenuEntry entry,
    Set<WidgetState> states,
  ) {
    final part = BacklitPart(context, [
      for (final layer in [style, BacklitTheme.of(context).menuStyle])
        backlitItemStyle(layer),
    ], states);
    final c = part.colors;
    final open = states.contains(WidgetState.selected) && !part.isDisabled;
    return BacklitPressable(
      minSize: Size(0, RawTapTargets.of(context).sizeOn().height),
      child: part.surface(
        BacklitFace(
          fill: part.raised,
          radius: 18,
          gap: 6,
          opacity: open || part.isOver || part.isFocused ? 1 : 0,
          lamp: open && !part.isPlain ? backlitChosenLamp : null,
          edge: open && part.isPlain ? c.ink : null,
        ),
        child: ConstrainedBox(
          constraints: BoxConstraints(minHeight: part.isTouch ? 42 : 36),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 6),
            child: Center(
              widthFactor: 1,
              heightFactor: 1,
              child: backlitWords(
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
        DiagnosticsProperty<BacklitStyle>('style', style, defaultValue: null),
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
/// BacklitContextMenu(
///   entries: [
///     BacklitMenuEntry(label: 'Duplicate', onPressed: duplicate),
///     BacklitMenuEntry(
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
class BacklitContextMenu extends StatelessWidget {
  /// A menu of [entries] for [child].
  const BacklitContextMenu({
    super.key,
    required this.entries,
    this.semanticLabel,
    this.style,
    required this.child,
  });

  /// The menu's rows.
  final List<BacklitMenuEntry> entries;

  /// The menu's name for a screen reader.
  final String? semanticLabel;

  /// Its look over [BacklitThemeData.menuStyle]: the face, the rows' words and
  /// icons, the corner and the padding.
  final BacklitStyle? style;

  /// What it is for.
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final icons = entries.any((entry) => entry.leading != null);
    return RawContextMenu(
      menuChildren: entries,
      semanticLabel: semanticLabel,
      motion: backlitOpeningMotion,
      itemBuilder: (context, entry, level, states) => backlitMenuEntryRow(
        entry,
        states,
        icons: icons && level == RawMenuLevel.menu,
        style: style,
      ),
      dividerBuilder: (context) => const BacklitMenuLine(),
      surfaceBuilder: (context, info, items) =>
          backlitMenuList(info, items, style: style, lit: false),
      child: child,
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(IntProperty('entries', entries.length))
      ..add(
        DiagnosticsProperty<BacklitStyle>('style', style, defaultValue: null),
      );
  }
}
