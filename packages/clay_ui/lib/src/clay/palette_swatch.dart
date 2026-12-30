import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import 'surface.dart';
import 'theme.dart';

/// A small preview of a colour palette, such as beside its name in a list of
/// palettes: a round dot in its accent colour. It is as large as an icon, so it
/// fits wherever an icon does.
///
/// ```dart
/// ClayRadioGroup<RawNamedPalette>(
///   options: [ClayThemeData.defaultPalette, ...ownPalettes],
///   groupValue: palette,
///   labelOf: (p) => p.label,
///   leadingOf: ClayPaletteSwatch.new,
///   onChanged: choose,
/// )
/// ```
class ClayPaletteSwatch extends StatelessWidget {
  /// A preview of [palette].
  const ClayPaletteSwatch(
    this.palette, {
    super.key,
    this.size,
    this.brightness,
    this.semanticLabel,
  });

  /// The palette.
  final RawNamedPalette palette;

  /// The width and height; null uses the size of the [IconTheme].
  final double? size;

  /// Whether it shows the palette in light or dark mode; null uses the theme's.
  final Brightness? brightness;

  /// The name for a screen reader; null leaves it out.
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final colors = ClayTheme.of(context).colors;
    final side = size ?? IconTheme.of(context).size ?? 24;
    final [accent, ...] = palette.swatchesFor(brightness ?? colors.brightness);
    final ball = SizedBox.square(
      dimension: side,
      child: ClaySurface(
        decoration: ClaySurfaceDecoration.raised(
          colors,
          color: accent,
          radius: side / 2,
        ),
      ),
    );
    final label = semanticLabel;
    return label == null
        ? ExcludeSemantics(child: ball)
        : Semantics(
            label: label,
            image: true,
            child: ExcludeSemantics(child: ball),
          );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(StringProperty('palette', palette.id))
      ..add(DoubleProperty('size', size, defaultValue: null))
      ..add(
        EnumProperty<Brightness>('brightness', brightness, defaultValue: null),
      )
      ..add(StringProperty('semanticLabel', semanticLabel, defaultValue: null));
  }
}
