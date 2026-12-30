// A glyph a part draws by its role (ui_core's RawGlyph): the theme's set draws it, so an app's own glyphs stand in
// Comic's parts in place of the look's.
import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../theme.dart';

/// The theme's icon for a role, such as closing. In a right-to-left language an
/// arrow is mirrored.
class ComicGlyph extends StatelessWidget {
  /// The theme's icon for [glyph].
  const ComicGlyph(this.glyph, {super.key, this.size, this.color});

  /// The role.
  final RawGlyph glyph;

  /// The size; the one of the `IconTheme` when null.
  final double? size;

  /// The colour; the one of the `IconTheme` when null.
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final glyphs = ComicTheme.of(context).glyphs;
    final drawn = Builder(builder: (context) => glyphs.build(context, glyph));
    return size == null && color == null
        ? drawn
        : IconTheme.merge(
            data: IconThemeData(size: size, color: color),
            child: drawn,
          );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(StringProperty('glyph', glyph.name))
      ..add(DoubleProperty('size', size, defaultValue: null))
      ..add(ColorProperty('color', color, defaultValue: null));
  }
}
