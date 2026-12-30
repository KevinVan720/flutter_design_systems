/// An icon of the app inside a component.
library;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

/// [icon] in a square of [size], as a component shows it.
class ComicGlyphBox extends StatelessWidget {
  /// [icon] with [size] and [color].
  const ComicGlyphBox(
    this.icon, {
    super.key,
    this.size,
    this.color,
    this.applyTextScaling = false,
  });

  /// The icon.
  final Widget icon;

  /// The width and height; those of the [IconTheme], or 24, when null.
  final double? size;

  /// The colour; that of the [IconTheme] when null.
  final Color? color;

  /// Whether it grows with the user's text size.
  final bool applyTextScaling;

  @override
  Widget build(BuildContext context) {
    final size = this.size ?? IconTheme.of(context).size ?? 24;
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
      ..add(DoubleProperty('size', size, defaultValue: null))
      ..add(ColorProperty('color', color, defaultValue: null));
  }
}
