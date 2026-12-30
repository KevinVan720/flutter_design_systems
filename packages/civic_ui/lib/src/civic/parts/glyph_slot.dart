/// Icons of the theme and icons that the app gives.
library;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../theme.dart';

/// The theme's icon for a role, such as closing. In a right-to-left language an
/// arrow is mirrored.
class CivicGlyph extends StatelessWidget {
  /// The icon for [glyph].
  const CivicGlyph(
    this.glyph, {
    super.key,
    this.size,
    this.color,
    this.applyTextScaling,
  });

  /// The role.
  final RawGlyph glyph;

  /// The size; the one of the `IconTheme` when null.
  final double? size;

  /// The colour; the one of the `IconTheme` when null.
  final Color? color;

  /// Whether it grows with the user's text size; as the `IconTheme` says when
  /// null.
  final bool? applyTextScaling;

  @override
  Widget build(BuildContext context) {
    final glyphs = context.civicTheme.glyphs;
    final drawn = Builder(builder: (context) => glyphs.build(context, glyph));
    return size == null && color == null && applyTextScaling == null
        ? drawn
        : IconTheme.merge(
            data: IconThemeData(
              size: size,
              color: color,
              applyTextScaling: applyTextScaling,
            ),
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

/// An icon that the app gives, in the size and colour of the component. An
/// image or another widget gets the same space as an [Icon].
class CivicGlyphSlot extends StatelessWidget {
  /// [icon] in [size].
  const CivicGlyphSlot(
    this.icon, {
    super.key,
    required this.size,
    this.color,
    this.applyTextScaling = false,
  });

  /// The icon.
  final Widget icon;

  /// The width and height.
  final double size;

  /// The colour; the one around it when null.
  final Color? color;

  /// Whether it grows with the user's text size.
  final bool applyTextScaling;

  @override
  Widget build(BuildContext context) {
    final side = applyTextScaling
        ? MediaQuery.textScalerOf(context).scale(size)
        : size;
    return IconTheme.merge(
      data: IconThemeData(
        size: size,
        color: color,
        applyTextScaling: applyTextScaling,
      ),
      child: SizedBox.square(
        dimension: side,
        child: Center(child: icon),
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DoubleProperty('size', size))
      ..add(ColorProperty('color', color, defaultValue: null));
  }
}
