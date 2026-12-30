/// The icons in Claymorphism's components.
library;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../theme.dart';

/// The theme's icon for [role], in [size] and [color], or in those of the
/// [IconTheme]. An icon that shows a direction is mirrored in a right-to-left
/// language.
Widget clayGlyph(
  BuildContext context,
  RawGlyph role, {
  double? size,
  Color? color,
}) {
  final glyph = ClayTheme.of(context).glyphs.build(context, role);
  if (size == null && color == null) return glyph;
  return IconTheme.merge(
    data: IconThemeData(size: size, color: color),
    child: glyph,
  );
}

/// The icons in Claymorphism's components, besides those of ui_core's
/// [RawGlyph]. To replace one, set it in [ClayThemeData.glyphs].
abstract final class ClayGlyph {
  /// Shows that the user can pull further to load a list again.
  static const pull = RawGlyph('clay.pull');

  /// The icon of a field for a range of days.
  static const dateRange = RawGlyph('clay.dateRange');

  /// The icon of the button that chooses files.
  static const attach = RawGlyph('clay.attach');

  /// The icon of a file.
  static const file = RawGlyph('clay.file');

  /// The icon in place of a picture that isn't there.
  static const image = RawGlyph('clay.image');

  /// The icon of an empty list or page.
  static const empty = RawGlyph('clay.empty');

  /// The icon of a page that couldn't be loaded.
  static const offline = RawGlyph('clay.offline');
}

/// An icon that the app gives, in the size and colour of the component. An
/// image or another widget gets the same space as an [Icon].
///
/// ```dart
/// ClayGlyphSlot(const Icon(LucideIcons.house), size: 22)
/// ```
class ClayGlyphSlot extends StatelessWidget {
  /// [icon] in [size].
  const ClayGlyphSlot(this.icon, {super.key, required this.size, this.color});

  /// The icon.
  final Widget icon;

  /// The width and height.
  final double size;

  /// The colour; null uses that of the [IconTheme].
  final Color? color;

  @override
  Widget build(BuildContext context) => IconTheme.merge(
    data: IconThemeData(size: size, color: color),
    child: SizedBox.square(
      dimension: size,
      child: Center(child: icon),
    ),
  );

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DoubleProperty('size', size))
      ..add(ColorProperty('color', color, defaultValue: null));
  }
}
