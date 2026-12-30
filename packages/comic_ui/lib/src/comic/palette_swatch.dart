// A palette's swatch: its colours side by side in an inked square, in light or dark mode.
import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import 'theme.dart';

/// The colours of a palette in a small square, for a setting where people
/// choose one.
///
/// It is as large as an icon, so it fits before the label of a [ComicRadio] or
/// a menu entry.
///
/// ```dart
/// ComicRadioGroup<String>(labelText: 'Palette', options: [for (final palette in [ComicThemeData.defaultPalette, ...ownPalettes]) ComicRadio(palette.id, palette.label, leading: ComicPaletteSwatch(palette))], groupValue: saved, onChanged: choose)
/// ```
class ComicPaletteSwatch extends StatelessWidget {
  /// The swatch of [palette].
  const ComicPaletteSwatch(
    this.palette, {
    super.key,
    this.size,
    this.brightness,
    this.semanticLabel,
  });

  /// The palette.
  final RawNamedPalette palette;

  /// Its size; that of the [IconTheme], or 24, when null.
  final double? size;

  /// Whether it shows the colours of light or of dark mode; null follows the
  /// theme.
  final Brightness? brightness;

  /// The name for a screen reader; null when the palette's name stands beside
  /// it.
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final t = ComicTheme.of(context);
    final side = size ?? IconTheme.of(context).size ?? 24;
    final colors = palette.swatchesFor(brightness ?? t.brightness);
    // Inked as a part is, at the theme's small corner; the line that reads on a dark page as on a light one.
    final shape = t.shapes.small.copyWith(
      side: BorderSide(color: t.colors.darkModeLine, width: t.borderWidth(2)),
    );
    final swatch = SizedBox.square(
      dimension: side,
      child: DecoratedBox(
        position: DecorationPosition.foreground,
        decoration: ShapeDecoration(shape: shape),
        child: ClipPath(
          clipper: ShapeBorderClipper(
            shape: shape,
            textDirection: Directionality.of(context),
          ),
          // Colours have no reading direction: a palette's stripes stand in one order in every language.
          child: Row(
            textDirection: TextDirection.ltr,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              for (final color in colors)
                Expanded(child: ColoredBox(color: color)),
            ],
          ),
        ),
      ),
    );
    final label = semanticLabel;
    if (label == null) return ExcludeSemantics(child: swatch);
    return Semantics(
      label: label,
      image: true,
      excludeSemantics: true,
      child: swatch,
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
