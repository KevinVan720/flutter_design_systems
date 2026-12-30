import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../surface/face.dart';
import '../theme/style.dart';
import '../theme/theme.dart';
import 'common.dart';
import 'dropdown.dart';
import 'opening.dart';

/// The menu bar of a desktop app, such as File, Edit and View.
///
/// While a menu is open, the pointer and the arrow keys open the one beside it.
///
/// ```dart
/// AntMenuBar(
///   menus: [
///     AntDropdownItem(
///       label: 'File',
///       children: [AntDropdownItem(label: 'New', onPressed: create)],
///     ),
///   ],
/// )
/// ```
///
/// {@category Navigation}
class AntMenuBar extends StatelessWidget {
  /// A menu bar with [menus].
  const AntMenuBar({
    super.key,
    required this.menus,
    this.semanticLabel,
    this.style,
  });

  /// The menus. The entries of each are its `children`.
  final List<AntDropdownItem> menus;

  /// The name for a screen reader.
  final String? semanticLabel;

  /// The style of the menus, over [AntThemeData.dropdownStyle].
  final AntStyle? style;

  @override
  Widget build(BuildContext context) {
    // Room for icons in all the rows of a menu where one has an icon.
    final icons = {
      for (final menu in menus)
        for (final entry in menu.children ?? const <RawMenuEntry>[])
          entry: menu.children!.any((other) => other.leading != null),
    };
    return RawMenuBar(
      semanticLabel: semanticLabel,
      menus: menus,
      barBuilder: (context, items) => Wrap(children: items),
      itemBuilder: (context, entry, level, states) => level == RawMenuLevel.bar
          ? _place(context, entry, states)
          : AntRow.item(
              entry,
              states: states,
              icons: icons[entry] ?? false,
              style: style,
            ),
      dividerBuilder: (context) => const AntMenuLine(),
      surfaceBuilder: (context, info, items) =>
          AntMenuPiece(info: info, style: style, rows: items),
    );
  }

  Widget _place(
    BuildContext context,
    RawMenuEntry entry,
    Set<WidgetState> states,
  ) {
    final part = AntPart(context, const [], states);
    final c = part.colors;
    final open = states.contains(WidgetState.selected) && !part.isDisabled;
    return AntPressable(
      child: part.surface(
        AntFace(
          fill: open || part.isPressed
              ? c.fill
              : part.isHovered && !part.isDisabled
              ? c.fillTertiary
              : c.fillTertiary.withValues(alpha: 0),
          radius: part.corners.base,
        ),
        child: ConstrainedBox(
          constraints: BoxConstraints(minHeight: part.height),
          child: Padding(
            padding: EdgeInsets.symmetric(horizontal: part.metrics.sm),
            child: Center(
              widthFactor: 1,
              heightFactor: 1,
              child: DefaultTextStyle(
                style: part.type.base.copyWith(color: part.inkOwn),
                child: entry.labelWidget ?? Text(entry.label),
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
      ..add(StringProperty('semanticLabel', semanticLabel, defaultValue: null))
      ..add(DiagnosticsProperty<AntStyle>('style', style, defaultValue: null));
  }
}

/// A menu of actions for [child]. It opens with a right click or the menu key,
/// and on a phone with a long press as a sheet at the bottom.
///
/// ```dart
/// AntContextMenu(
///   items: [AntDropdownItem(label: 'Rename', onPressed: rename)],
///   child: const AntListItem(title: Text('Harbour film')),
/// )
/// ```
///
/// {@category Overlays}
class AntContextMenu extends StatelessWidget {
  /// A menu with [items] for [child].
  const AntContextMenu({
    super.key,
    required this.items,
    this.semanticLabel,
    this.style,
    required this.child,
  });

  /// The entries, in order.
  final List<AntDropdownItem> items;

  /// The name for a screen reader.
  final String? semanticLabel;

  /// The style of the menu on a desktop, over [AntThemeData.dropdownStyle].
  final AntStyle? style;

  /// The widget that has the menu.
  final Widget child;

  @override
  Widget build(BuildContext context) {
    if (AntTheme.of(context).isMobile) {
      void show() =>
          antShowActions(context, items, semanticLabel: semanticLabel);
      return Semantics(
        onLongPress: show,
        child: GestureDetector(
          excludeFromSemantics: true,
          onLongPress: show,
          onSecondaryTap: show,
          child: child,
        ),
      );
    }
    final icons = items.any((item) => item.leading != null);
    return RawContextMenu(
      menuChildren: items,
      semanticLabel: semanticLabel,
      motion: antPopoverMotion,
      itemBuilder: (context, entry, level, states) =>
          AntRow.item(entry, states: states, icons: icons, style: style),
      dividerBuilder: (context) => const AntMenuLine(),
      surfaceBuilder: (context, info, items) =>
          AntMenuPiece(info: info, style: style, rows: items),
      child: child,
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(IntProperty('items', items.length))
      ..add(DiagnosticsProperty<AntStyle>('style', style, defaultValue: null));
  }
}
