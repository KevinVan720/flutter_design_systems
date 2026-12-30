// An app's glyph, a widget (usually an Icon), drawn at a part's size and in its ink.
import 'package:flutter/widgets.dart';

/// [icon] in [size] and [color]. If it is null, its space stays empty.
Widget retroDesktopGlyph(Widget? icon, {double? size, Color? color}) =>
    icon == null
    ? SizedBox.square(dimension: size)
    : IconTheme.merge(
        data: IconThemeData(size: size, color: color),
        child: icon,
      );
