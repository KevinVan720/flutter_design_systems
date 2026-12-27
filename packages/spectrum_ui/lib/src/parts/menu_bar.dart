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

/// The menus of a desktop app in a row: File, Edit, View. The one that is open
/// has a face.
///
/// Each entry holds its own menu in `RawMenuEntry.children`; a menu can open
/// another. The arrow keys go from one to the next.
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
  /// A bar of [menus].
  const SpectrumMenuBar({
    super.key,
    required this.menus,
    this.semanticLabel,
    this.style,
  });

  /// The menus, each an entry with entries of its own.
  final List<SpectrumMenuEntry> menus;

  /// The bar's name for a screen reader.
  final String? semanticLabel;

  /// Its look over [SpectrumThemeData.menuStyle]: the menus' faces and
  /// words, the corner and the padding.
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

/// A menu for [child]: a right click opens it where the pointer is, a long
/// press under the finger, and the keyboard's menu key beside what has the
/// focus.
///
/// Nobody sees that it is there, so put what it holds somewhere else too.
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
  /// A menu of [entries] for [child].
  const SpectrumContextMenu({
    super.key,
    required this.entries,
    this.semanticLabel,
    this.style,
    required this.child,
  });

  /// The menu's rows.
  final List<SpectrumMenuEntry> entries;

  /// The menu's name for a screen reader.
  final String? semanticLabel;

  /// Its look over [SpectrumThemeData.menuStyle]: the face, the rows' words and
  /// icons, the corner and the padding.
  final SpectrumStyle? style;

  /// What it is for.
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
