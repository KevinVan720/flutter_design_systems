import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import 'theme.dart';

/// The icons Studio uses, from Lucide.
abstract final class StudioGlyphs {
  /// The icon for each role.
  static const Map<RawGlyph, IconData> byRole = {
    RawGlyph.back: LucideIcons.chevronLeft,
    RawGlyph.forward: LucideIcons.chevronRight,
    RawGlyph.close: LucideIcons.x,
    RawGlyph.menu: LucideIcons.menu,
    RawGlyph.more: LucideIcons.ellipsis,
    RawGlyph.expand: LucideIcons.chevronDown,
    RawGlyph.collapse: LucideIcons.chevronUp,
    RawGlyph.dropdown: LucideIcons.chevronDown,
    RawGlyph.chevronStart: LucideIcons.chevronLeft,
    RawGlyph.chevronEnd: LucideIcons.chevronRight,
    RawGlyph.check: LucideIcons.check,
    RawGlyph.indeterminate: LucideIcons.minus,
    RawGlyph.search: LucideIcons.search,
    RawGlyph.clear: LucideIcons.x,
    RawGlyph.calendar: LucideIcons.calendar,
    RawGlyph.clock: LucideIcons.clock,
    RawGlyph.reveal: LucideIcons.eye,
    RawGlyph.conceal: LucideIcons.eyeOff,
    RawGlyph.sortAscending: LucideIcons.arrowUp,
    RawGlyph.sortDescending: LucideIcons.arrowDown,
    RawGlyph.sortable: LucideIcons.arrowUpDown,
    RawGlyph.dragHandle: LucideIcons.gripVertical,
    RawGlyph.add: LucideIcons.plus,
    RawGlyph.remove: LucideIcons.minus,
    RawGlyph.upload: LucideIcons.upload,
    RawGlyph.busy: LucideIcons.loaderCircle,
    RawGlyph.info: LucideIcons.info,
    RawGlyph.success: LucideIcons.circleCheck,
    RawGlyph.warning: LucideIcons.triangleAlert,
    RawGlyph.error: LucideIcons.circleAlert,
  };

  /// These icons as a set, for [StudioThemeData.glyphs].
  ///
  /// ```dart
  /// StudioThemeData.dark().copyWith(glyphs: const RawGlyphs.icons({RawGlyph.close: LucideIcons.circleX}))
  /// ```
  static const RawGlyphs roles = RawGlyphs.icons(byRole);
}

/// The theme's icon for [role]. One with a direction is mirrored where text runs from right to left.
///
/// ```dart
/// const StudioGlyph(RawGlyph.close, size: 16)
/// ```
class StudioGlyph extends StatelessWidget {
  /// The theme's icon for [role].
  const StudioGlyph(this.role, {super.key, this.size, this.color});

  /// What the icon is for.
  final RawGlyph role;

  /// The size; null uses that of the [IconTheme].
  final double? size;

  /// The colour; null uses that of the [IconTheme].
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final glyphs = StudioTheme.of(context).glyphs;
    // Built below the size and colour, so a role an app draws with a builder reads them too; centred at its own size
    // where a part gives it a fixed cell, as an Icon stands, so a drawn glyph is not stretched to the cell.
    final Widget glyph = Builder(
      builder: (context) => Align(
        widthFactor: 1,
        heightFactor: 1,
        child: glyphs.build(context, role),
      ),
    );
    if (size == null && color == null) return glyph;
    return IconTheme.merge(
      data: IconThemeData(size: size, color: color),
      child: glyph,
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DiagnosticsProperty<RawGlyph>('role', role))
      ..add(DoubleProperty('size', size, defaultValue: null))
      ..add(ColorProperty('color', color, defaultValue: null));
  }
}
