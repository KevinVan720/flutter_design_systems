import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../surface/face.dart';
import '../theme/scale.dart';
import '../theme/style.dart';
import '../theme/theme.dart';
import 'common.dart';
import 'menu.dart';
import 'opening.dart';

/// The menu bar of a desktop app, such as File, Edit and View.
///
/// The rows of a menu are the `children` of its entry, and can have `children`
/// themselves for a submenu.
///
/// ```dart
/// SpectrumMenuBar(
///   menus: [
///     SpectrumMenuEntry(label: 'File', children: [
///       SpectrumMenuEntry(label: 'New task', shortcut: 'N', onPressed: add),
///     ]),
///   ],
/// )
/// ```
///
/// {@category Navigation}
class SpectrumMenuBar extends StatelessWidget {
  /// A menu bar with [menus].
  const SpectrumMenuBar({
    super.key,
    required this.menus,
    this.semanticLabel,
    this.style,
  });

  /// The menus, in order.
  final List<SpectrumMenuEntry> menus;

  /// The name for a screen reader.
  final String? semanticLabel;

  /// The style of the menus, over [SpectrumThemeData.menuStyle]. The bar uses
  /// only its `foregroundColor` and `textStyle`.
  ///
  /// Doesn't use `minimumSize` and `mouseCursor`.
  final SpectrumStyle? style;

  @override
  Widget build(BuildContext context) {
    // One column of ticks and icons for all the rows of a menu.
    final columns = {
      for (final menu in menus)
        for (final entry in menu.children ?? const <RawMenuEntry>[])
          entry: SpectrumMenuColumns.of(menu.children!),
    };
    return RawMenuBar(
      semanticLabel: semanticLabel,
      menus: menus,
      barBuilder: (context, items) => RawWrap(spacing: 2, children: items),
      itemBuilder: (context, entry, level, states) => level == RawMenuLevel.bar
          ? _place(context, entry, states)
          : _row(entry, states, columns[entry]),
      dividerBuilder: (context) => const SpectrumMenuLine(size: SpectrumSize.m),
      surfaceBuilder: (context, info, items) =>
          SpectrumMenuPiece(info: info, style: style, rows: items),
    );
  }

  Widget _row(
    RawMenuEntry entry,
    Set<WidgetState> states,
    SpectrumMenuColumns? columns,
  ) => SpectrumMenuRow.entry(
    entry,
    states: states,
    columns: columns ?? const SpectrumMenuColumns(),
    size: SpectrumSize.m,
    style: style,
  );

  Widget _place(
    BuildContext context,
    RawMenuEntry entry,
    Set<WidgetState> states,
  ) {
    final part = SpectrumPart(context, [
      for (final layer in [style, SpectrumTheme.of(context).menuStyle])
        spectrumItemStyle(layer),
    ], states);
    final c = part.colors;
    final open = states.contains(WidgetState.selected) && !part.isDisabled;
    return SpectrumPressable(
      minSize: Size(0, RawTapTargets.of(context).sizeOn().height),
      child: part.surface(
        SpectrumFace(
          fill: open || part.isActive
              ? c.gray[open ? 200 : 100]
              : c.gray[100].withValues(alpha: 0),
          radius: part.corners.control,
        ),
        child: ConstrainedBox(
          constraints: BoxConstraints(minHeight: part.heightOf(context)),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
            child: Center(
              widthFactor: 1,
              heightFactor: 1,
              child: DefaultTextStyle(
                style: part.text(
                  spectrumWeight(part.words, 500),
                  part.ink(part.inkOwn),
                ),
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
      ..add(
        DiagnosticsProperty<SpectrumStyle>('style', style, defaultValue: null),
      );
  }
}

/// A menu for [child] that opens with a right click, a long press or the menu
/// key.
///
/// Not everybody finds it, so put its actions in another place too.
///
/// ```dart
/// SpectrumContextMenu(
///   entries: [
///     SpectrumMenuEntry(label: 'Duplicate', onPressed: duplicate),
///     SpectrumMenuEntry(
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
class SpectrumContextMenu extends StatelessWidget {
  /// A menu with [entries] for [child].
  const SpectrumContextMenu({
    super.key,
    required this.entries,
    this.semanticLabel,
    this.style,
    required this.child,
  });

  /// The rows, in order.
  final List<SpectrumMenuEntry> entries;

  /// The name for a screen reader.
  final String? semanticLabel;

  /// Its style, over [SpectrumThemeData.menuStyle].
  ///
  /// Doesn't use `minimumSize` and `mouseCursor`.
  final SpectrumStyle? style;

  /// The widget that the menu is for.
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final columns = SpectrumMenuColumns.of(entries);
    return RawContextMenu(
      menuChildren: entries,
      semanticLabel: semanticLabel,
      motion: spectrumOpeningMotion,
      itemBuilder: (context, entry, level, states) => SpectrumMenuRow.entry(
        entry,
        states: states,
        columns: columns,
        size: SpectrumSize.m,
        style: style,
      ),
      dividerBuilder: (context) => const SpectrumMenuLine(size: SpectrumSize.m),
      surfaceBuilder: (context, info, items) =>
          SpectrumMenuPiece(info: info, style: style, rows: items),
      child: child,
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(IntProperty('entries', entries.length))
      ..add(
        DiagnosticsProperty<SpectrumStyle>('style', style, defaultValue: null),
      );
  }
}
