import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../grid/canvas.dart';

part 'icons.g.dart';

/// An icon drawn in pixels, given as rows of text: `#` is a pixel and `.` is
/// empty.
///
/// ```dart
/// const PixelIconData('dot', ['.##.', '####', '####', '.##.'])
/// ```
///
/// {@category Icons}
@immutable
class PixelIconData {
  /// An icon called [name], drawn by [rows].
  const PixelIconData(this.name, this.rows, {this.directional = false});

  /// The name.
  final String name;

  /// The rows, from top to bottom.
  final List<String> rows;

  /// Whether it points along the reading direction, and is mirrored from right
  /// to left.
  final bool directional;

  /// The width in art pixels.
  int get width => rows.isEmpty ? 0 : rows.first.length;

  /// The height in art pixels.
  int get height => rows.length;

  static final Expando<PixelBitmap> _bitmaps = Expando();

  /// The icon as a picture for a [PixelCanvas].
  PixelBitmap get bitmap => _bitmaps[this] ??= PixelBitmap(rows);

  @override
  bool operator ==(Object other) =>
      other is PixelIconData &&
      other.name == name &&
      other.directional == directional &&
      listEquals(other.rows, rows);

  @override
  int get hashCode => Object.hash(name, directional, Object.hashAll(rows));

  @override
  String toString() => 'PixelIconData($name)';
}

/// An icon in the colour of the [IconTheme].
///
/// Its size is that of its drawing times [scale]; the size of the [IconTheme]
/// isn't used.
///
/// ```dart
/// const PixelIcon(PixelIcons.bell, semanticLabel: 'Reminders')
/// ```
///
/// {@category Icons}
class PixelIcon extends StatelessWidget {
  /// The icon [icon].
  const PixelIcon(
    this.icon, {
    super.key,
    this.color,
    this.scale = 1,
    this.semanticLabel,
  }) : assert(scale > 0);

  /// The icon.
  final PixelIconData icon;

  /// The colour; that of the [IconTheme] when null.
  final Color? color;

  /// How many art pixels wide each pixel of the drawing is.
  final int scale;

  /// The name for a screen reader; null hides the icon from it.
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final ink = color ?? IconTheme.of(context).color ?? const Color(0xFF000000);
    final bitmap = icon.bitmap;
    final mirror =
        icon.directional &&
        Directionality.maybeOf(context) == TextDirection.rtl;
    Widget drawn = PixelPaint(
      size: (icon.width * scale, icon.height * scale),
      painter: (canvas) =>
          canvas.bitmap(bitmap, 0, 0, ink, scale: scale, mirror: mirror),
    );
    final label = semanticLabel;
    drawn = label == null
        ? ExcludeSemantics(child: drawn)
        : Semantics(label: label, image: true, child: drawn);
    return drawn;
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DiagnosticsProperty<PixelIconData>('icon', icon))
      ..add(ColorProperty('color', color, defaultValue: null))
      ..add(IntProperty('scale', scale, defaultValue: 1));
  }
}

/// Pixel's icons for the widgets of ui_core.
const Map<RawGlyph, PixelIconData> pixelGlyphIcons = {
  RawGlyph.back: PixelIcons.back,
  RawGlyph.forward: PixelIcons.forward,
  RawGlyph.close: PixelIcons.close,
  RawGlyph.menu: PixelIcons.menu,
  RawGlyph.more: PixelIcons.more,
  RawGlyph.expand: PixelIcons.expand,
  RawGlyph.collapse: PixelIcons.collapse,
  RawGlyph.dropdown: PixelIcons.expand,
  RawGlyph.chevronStart: PixelIcons.chevronStart,
  RawGlyph.chevronEnd: PixelIcons.chevronEnd,
  RawGlyph.check: PixelIcons.check,
  RawGlyph.indeterminate: PixelIcons.indeterminate,
  RawGlyph.search: PixelIcons.search,
  RawGlyph.clear: PixelIcons.close,
  RawGlyph.calendar: PixelIcons.calendar,
  RawGlyph.clock: PixelIcons.clock,
  RawGlyph.reveal: PixelIcons.reveal,
  RawGlyph.conceal: PixelIcons.conceal,
  RawGlyph.sortAscending: PixelIcons.sortAscending,
  RawGlyph.sortDescending: PixelIcons.sortDescending,
  RawGlyph.sortable: PixelIcons.sortable,
  RawGlyph.dragHandle: PixelIcons.dragHandle,
  RawGlyph.add: PixelIcons.add,
  RawGlyph.remove: PixelIcons.remove,
  RawGlyph.upload: PixelIcons.upload,
  RawGlyph.busy: PixelIcons.busy,
  RawGlyph.info: PixelIcons.info,
  RawGlyph.success: PixelIcons.success,
  RawGlyph.warning: PixelIcons.warning,
  RawGlyph.error: PixelIcons.error,
};

/// [pixelGlyphIcons] as widgets, which is how ui_core takes them.
final RawGlyphs pixelGlyphs = RawGlyphs({
  for (final MapEntry(:key, :value) in pixelGlyphIcons.entries)
    // The set mirrors a glyph that points along the reading direction, so the
    // icon itself is drawn left to right and flips once.
    key: (context) => Directionality(
      textDirection: TextDirection.ltr,
      child: PixelIcon(value),
    ),
});
