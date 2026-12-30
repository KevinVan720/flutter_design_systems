// An app's icon in a part: any widget, drawn at the part's size and ink through the IconTheme.
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../theme.dart';

/// The [icon] in [size] and [color]; without one, an empty square of that size.
Widget neumorphicIconSlot(Widget? icon, {double? size, Color? color}) {
  if (icon == null) return SizedBox.square(dimension: size);
  return IconTheme.merge(
    data: IconThemeData(size: size, color: color),
    child: icon,
  );
}

/// The theme's icon for [role], in [size] and [color], or in those of the [IconTheme]. An icon that shows a direction
/// is mirrored in a right-to-left language.
Widget neumorphicGlyph(
  BuildContext context,
  RawGlyph role, {
  double? size,
  Color? color,
}) {
  final glyph = NeumorphicTheme.of(context).glyphs.build(context, role);
  if (size == null && color == null) return glyph;
  return IconTheme.merge(
    data: IconThemeData(size: size, color: color),
    child: glyph,
  );
}
