/// The icons that components draw themselves, which a theme can replace.
library;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import 'icons.dart';
import 'theme.dart';

/// The icons that components draw themselves.
///
/// ```dart
/// ExpressiveThemeData.baseline().copyWith(glyphs: ExpressiveGlyphs.symbols.merge(RawGlyphs({RawGlyph.close: (context) => const Text('×')})))
/// ```
abstract final class ExpressiveGlyphs {
  /// Material Symbols Rounded for every role: the default.
  static const RawGlyphs symbols = RawGlyphs.icons({
    RawGlyph.back: ExpressiveSymbols.arrowBack,
    RawGlyph.forward: ExpressiveSymbols.arrowForward,
    RawGlyph.close: ExpressiveSymbols.close,
    RawGlyph.menu: ExpressiveSymbols.menu,
    RawGlyph.more: ExpressiveSymbols.moreVert,
    RawGlyph.expand: ExpressiveSymbols.expandMore,
    RawGlyph.collapse: ExpressiveSymbols.expandLess,
    RawGlyph.dropdown: ExpressiveSymbols.arrowDropDown,
    RawGlyph.chevronStart: ExpressiveSymbols.chevronLeft,
    RawGlyph.chevronEnd: ExpressiveSymbols.chevronRight,
    RawGlyph.check: ExpressiveSymbols.check,
    RawGlyph.indeterminate: ExpressiveSymbols.remove,
    RawGlyph.search: ExpressiveSymbols.search,
    RawGlyph.clear: ExpressiveSymbols.close,
    RawGlyph.calendar: ExpressiveSymbols.calendarMonth,
    RawGlyph.clock: ExpressiveSymbols.schedule,
    RawGlyph.reveal: ExpressiveSymbols.visibility,
    RawGlyph.conceal: ExpressiveSymbols.visibilityOff,
    RawGlyph.sortAscending: ExpressiveSymbols.arrowUpward,
    RawGlyph.sortDescending: ExpressiveSymbols.arrowDownward,
    RawGlyph.sortable: ExpressiveSymbols.unfoldMore,
    RawGlyph.dragHandle: ExpressiveSymbols.dragIndicator,
    RawGlyph.add: ExpressiveSymbols.add,
    RawGlyph.remove: ExpressiveSymbols.remove,
    RawGlyph.upload: ExpressiveSymbols.upload,
    RawGlyph.busy: ExpressiveSymbols.sync,
    RawGlyph.info: ExpressiveSymbols.info,
    RawGlyph.success: ExpressiveSymbols.checkCircle,
    RawGlyph.warning: ExpressiveSymbols.warning,
    RawGlyph.error: ExpressiveSymbols.error,
  });
}

/// The theme's icon for a role, such as closing.
///
/// ```dart
/// const ExpressiveGlyph(RawGlyph.close, size: 18)
/// ```
class ExpressiveGlyph extends StatelessWidget {
  /// The theme's icon for [role].
  const ExpressiveGlyph(
    this.role, {
    this.color,
    this.size,
    this.semanticLabel,
    super.key,
  });

  /// What the icon stands for.
  final RawGlyph role;

  /// The colour; that of the `IconTheme` when null.
  final Color? color;

  /// The size; that of the `IconTheme` when null.
  final double? size;

  /// The name for a screen reader; null when it needs none.
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final glyphs = context.expressiveTheme.glyphs;
    Widget glyph = Builder(builder: (context) => glyphs.build(context, role));
    if (color != null || size != null) {
      glyph = IconTheme.merge(
        data: IconThemeData(color: color, size: size),
        child: glyph,
      );
    }
    final label = semanticLabel;
    return label == null ? glyph : Semantics(label: label, child: glyph);
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DiagnosticsProperty<RawGlyph>('role', role))
      ..add(ColorProperty('color', color, defaultValue: null))
      ..add(DoubleProperty('size', size, defaultValue: null))
      ..add(StringProperty('semanticLabel', semanticLabel, defaultValue: null));
  }
}
