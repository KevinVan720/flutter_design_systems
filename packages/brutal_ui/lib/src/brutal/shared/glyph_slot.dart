/// The icons of components.
library;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../theme.dart';

/// The theme's icon for [role] ([BrutalThemeData.glyphs]), in this [size] and
/// [color], or those of the [IconTheme].
Widget brutalGlyph(
  BuildContext context,
  RawGlyph role, {
  double? size,
  Color? color,
}) {
  final glyph = BrutalTheme.of(context).glyphs.build(context, role);
  if (size == null && color == null) return glyph;
  return IconTheme.merge(
    data: IconThemeData(size: size, color: color),
    child: glyph,
  );
}

/// Names for icons that ui_core doesn't have.
abstract final class BrutalGlyph {
  /// The previous page of a carousel.
  static const previous = RawGlyph('brutal.previous');

  /// The next page of a carousel.
  static const next = RawGlyph('brutal.next');

  /// The arrow while the page is pulled down to load it again.
  static const pull = RawGlyph('brutal.pull');

  /// The field for a range of dates.
  static const dateRange = RawGlyph('brutal.dateRange');

  /// An empty list or page.
  static const empty = RawGlyph('brutal.empty');

  /// Trying again after an error.
  static const retry = RawGlyph('brutal.retry');

  /// The mark of a rating.
  static const rating = RawGlyph('brutal.rating');

  /// A file.
  static const file = RawGlyph('brutal.file');

  /// A picture that isn't there yet.
  static const image = RawGlyph('brutal.image');
}

/// An icon, or another widget in its place, in a square of this [size]. A
/// picture then takes the same space as an [Icon].
///
/// ```dart
/// BrutalGlyphSlot(const Icon(LucideIcons.house), size: 22)
/// ```
class BrutalGlyphSlot extends StatelessWidget {
  /// [icon] in this [size] and [color].
  const BrutalGlyphSlot(this.icon, {super.key, required this.size, this.color});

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
