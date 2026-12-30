/// The colours of a palette as a small square.
library;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import 'theme.dart';

/// The colours of a palette as stripes in a small square, for a list of palettes to choose from.
///
/// It has the size and the border colour of an icon in its place, so it can stand where an icon does. A screen reader
/// skips it unless it has a [semanticLabel].
///
/// ```dart
/// BrutalListTile(leading: BrutalPaletteSwatch(palette), title: palette.label, selected: palette.id == chosen.id, onTap: () => choose(palette))
/// ```
class BrutalPaletteSwatch extends StatelessWidget {
  /// The colours of [palette] in a square of this [size].
  const BrutalPaletteSwatch(
    this.palette, {
    super.key,
    this.size,
    this.brightness,
    this.semanticLabel,
  });

  /// The palette. Its colours are the stripes, from the start.
  final RawNamedPalette palette;

  /// The width and height; null uses the size of the [IconTheme], or 24.
  final double? size;

  /// Whether the colours are those for light or dark mode; null uses the theme's.
  final Brightness? brightness;

  /// The name for a screen reader; null when a text beside it says it.
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final theme = BrutalTheme.of(context);
    final glyph = IconTheme.of(context);
    final side = size ?? glyph.size ?? 24;
    final colours = palette.swatchesFor(brightness ?? theme.colors.brightness);
    // The look's one rule at an icon's 24, thinning in step on a smaller
    // square so the stripes stay wide enough to read at a segment's 18.
    final rule = side < 24 ? theme.borderWidth * side / 24 : theme.borderWidth;
    final face = SizedBox.square(
      dimension: side,
      child: DecoratedBox(
        position: DecorationPosition.foreground,
        decoration: BoxDecoration(
          border: Border.all(
            color: glyph.color ?? theme.colors.foreground,
            width: rule,
          ),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            for (final colour in colours)
              Expanded(child: ColoredBox(color: colour)),
          ],
        ),
      ),
    );
    final label = semanticLabel;
    return label == null
        ? ExcludeSemantics(child: face)
        : Semantics(
            label: label,
            image: true,
            child: ExcludeSemantics(child: face),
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
